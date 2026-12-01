import Foundation
import PetCareDomain

/// Keeps everything in memory; it resets when the app relaunches. Backs the prototype's demo
/// mode, SwiftUI previews and tests, with no network. Enforces the same rules a server will:
/// revisions, team rules, occurrence actions.
public actor InMemoryRepository: CareRepository {
    private var userList: [UserProfile]
    private var petList: [PetProfile]
    private var noteList: [InstructionNote]
    private var contactList: [EmergencyContact]
    private var members: [CareTeamMember]
    private var invitationList: [Invitation]
    private var taskList: [CareTask]
    private var recorded: [OccurrenceID: TaskOccurrence]
    private var updateList: [PetUpdate]

    public init(_ snapshot: CareSnapshot = CareSnapshot()) {
        userList = snapshot.users
        petList = snapshot.pets
        noteList = snapshot.notes
        contactList = snapshot.contacts
        members = snapshot.team
        invitationList = snapshot.invitations
        taskList = snapshot.tasks
        recorded = Dictionary(snapshot.occurrences.map { ($0.id, $0) }, uniquingKeysWith: { _, last in last })
        updateList = snapshot.updates
    }

    // MARK: Users

    public func users(_ ids: Set<UserID>) throws -> [UserProfile] {
        userList.filter { ids.contains($0.id) }
    }

    public func saveUser(_ user: UserProfile) throws {
        try saveRevision(user, in: &userList)
    }

    // MARK: Pets

    public func pets(visibleTo user: UserID, at now: Date) throws -> [PetProfile] {
        petList.filter { pet in
            let today = LocalDate(now, in: pet.timeZone)
            return members.contains { $0.petID == pet.id && $0.userID == user && $0.terms.canView(on: today) }
        }
    }

    public func savePet(_ pet: PetProfile) throws {
        try saveRevision(pet, in: &petList)
    }

    public func notes(for pets: Set<PetID>) throws -> [InstructionNote] {
        noteList.filter { pets.contains($0.petID) }.sorted { ($0.petID, $0.sortOrder) < ($1.petID, $1.sortOrder) }
    }

    public func saveNote(_ note: InstructionNote) throws {
        try saveRevision(note, in: &noteList)
    }

    public func deleteNote(_ id: NoteID) throws {
        guard noteList.contains(where: { $0.id == id }) else { throw RepositoryError.notFound }
        noteList.removeAll { $0.id == id }
    }

    public func contacts(for pets: Set<PetID>) throws -> [EmergencyContact] {
        contactList.filter { pets.contains($0.petID) }.sorted { ($0.petID, $0.sortOrder) < ($1.petID, $1.sortOrder) }
    }

    public func saveContact(_ contact: EmergencyContact) throws {
        try saveRevision(contact, in: &contactList)
    }

    public func deleteContact(_ id: ContactID) throws {
        guard contactList.contains(where: { $0.id == id }) else { throw RepositoryError.notFound }
        contactList.removeAll { $0.id == id }
    }

    // MARK: Team

    public func team(for pets: Set<PetID>) throws -> [CareTeamMember] {
        members.filter { pets.contains($0.petID) }
    }

    public func saveMember(_ member: CareTeamMember) throws {
        var after = members
        try saveRevision(member, in: &after)
        try checkTeam(of: member.petID, in: after)
        members = after
    }

    public func removeMember(_ id: MemberID) throws {
        guard let member = members.first(where: { $0.id == id }) else { throw RepositoryError.notFound }
        let after = members.filter { $0.id != id }
        try checkTeam(of: member.petID, in: after)
        members = after
    }

    public func transferAdmin(of pet: PetID, to member: MemberID) throws {
        let team = members.filter { $0.petID == pet }
        // Only a co-owner can take over.
        guard let changed = TeamRules.transferAdmin(in: team, to: member) else { throw RepositoryError.notFound }
        for var m in changed {
            m.revision += 1
            if let i = members.firstIndex(where: { $0.id == m.id }) { members[i] = m }
        }
    }

    public func invitations(for pets: Set<PetID>) throws -> [Invitation] {
        invitationList.filter { pets.contains($0.petID) && $0.isOpen }
    }

    public func saveInvitation(_ invitation: Invitation) throws {
        try saveRevision(invitation, in: &invitationList)
    }

    public func invitation(code: String) throws -> Invitation {
        guard let invite = invitationList.first(where: { $0.code == code.uppercased() && $0.isOpen }) else {
            throw RepositoryError.invitationUnavailable
        }
        return invite
    }

    public func acceptInvitation(code: String, by user: UserID, at date: Date) throws -> CareTeamMember {
        let invite = try invitation(code: code)
        var (accepted, member) = invite.accept(by: user, at: date)
        member.revision = 1
        let after = members + [member]
        try checkTeam(of: invite.petID, in: after)
        members = after
        accepted.revision += 1
        invitationList = invitationList.map { $0.id == accepted.id ? accepted : $0 }
        return member
    }

    private func checkTeam(of pet: PetID, in team: [CareTeamMember]) throws {
        let problems = TeamRules.problems(in: team.filter { $0.petID == pet })
        if !problems.isEmpty { throw RepositoryError.invalidTeam(problems) }
    }

    // MARK: Tasks

    public func tasks(for pets: Set<PetID>, includingArchived: Bool) throws -> [CareTask] {
        taskList
            .filter { pets.contains($0.petID) && (includingArchived || !$0.isArchived) }
            .sorted { ($0.petID, $0.routineOrder) < ($1.petID, $1.routineOrder) }
    }

    public func saveTask(_ task: CareTask) throws {
        try saveRevision(task, in: &taskList)
    }

    public func archiveTask(_ id: TaskID, at date: Date) throws {
        guard let i = taskList.firstIndex(where: { $0.id == id }) else { throw RepositoryError.notFound }
        taskList[i].archivedAt = date
        taskList[i].revision += 1
        taskList[i].updatedAt = date
    }

    // MARK: Occurrences

    public func occurrences(for pets: Set<PetID>, from: LocalDate, to: LocalDate) throws -> [TaskOccurrence] {
        let tasks = Set(taskList.filter { pets.contains($0.petID) }.map(\.id))
        return recorded.values
            .filter { tasks.contains($0.taskID) && $0.id.day >= from && $0.id.day <= to }
            .sorted { $0.due < $1.due }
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
    public func updateCompletionDetails(_ id: OccurrenceID, quickAnswer: QuickAnswer?, note: String,
                                        photo: PhotoRef?) throws -> TaskOccurrence {
        try act(on: id) { occurrence in
            guard occurrence.completion != nil else { throw TaskOccurrence.ActionError.notCompleted }
            occurrence.completion?.quickAnswer = quickAnswer
            occurrence.completion?.note = note
            occurrence.completion?.photo = photo
        }
    }

    /// Applies an action to a slot, creating its row on first touch and dropping it once empty.
    private func act(on id: OccurrenceID, _ change: (inout TaskOccurrence) throws -> Void) throws -> TaskOccurrence {
        var occurrence = try recorded[id] ?? emptySlot(id)
        do {
            try change(&occurrence)
        } catch let error as TaskOccurrence.ActionError {
            throw RepositoryError.rejected(error)
        }
        recorded[id] = occurrence.isEmpty ? nil : occurrence
        return occurrence
    }

    /// The untouched slot for `id`, with its due time from the schedule in the pet's timezone.
    private func emptySlot(_ id: OccurrenceID) throws -> TaskOccurrence {
        guard let task = taskList.first(where: { $0.id == id.taskID }),
              let pet = petList.first(where: { $0.id == task.petID }),
              let schedule = task.schedules.first(where: { $0.id == id.scheduleID }),
              let due = schedule.due(on: id.day, in: pet.timeZone) else { throw RepositoryError.notFound }
        return TaskOccurrence(id: id, due: due)
    }

    // MARK: Updates

    public func updates(for pets: Set<PetID>, before: Date?, limit: Int) throws -> [PetUpdate] {
        Array(updateList
            .filter { update in pets.contains(update.petID) && (before.map { update.at < $0 } ?? true) }
            .sorted { $0.at > $1.at }
            .prefix(limit))
    }

    public func post(_ update: PetUpdate) throws {
        guard !updateList.contains(where: { $0.id == update.id }) else { return }
        updateList.append(update)
    }

    // MARK: Helpers

    /// Stores `value` if it's the next revision of what's there (or a first save).
    private func saveRevision<T: Identifiable & Revisioned>(_ value: T, in list: inout [T]) throws {
        let index = list.firstIndex { $0.id == value.id }
        guard value.follows(index.map { list[$0] }) else { throw RepositoryError.conflict }
        if let index { list[index] = value } else { list.append(value) }
    }
}
