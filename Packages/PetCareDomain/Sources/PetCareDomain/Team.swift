import Foundation

/// What someone is to one pet. Stored per pet, never on the account, so the same person can own
/// one pet and sit another. Raw values are the database names.
public enum Role: String, CaseIterable, Codable, Sendable {
    /// The pet's one owner-administrator. Only the admin can delete the pet or hand admin over.
    case admin = "admin"
    /// Shares care day to day and can change the setup.
    case coOwner = "co_owner"
    /// A trusted friend with ongoing access who does the work but doesn't change the setup.
    case regularSitter = "sitter"
    /// A sitter for specific dates, such as a trip.
    case petSitter = "pet_sitter"

    /// Admin and co-owners: the people who own the pet.
    public var isOwner: Bool { self == .admin || self == .coOwner }

    /// The roles an owner can give someone when inviting them (admin is transferred, not invited).
    public static let invitable: [Role] = [.coOwner, .petSitter, .regularSitter]
}

/// When someone can reach the pet. Pet sitters have a window; everyone else always has access.
public enum Access: Hashable, Sendable {
    case always
    case window(AccessWindow)
}

/// A pet sitter's dates, in the pet's timezone.
public struct AccessWindow: Hashable, Codable, Sendable {
    /// First and last day of the sitting.
    public var start: LocalDate
    public var end: LocalDate
    /// Days before `start` when the sitter can already read the instructions.
    public var earlyAccessDays: Int

    public init(start: LocalDate, end: LocalDate, earlyAccessDays: Int = 0) {
        self.start = start
        self.end = max(start, end)
        self.earlyAccessDays = max(earlyAccessDays, 0)
    }

    /// A few days starting `from`, the default for a new pet sitter.
    public static func starting(_ from: LocalDate, days: Int = 4, earlyAccessDays: Int = 3) -> AccessWindow {
        AccessWindow(start: from, end: from.adding(days: days - 1), earlyAccessDays: earlyAccessDays)
    }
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

/// Something an owner can allow on top of what a role gives.
public enum Grant: String, CaseIterable, Codable, Sendable {
    /// Add and edit tasks, which sitters can't do by role.
    case editTasks
    /// See the home address and entry notes.
    case seeHomeDetails
}

/// The terms someone has on a pet's team: the same for an invitation and for the member it
/// becomes, so accepting an invite copies them over unchanged.
///
/// A pet sitter always has an access window and nobody else has one; the type keeps it that way,
/// so a sitter with no dates (who would silently have no access) can't exist.
public struct MembershipTerms: Hashable, Sendable {
    public private(set) var role: Role
    /// The pet sitter's dates; nil for every other role.
    public private(set) var window: AccessWindow?
    public var notifications: NotificationPreferences
    public var grants: Set<Grant>

    /// Terms for any role but pet sitter. Use `petSitter(_:notifications:grants:)` for sitters.
    public init(role: Role, notifications: NotificationPreferences = NotificationPreferences(),
                grants: Set<Grant> = [.seeHomeDetails]) {
        precondition(role != .petSitter, "A pet sitter needs an access window")
        self.role = role
        self.notifications = notifications
        self.grants = grants
    }

    public static func petSitter(_ window: AccessWindow, notifications: NotificationPreferences = NotificationPreferences(),
                                 grants: Set<Grant> = [.seeHomeDetails]) -> MembershipTerms {
        var terms = MembershipTerms(role: .regularSitter, notifications: notifications, grants: grants)
        terms.makePetSitter(window)
        return terms
    }

    public var access: Access { window.map(Access.window) ?? .always }

    /// Changes to any role but pet sitter, dropping any window. Use `makePetSitter(_:)` for sitters.
    public mutating func setRole(_ newRole: Role) {
        precondition(newRole != .petSitter, "A pet sitter needs an access window")
        role = newRole
        window = nil
    }

