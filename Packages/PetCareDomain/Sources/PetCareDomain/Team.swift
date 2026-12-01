import Foundation

/// What someone is to one pet. Stored per pet on `CareTeamMember`, never on the account, so the
/// same person can own one pet and sit another. Raw values are the database names.
public enum Role: String, CaseIterable, Codable, Sendable {
    /// The pet's one owner-administrator. Only the admin can delete the pet or hand admin over.
    case admin = "admin"
    /// Shares care day to day and can change the setup.
    case coOwner = "full"
    /// A trusted friend with ongoing access who does the work but doesn't change the setup.
    case regularSitter = "view_only"
    /// A sitter for specific dates, such as a trip.
    case petSitter = "temporary"

    /// Admin and co-owners: the people who own the pet.
    public var isOwner: Bool { self == .admin || self == .coOwner }

    /// The roles an owner can give someone when inviting them (admin is transferred, not invited).
    public static let invitable: [Role] = [.coOwner, .petSitter, .regularSitter]
}

public enum PhotoFrequency: String, CaseIterable, Codable, Sendable {
    case none, daily, everyVisit, lots
}

/// The updates the owner asked this person for.
public struct NotificationPreferences: Hashable, Codable, Sendable {
    /// Tell the owners when this person completes a task.
    public var completionAlerts: Bool
    public var photoFrequency: PhotoFrequency
    /// Ask this person to check in and out of visits.
    public var checkInOut: Bool

    public init(completionAlerts: Bool = false, photoFrequency: PhotoFrequency = .daily, checkInOut: Bool = false) {
        self.completionAlerts = completionAlerts
        self.photoFrequency = photoFrequency
        self.checkInOut = checkInOut
    }
}

/// One person's place on one pet's care team: their role, access window and preferences.
/// Claims, completions and posts are credited to this id, not the account, so a sitter who joins
/// without an account (no `userID` yet) is credited the same way.
public struct CareTeamMember: Identifiable, Hashable, Codable, Sendable {
    public enum Status: String, Codable, Sendable {
        /// Invited, not joined yet.
        case invited
        case joined
    }

    public var id: MemberID
    public var petID: PetID
    /// The account, once the person has joined. Nil for a pending invite.
    public var userID: UserID?
    /// The name the owner knows them by.
    public var name: String
    public var avatar: PhotoRef?
    public var avatarColor: AvatarColor
    public var role: Role
    public var status: Status
    /// First and last day of a pet sitter's access. Ignored for other roles.
    public var accessStart: LocalDate?
    public var accessEnd: LocalDate?
    /// Days before `accessStart` when a pet sitter can already read the instructions.
    public var earlyAccessDays: Int
    public var notifications: NotificationPreferences
    /// Lets a sitter add and edit tasks, which their role alone doesn't allow.
    public var canEditTasks: Bool
    public var canSeeHomeDetails: Bool
    /// The 6-character code from the invite link. Moves to its own Invitation record with the
    /// Care team milestone.
    public var inviteCode: String?

    public init(id: MemberID = MemberID(), petID: PetID, userID: UserID? = nil, name: String,
                avatar: PhotoRef? = nil, avatarColor: AvatarColor = .init(rawValue: "purple"),
                role: Role, status: Status = .joined,
                accessStart: LocalDate? = nil, accessEnd: LocalDate? = nil, earlyAccessDays: Int = 0,
                notifications: NotificationPreferences = NotificationPreferences(),
                canEditTasks: Bool = false, canSeeHomeDetails: Bool = true, inviteCode: String? = nil) {
        self.id = id
        self.petID = petID
        self.userID = userID
        self.name = name
        self.avatar = avatar
        self.avatarColor = avatarColor
        self.role = role
        self.status = status
        self.accessStart = accessStart
        self.accessEnd = accessEnd
        self.earlyAccessDays = earlyAccessDays
        self.notifications = notifications
        self.canEditTasks = canEditTasks
        self.canSeeHomeDetails = canSeeHomeDetails
        self.inviteCode = inviteCode
    }

