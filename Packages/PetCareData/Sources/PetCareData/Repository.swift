import Foundation
import PetCareDomain

public enum RepositoryError: Error, Equatable {
    case notFound
    /// Someone else saved this record since it was loaded. Reload and try again.
    case conflict
    /// The occurrence action broke a rule, such as claiming a task someone else holds.
    case rejected(TaskOccurrence.ActionError)
    /// The change would leave a pet's team broken, such as without an admin.
    case invalidTeam([TeamProblem])
    /// The invite code is unknown, revoked or already used.
    case invitationUnavailable
}

// Every list query takes a set of pets, so loading several pets is one call per kind of record,
// not one per pet. Saves of revisioned records must be exactly one revision past what's stored
// (see `Revisioned`), or they fail with `.conflict`.

public protocol UserRepository: Sendable {
    func users(_ ids: Set<UserID>) async throws -> [UserProfile]
    func saveUser(_ user: UserProfile) async throws
}

public protocol PetRepository: Sendable {
    /// Pets `user` can see at `now`: those they're on the care team for, within any access window.
    func pets(visibleTo user: UserID, at now: Date) async throws -> [PetProfile]
    func savePet(_ pet: PetProfile) async throws
    /// Instruction notes, by pet and then sort order.
    func notes(for pets: Set<PetID>) async throws -> [InstructionNote]
    func saveNote(_ note: InstructionNote) async throws
    func deleteNote(_ id: NoteID) async throws
    /// Emergency contacts, by pet and then sort order.
    func contacts(for pets: Set<PetID>) async throws -> [EmergencyContact]
    func saveContact(_ contact: EmergencyContact) async throws
    func deleteContact(_ id: ContactID) async throws
}

public protocol TeamRepository: Sendable {
    /// Members of the pets' care teams, in the order they joined.
    func team(for pets: Set<PetID>) async throws -> [CareTeamMember]
    /// Adds or changes a member. Fails with `.invalidTeam` if the pet would be left without
    /// exactly one admin, or with the same person twice.
    func saveMember(_ member: CareTeamMember) async throws
    /// Removes a member. The admin can't be removed; transfer admin first.
    func removeMember(_ id: MemberID) async throws
    /// Hands admin to a co-owner; the old admin becomes a co-owner.
    func transferAdmin(of pet: PetID, to member: MemberID) async throws
    /// Open invitations for the pets.
    func invitations(for pets: Set<PetID>) async throws -> [Invitation]
    func saveInvitation(_ invitation: Invitation) async throws
    /// Looks up an open invitation by its code.
    func invitation(code: String) async throws -> Invitation
    /// Accepts an open invitation: `user` joins with its terms.
    func acceptInvitation(code: String, by user: UserID, at date: Date) async throws -> CareTeamMember
}

public protocol TaskRepository: Sendable {
    /// The pets' tasks in routine order. Archived tasks only when asked for (History needs them).
    func tasks(for pets: Set<PetID>, includingArchived: Bool) async throws -> [CareTask]
    func saveTask(_ task: CareTask) async throws
    /// Tasks are archived, never deleted, so History keeps what they were.
    func archiveTask(_ id: TaskID, at date: Date) async throws
}

/// Occurrences change only through named actions, so a server can enforce the rules (a claim
/// succeeds only if nobody holds it). The repository works out the due time from the task's
/// schedule and the pet's timezone; a slot that isn't scheduled is `.notFound`.
public protocol OccurrenceRepository: Sendable {
    /// Recorded occurrences of the pets' tasks on days `from` through `to`, in each pet's
    /// timezone. Untouched slots aren't stored.
    func occurrences(for pets: Set<PetID>, from: LocalDate, to: LocalDate) async throws -> [TaskOccurrence]
    @discardableResult
    func claim(_ id: OccurrenceID, by member: MemberID, at date: Date) async throws -> TaskOccurrence
    @discardableResult
    func release(_ id: OccurrenceID, by member: MemberID) async throws -> TaskOccurrence
    @discardableResult
    func complete(_ id: OccurrenceID, with completion: TaskOccurrence.Completion) async throws -> TaskOccurrence
    @discardableResult
    func undoCompletion(_ id: OccurrenceID) async throws -> TaskOccurrence
    /// Adds or changes the quick answer, note and photo on a completion already logged.
    @discardableResult
    func updateCompletionDetails(_ id: OccurrenceID, quickAnswer: QuickAnswer?, note: String,
                                 photo: PhotoRef?) async throws -> TaskOccurrence
}

public protocol UpdateRepository: Sendable {
    /// One page of the pets' updates, newest first: up to `limit` posted before `before`
    /// (or the newest, when nil). Pass the last one's date to get the next page.
    func updates(for pets: Set<PetID>, before: Date?, limit: Int) async throws -> [PetUpdate]
    func post(_ update: PetUpdate) async throws
}

/// Everything the app reads and writes.
public typealias CareRepository = UserRepository & PetRepository & TeamRepository & TaskRepository
    & OccurrenceRepository & UpdateRepository

/// All of one user's data at once, for a cold start.
public struct CareSnapshot: Sendable, Equatable {
    public var users: [UserProfile]
    public var pets: [PetProfile]
    public var notes: [InstructionNote]
    public var contacts: [EmergencyContact]
    public var team: [CareTeamMember]
    public var invitations: [Invitation]
    public var tasks: [CareTask]
    public var occurrences: [TaskOccurrence]
    public var updates: [PetUpdate]

    public init(users: [UserProfile] = [], pets: [PetProfile] = [], notes: [InstructionNote] = [],
                contacts: [EmergencyContact] = [], team: [CareTeamMember] = [], invitations: [Invitation] = [],
                tasks: [CareTask] = [], occurrences: [TaskOccurrence] = [], updates: [PetUpdate] = []) {
        self.users = users
        self.pets = pets
        self.notes = notes
        self.contacts = contacts
        self.team = team
        self.invitations = invitations
        self.tasks = tasks
        self.occurrences = occurrences
        self.updates = updates
    }
}

public extension UserRepository where Self: PetRepository & TeamRepository & TaskRepository
    & OccurrenceRepository & UpdateRepository {
    /// Loads what `user` can see at `now`: their pets and everything on them, occurrences on days
    /// `from` through `to`, and the newest `updatesLimit` updates. One query per kind of record.
    func snapshot(for user: UserID, at now: Date, occurrencesFrom from: LocalDate, to: LocalDate,
                  updatesLimit: Int = 100) async throws -> CareSnapshot {
        var snapshot = CareSnapshot()
        snapshot.pets = try await pets(visibleTo: user, at: now)
        let ids = Set(snapshot.pets.map(\.id))
        snapshot.notes = try await notes(for: ids)
        snapshot.contacts = try await contacts(for: ids)
        snapshot.team = try await team(for: ids)
        snapshot.invitations = try await invitations(for: ids)
        snapshot.tasks = try await tasks(for: ids, includingArchived: true)
        snapshot.occurrences = try await occurrences(for: ids, from: from, to: to)
        snapshot.updates = try await updates(for: ids, before: nil, limit: updatesLimit)
        snapshot.users = try await users(Set(snapshot.team.map(\.userID)).union([user]))
        return snapshot
    }
}