    /// Makes this person a pet sitter for `window`.
    public mutating func makePetSitter(_ window: AccessWindow) {
        role = .petSitter
        self.window = window
    }

    /// Changes a pet sitter's dates. Ignored for other roles, who have no window.
    public mutating func setWindow(_ newWindow: AccessWindow) {
        guard role == .petSitter else { return }
        window = newWindow
    }
}

/// One person's place on one pet's care team. Claims, completions and posts are credited to this
/// id, not the account. Someone who joins from an invite without signing up still gets an
/// (anonymous) account, so there's always a `userID`.
public struct CareTeamMember: Identifiable, Hashable, Codable, Sendable, Revisioned {
    public var id: MemberID
    public var petID: PetID
    public var userID: UserID
    public var terms: MembershipTerms
    public var joinedAt: Date
    public var revision: Int
    public var updatedAt: Date?

    public init(id: MemberID = MemberID(), petID: PetID, userID: UserID, terms: MembershipTerms,
                joinedAt: Date = Date(), revision: Int = 0, updatedAt: Date? = nil) {
        self.id = id
        self.petID = petID
        self.userID = userID
        self.terms = terms
        self.joinedAt = joinedAt
        self.revision = revision
        self.updatedAt = updatedAt
    }

    public var role: Role { terms.role }
}

/// An invite to a pet's team. It carries the terms the person gets when they accept, and the
/// name the owner knows them by until they have their own profile.
public struct Invitation: Identifiable, Hashable, Codable, Sendable, Revisioned {
    public var id: InvitationID
    public var petID: PetID
    /// The 6-character code in the invite link.
    public var code: String
    public var name: String
    public var avatarColor: AvatarColor
    public var terms: MembershipTerms
    public var invitedBy: MemberID?
    public var createdAt: Date
    public var acceptedBy: UserID?
    public var revokedAt: Date?
    public var revision: Int
    public var updatedAt: Date?

    public init(id: InvitationID = InvitationID(), petID: PetID, code: String, name: String,
                avatarColor: AvatarColor = .init(rawValue: "purple"), terms: MembershipTerms,
                invitedBy: MemberID? = nil, createdAt: Date = Date(), acceptedBy: UserID? = nil,
                revokedAt: Date? = nil, revision: Int = 0, updatedAt: Date? = nil) {
        self.id = id
        self.petID = petID
        self.code = code
        self.name = name
        self.avatarColor = avatarColor
        self.terms = terms
        self.invitedBy = invitedBy
        self.createdAt = createdAt
        self.acceptedBy = acceptedBy
        self.revokedAt = revokedAt
        self.revision = revision
        self.updatedAt = updatedAt
    }

    /// Not yet accepted or revoked.
    public var isOpen: Bool { acceptedBy == nil && revokedAt == nil }

    /// Accepting makes `user` a member with the invite's terms.
    public func accept(by user: UserID, at date: Date) -> (Invitation, CareTeamMember) {
        var accepted = self
        accepted.acceptedBy = user
        let member = CareTeamMember(petID: petID, userID: user, terms: terms, joinedAt: date)
        return (accepted, member)
    }
}

// MARK: - Access windows

/// Where someone stands with a pet on a given day.
public enum AccessStatus: String, Codable, Sendable {
    case pending, upcoming, active, ended
}

public extension MembershipTerms {
    /// True when this person can see the pet's instructions and routine on `day`.
    /// Pet sitters can from `earlyAccessDays` before their first day through their last day.
    func canView(on day: LocalDate) -> Bool {
        guard let window else { return true }
        return day >= window.start.adding(days: -window.earlyAccessDays) && day <= window.end
    }

    /// True when this person is part of the care on `day`: they can claim and log tasks, and a
    /// pet sitter counts as on duty. Pet sitters only between their first and last day.
    func isActive(on day: LocalDate) -> Bool {
        guard let window else { return true }
        return day >= window.start && day <= window.end
    }

