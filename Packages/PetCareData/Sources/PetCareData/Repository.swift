import Foundation
import PetCareDomain

public enum RepositoryError: Error, Equatable {
    case notFound
    /// The occurrence action broke a rule, such as claiming a task someone else holds.
    case rejected(TaskOccurrence.ActionError)
}

public protocol UserRepository: Sendable {
    func users() async throws -> [UserProfile]
    func saveUser(_ user: UserProfile) async throws
}

public protocol PetRepository: Sendable {
    /// Pets `user` can see at `now`: those they're on the care team for, within any access window.
    func pets(visibleTo user: UserID, at now: Date) async throws -> [PetProfile]
    func savePet(_ pet: PetProfile) async throws
}

public protocol TeamRepository: Sendable {
    /// Everyone on the pet's care team, pending invites included, in the order they were added.
    func team(for pet: PetID) async throws -> [CareTeamMember]
    func saveMember(_ member: CareTeamMember) async throws
    func removeMember(_ id: MemberID) async throws
}

public protocol TaskRepository: Sendable {
    /// The pet's tasks in routine order. Archived tasks only when asked for (History needs them).
    func tasks(for pet: PetID, includingArchived: Bool) async throws -> [CareTask]
    func saveTask(_ task: CareTask) async throws
    /// Tasks are archived, never deleted, so History keeps what they were.
    func archiveTask(_ id: TaskID, at date: Date) async throws
}

/// Occurrences change only through named actions, so a server can enforce the rules
/// (a claim succeeds only if nobody holds it).
public protocol OccurrenceRepository: Sendable {
    /// Recorded occurrences of the pet's tasks due in `from..<to`. Untouched slots aren't stored.
    func occurrences(for pet: PetID, from: Date, to: Date) async throws -> [TaskOccurrence]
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
    func updateCompletionDetails(_ id: OccurrenceID, quickAnswer: String?, note: String,
                                 photo: PhotoRef?) async throws -> TaskOccurrence
}

public protocol UpdateRepository: Sendable {
    /// The pet's updates, oldest first.
    func updates(for pet: PetID) async throws -> [PetUpdate]
    func post(_ update: PetUpdate) async throws
}

/// Everything the app reads and writes.
public typealias CareRepository = UserRepository & PetRepository & TeamRepository & TaskRepository
    & OccurrenceRepository & UpdateRepository

/// All of one user's data at once, for a cold start.
public struct CareSnapshot: Sendable, Equatable {
    public var users: [UserProfile]
    public var pets: [PetProfile]
    public var team: [CareTeamMember]
    public var tasks: [CareTask]
    public var occurrences: [TaskOccurrence]
    public var updates: [PetUpdate]

    public init(users: [UserProfile] = [], pets: [PetProfile] = [], team: [CareTeamMember] = [],
                tasks: [CareTask] = [], occurrences: [TaskOccurrence] = [], updates: [PetUpdate] = []) {
        self.users = users
        self.pets = pets
        self.team = team
        self.tasks = tasks
        self.occurrences = occurrences
        self.updates = updates
    }
}

public extension UserRepository where Self: PetRepository & TeamRepository & TaskRepository
    & OccurrenceRepository & UpdateRepository {
    /// Loads what `user` can see at `now`, with occurrences from `from` up to `to`.
    func snapshot(for user: UserID, at now: Date, occurrencesFrom from: Date, to: Date) async throws -> CareSnapshot {
        var snapshot = CareSnapshot(users: try await users())
        snapshot.pets = try await pets(visibleTo: user, at: now)
        for pet in snapshot.pets {
            snapshot.team += try await team(for: pet.id)
            snapshot.tasks += try await tasks(for: pet.id, includingArchived: true)
            snapshot.occurrences += try await occurrences(for: pet.id, from: from, to: to)
            snapshot.updates += try await updates(for: pet.id)
        }
        return snapshot
    }
}
