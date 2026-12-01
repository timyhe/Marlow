import Foundation
import PetCareDomain

/// Keeps everything in memory; it resets when the app relaunches. Backs the prototype's demo
/// mode, SwiftUI previews and tests, with no network.
public actor InMemoryRepository: CareRepository {
    private var userList: [UserProfile]
    private var petList: [PetProfile]
    private var members: [CareTeamMember]
    private var taskList: [CareTask]
    private var recorded: [OccurrenceID: TaskOccurrence]
    private var updateList: [PetUpdate]

    public init(_ snapshot: CareSnapshot = CareSnapshot()) {
        userList = snapshot.users
        petList = snapshot.pets
        members = snapshot.team
        taskList = snapshot.tasks
        recorded = Dictionary(snapshot.occurrences.map { ($0.id, $0) }, uniquingKeysWith: { _, last in last })
        updateList = snapshot.updates
    }

    // MARK: Users

    public func users() throws -> [UserProfile] { userList }

    public func saveUser(_ user: UserProfile) throws {
        upsert(user, into: &userList)
    }

    // MARK: Pets

    public func pets(visibleTo user: UserID, at now: Date) throws -> [PetProfile] {
        petList.filter { pet in
            let today = LocalDate(now, in: pet.timeZone)
            return members.contains { $0.petID == pet.id && $0.userID == user && $0.canView(on: today) }
        }
    }

    public func savePet(_ pet: PetProfile) throws {
        upsert(pet, into: &petList)
    }

    // MARK: Team

    public func team(for pet: PetID) throws -> [CareTeamMember] {
        members.filter { $0.petID == pet }
    }

    public func saveMember(_ member: CareTeamMember) throws {
        upsert(member, into: &members)
    }

    public func removeMember(_ id: MemberID) throws {
        guard members.contains(where: { $0.id == id }) else { throw RepositoryError.notFound }
        members.removeAll { $0.id == id }
    }

    // MARK: Tasks

    public func tasks(for pet: PetID, includingArchived: Bool) throws -> [CareTask] {
        taskList
            .filter { $0.petID == pet && (includingArchived || !$0.isArchived) }
            .sorted { $0.routineOrder < $1.routineOrder }
    }

    public func saveTask(_ task: CareTask) throws {
        upsert(task, into: &taskList)
    }

    public func archiveTask(_ id: TaskID, at date: Date) throws {
        guard let i = taskList.firstIndex(where: { $0.id == id }) else { throw RepositoryError.notFound }
        taskList[i].archivedAt = date
    }

    // MARK: Occurrences

    public func occurrences(for pet: PetID, from: Date, to: Date) throws -> [TaskOccurrence] {
        let tasks = Set(taskList.filter { $0.petID == pet }.map(\.id))
        return recorded.values
            .filter { tasks.contains($0.taskID) && $0.due >= from && $0.due < to }
            .sorted { ($0.due, $0.taskID) < ($1.due, $1.taskID) }
    }

    @discardableResult
    public func claim(_ id: OccurrenceID, by member: MemberID, at date: Date) throws -> TaskOccurrence {
        try act(on: id) { try $0.claim(by: member, at: date) }
    }

    @discardableResult
    public func release(_ id: OccurrenceID, by member: MemberID) throws -> TaskOccurrence {
        try act(on: id) { try $0.release(by: member) }
    }

    @discardableResult
    public func complete(_ id: OccurrenceID, with completion: TaskOccurrence.Completion) throws -> TaskOccurrence {
        try act(on: id) { try $0.complete(completion) }
    }

    @discardableResult
    public func undoCompletion(_ id: OccurrenceID) throws -> TaskOccurrence {
        try act(on: id) { try $0.undo() }
    }

    @discardableResult
    public func updateCompletionDetails(_ id: OccurrenceID, quickAnswer: String?, note: String,
                                        photo: PhotoRef?) throws -> TaskOccurrence {
        try act(on: id) { occurrence in
            guard occurrence.completion != nil else { throw TaskOccurrence.ActionError.notCompleted }
            occurrence.completion?.quickAnswer = quickAnswer
            occurrence.completion?.note = note
            occurrence.completion?.photo = photo
        }
    }

    /// Applies an action to a slot, creating its row on first touch and dropping it once empty.
    private func act(on id: OccurrenceID,
                     _ change: (inout TaskOccurrence) throws -> Void) throws -> TaskOccurrence {
        guard taskList.contains(where: { $0.id == id.taskID }) else { throw RepositoryError.notFound }
        var occurrence = recorded[id] ?? TaskOccurrence(taskID: id.taskID, due: id.due)
        do {
            try change(&occurrence)
        } catch let error as TaskOccurrence.ActionError {
            throw RepositoryError.rejected(error)
        }
        recorded[id] = occurrence.isEmpty ? nil : occurrence
        return occurrence
    }

    // MARK: Updates

    public func updates(for pet: PetID) throws -> [PetUpdate] {
        updateList.filter { $0.petID == pet }.sorted { $0.at < $1.at }
    }

    public func post(_ update: PetUpdate) throws {
        upsert(update, into: &updateList)
    }

    // MARK: Helpers

    private func upsert<T: Identifiable>(_ value: T, into list: inout [T]) {
        if let i = list.firstIndex(where: { $0.id == value.id }) {
            list[i] = value
        } else {
            list.append(value)
        }
    }
}