    func accessStatus(on today: LocalDate) -> AccessStatus {
        guard let window else { return .active }
        if today < window.start { return .upcoming }
        if today > window.end { return .ended }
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
            return terms.canView(on: day)
        case .log:
            return terms.isActive(on: day)
        case .nudge, .editPet, .manageTeam:
            return role.isOwner && terms.isActive(on: day)
        case .editTasks:
            return (role.isOwner || terms.grants.contains(.editTasks)) && terms.isActive(on: day)
        case .deletePet, .transferAdmin:
            return role == .admin
        case .leaveTeam:
            // The admin has to hand admin to someone else first.
            return role != .admin
        }
    }
}

// MARK: - Team rules

public enum TeamProblem: Hashable, Sendable {
    case noAdmin
    case severalAdmins
    /// The same person is on the team twice.
    case duplicateUser(UserID)
}

public enum TeamRules {
    /// What's wrong with one pet's team, if anything: it needs exactly one admin, and each
    /// person at most once.
    public static func problems(in team: [CareTeamMember]) -> [TeamProblem] {
        var problems: [TeamProblem] = []
        switch team.filter({ $0.role == .admin }).count {
        case 0: problems.append(.noAdmin)
        case 1: break
        default: problems.append(.severalAdmins)
        }
        var seen = Set<UserID>()
        for member in team where !seen.insert(member.userID).inserted {
            problems.append(.duplicateUser(member.userID))
        }
        return problems
    }

    /// Hands admin to `newAdmin`, who must be a co-owner; the old admin becomes a co-owner.
    /// Returns the two changed members, or nil if `newAdmin` can't take over.
    public static func transferAdmin(in team: [CareTeamMember], to newAdmin: MemberID) -> [CareTeamMember]? {
        guard var admin = team.first(where: { $0.role == .admin }),
              var next = team.first(where: { $0.id == newAdmin }), next.role == .coOwner else { return nil }
        admin.terms.setRole(.coOwner)
        next.terms.setRole(.admin)
        return [admin, next]
    }
}

// MARK: - On duty

public enum OnDuty {
    /// Who is looking after the pet on `day` when nobody has claimed a particular task:
    /// the pet sitters active that day if there are any, otherwise the owners.
    public static func team(_ team: [CareTeamMember], on day: LocalDate) -> [CareTeamMember] {
        let sitters = team.filter { $0.role == .petSitter && $0.terms.isActive(on: day) }
        if !sitters.isEmpty { return sitters }
        let owners = team.filter { $0.role.isOwner }
        return owners.filter { $0.role == .admin } + owners.filter { $0.role == .coOwner }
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
}

// MARK: - Coding

extension MembershipTerms: Codable {
    private enum CodingKeys: String, CodingKey { case role, access, notifications, grants }

    public enum DecodingFailure: Error, Equatable {
        case petSitterWithoutWindow
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        role = try container.decode(Role.self, forKey: .role)
        notifications = try container.decode(NotificationPreferences.self, forKey: .notifications)
        grants = try container.decode(Set<Grant>.self, forKey: .grants)
        let access = try container.decode(Access.self, forKey: .access)
        switch (role, access) {
        case (.petSitter, .window(let w)): window = w
        case (.petSitter, .always): throw DecodingFailure.petSitterWithoutWindow
        default: window = nil
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(role, forKey: .role)
        try container.encode(access, forKey: .access)
        try container.encode(notifications, forKey: .notifications)
        try container.encode(grants.sorted { $0.rawValue < $1.rawValue }, forKey: .grants)
    }
}

extension Access: Codable {
    private enum CodingKeys: String, CodingKey { case kind, window }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        switch try container.decode(String.self, forKey: .kind) {
        case "window": self = .window(try container.decode(AccessWindow.self, forKey: .window))
        default: self = .always
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .always:
            try container.encode("always", forKey: .kind)
        case .window(let window):
            try container.encode("window", forKey: .kind)
            try container.encode(window, forKey: .window)
        }
    }
}