    public var isPending: Bool { status == .invited }
}

// MARK: - Access windows

/// Where someone stands with a pet on a given day.
public enum AccessStatus: String, Codable, Sendable {
    case pending, upcoming, active, ended
}

public extension CareTeamMember {
    /// True when this person can see the pet's instructions and routine on `day`.
    /// Pet sitters can from `earlyAccessDays` before their first day through their last day.
    func canView(on day: LocalDate) -> Bool {
        guard !isPending else { return false }
        guard role == .petSitter else { return true }
        guard let start = accessStart, let end = accessEnd else { return false }
        return day >= start.adding(days: -max(earlyAccessDays, 0)) && day <= end
    }

    /// True when this person is part of the care on `day`: they can claim and log tasks, and a
    /// pet sitter counts as on duty. Pet sitters only between their first and last day.
    func isActive(on day: LocalDate) -> Bool {
        guard !isPending else { return false }
        guard role == .petSitter else { return true }
        guard let start = accessStart, let end = accessEnd else { return false }
        return day >= start && day <= end
    }

    func accessStatus(on today: LocalDate) -> AccessStatus {
        if isPending { return .pending }
        guard role == .petSitter, let start = accessStart, let end = accessEnd else { return .active }
        if today < start { return .upcoming }
        if today > end { return .ended }
        return .active
    }
}

// MARK: - Permissions

/// Something a team member might do. Kept coarse on purpose: the app is for people who know each
/// other, so roles organize the team rather than wall people off.
public enum TeamAction: String, CaseIterable, Sendable {
    /// See the profile, instructions and routine.
    case view
    /// Claim, complete and log tasks, post photos, check in and out.
    case log
    /// Ask a teammate about a task.
    case nudge
    /// Change the profile and settings.
    case editPet
    /// Add, change and archive tasks.
    case editTasks
    /// Invite, change and remove people.
    case manageTeam
    case deletePet
    case transferAdmin
    case leaveTeam
}

public extension CareTeamMember {
    /// Whether this person may do `action` on `day` (in the pet's timezone).
    func can(_ action: TeamAction, on day: LocalDate) -> Bool {
        switch action {
        case .view:
            return canView(on: day)
        case .log:
            return isActive(on: day)
        case .nudge, .editPet, .manageTeam:
            return role.isOwner && isActive(on: day)
        case .editTasks:
            return (role.isOwner || canEditTasks) && isActive(on: day)
        case .deletePet, .transferAdmin:
            return role == .admin && !isPending
        case .leaveTeam:
            // The admin has to hand admin to someone else first.
            return role != .admin && !isPending
        }
    }
}

// MARK: - On duty

public enum OnDuty {
    /// Who is looking after the pet on `day` when nobody has claimed a particular task:
    /// the pet sitters active that day if there are any, otherwise the owners.
    public static func team(_ team: [CareTeamMember], on day: LocalDate) -> [CareTeamMember] {
        let sitters = team.filter { $0.role == .petSitter && $0.isActive(on: day) }
        if !sitters.isEmpty { return sitters }
        return owners(team, on: day)
    }

    /// Who is on duty for one occurrence: whoever claimed it, else the active pet sitter,
    /// else all owners.
    public static func members(for occurrence: TaskOccurrence?, team: [CareTeamMember],
                               on day: LocalDate) -> [CareTeamMember] {
        if let claim = occurrence?.claim, let claimer = team.first(where: { $0.id == claim.by }) {
            return [claimer]
        }
        return self.team(team, on: day)
    }

    /// Admin first, then co-owners, in team order.
    static func owners(_ team: [CareTeamMember], on day: LocalDate) -> [CareTeamMember] {
        let owners = team.filter { $0.role.isOwner && $0.isActive(on: day) }
        return owners.filter { $0.role == .admin } + owners.filter { $0.role == .coOwner }
    }
}
