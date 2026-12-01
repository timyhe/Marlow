import Foundation
import Testing
import PetCareDomain
@testable import PetCareData

let newYork = TimeZone(identifier: "America/New_York")!
/// Monday Nov 30 2026, 10:00 in New York.
let now = try! Date("2026-11-30T10:00:00-05:00", strategy: .iso8601)
let today = LocalDate(now, in: newYork)
let both: Set<PetID> = [SampleData.felix, SampleData.mochi]

func seeded() -> InMemoryRepository {
    InMemoryRepository(SampleData.snapshot(now: now, timeZone: newYork))
}

@Suite("Sample data")
struct SampleDataTests {
    let snapshot = SampleData.snapshot(now: now, timeZone: newYork)

    func role(of user: UserID, for pet: PetID) -> Role? {
        snapshot.team.first { $0.userID == user && $0.petID == pet }?.role
    }

    @Test func brianOwnsFelixAndSitsMochi() {
        #expect(role(of: SampleData.brian, for: SampleData.felix) == .admin)
        #expect(role(of: SampleData.brian, for: SampleData.mochi) == .regularSitter)
        #expect(role(of: SampleData.kayla, for: SampleData.felix) == .coOwner)
        #expect(role(of: SampleData.kayla, for: SampleData.mochi) == .admin)
        #expect(role(of: SampleData.andrew, for: SampleData.felix) == .petSitter)
        #expect(role(of: SampleData.andrew, for: SampleData.mochi) == nil)
    }

    @Test func everyTeamFollowsTheRules() {
        for pet in snapshot.pets {
            #expect(TeamRules.problems(in: snapshot.team.filter { $0.petID == pet.id }).isEmpty, "\(pet.name)")
        }
    }

    @Test func mayaIsAnOpenInviteAndAndrewsWasAccepted() {
        let open = snapshot.invitations.filter(\.isOpen)
        #expect(open.map(\.name) == ["Maya"])
        #expect(snapshot.invitations.first { $0.code == SampleData.demoInviteCode }?.acceptedBy == SampleData.andrew)
    }

    @Test func andrewIsSittingThisWeekAndOnDuty() throws {
        let andrew = try #require(snapshot.team.first { $0.userID == SampleData.andrew })
        #expect(andrew.terms.accessStatus(on: today) == .active)
        let felixTeam = snapshot.team.filter { $0.petID == SampleData.felix }
        #expect(OnDuty.team(felixTeam, on: today).map(\.userID) == [SampleData.andrew])
        #expect(OnDuty.team(felixTeam, on: today.adding(days: 4)).map(\.userID) == [SampleData.brian, SampleData.kayla])
    }

    @Test func felixRoutineIsInTimeOrder() {
        let felix = snapshot.tasks.filter { $0.petID == SampleData.felix }.sorted { $0.routineOrder < $1.routineOrder }
        #expect(felix.map(\.title) == ["Morning potty", "Joint supplement", "Breakfast", "Walk", "Park & social time",
                                       "Afternoon potty", "Treats", "Last water", "Bedtime potty"])
        #expect(felix.map(\.routineOrder) == Array(0..<9))
    }

    @Test func todayIsDoneOnlyUpTo20MinutesAgo() {
        // At 10:00, slots due by 9:40 are done (8:00, 8:15, 8:15); noon onwards are open.
        let doneToday = snapshot.occurrences.filter { $0.id.day == today }
        #expect(doneToday.count == 3)
        #expect(doneToday.allSatisfy { $0.completion != nil && $0.due.addingTimeInterval(1200) < now })
    }

    @Test func completionsAndUpdatesAreCreditedToTeamMembers() {
        let memberIDs = Set(snapshot.team.map(\.id))
        #expect(snapshot.occurrences.allSatisfy { memberIDs.contains($0.completion!.by) })
        #expect(snapshot.updates.allSatisfy { memberIDs.contains($0.by) })
    }

    @Test func quickAnswersAreKeys() {
        let breakfast = snapshot.tasks.first { $0.title == "Breakfast" }!
        #expect(snapshot.occurrences.filter { $0.taskID == breakfast.id }.allSatisfy { $0.completion?.quickAnswer == .ateAll })
    }

    @Test func notesAndContactsAreOrderedRecords() {
        let notes = snapshot.notes.filter { $0.petID == SampleData.felix }
        #expect(notes.map(\.title) == ["Personality", "Bedtime", "Leash & walks"])
        #expect(notes.map(\.sortOrder) == [0, 1, 2])
        #expect(snapshot.contacts.filter { $0.petID == SampleData.mochi }.map(\.name) == ["Kayla"])
    }

    @Test func everyRecordStartsSavedOnce() {
        #expect(snapshot.pets.allSatisfy { $0.revision == 1 })
        #expect(snapshot.tasks.allSatisfy { $0.revision == 1 })
        #expect(snapshot.team.allSatisfy { $0.revision == 1 })
    }

    @Test func noDoorCodesOrWiFi() throws {
        let json = String(decoding: try JSONEncoder().encode(snapshot.pets), as: UTF8.self)
        #expect(!json.contains("4821"))
        #expect(!json.lowercased().contains("wifi"))
    }

    @Test func seedsOnADaylightSavingDay() {
        let springForward = try! Date("2026-03-08T12:00:00-04:00", strategy: .iso8601)
        let snapshot = SampleData.snapshot(now: springForward, timeZone: newYork)
        let felixToday = snapshot.occurrences.filter { $0.id.day == LocalDate(springForward, in: newYork) }
        // 8:00, 8:15, 8:15 are done, all in EDT; the 12:00 walk isn't yet.
        #expect(felixToday.count == 3)
        #expect(felixToday.map(\.due).min() == (try! Date("2026-03-08T08:00:00-04:00", strategy: .iso8601)))
    }

    @Test func snapshotRoundTripsAsJSON() throws {
        let encoder = JSONEncoder(), decoder = JSONDecoder()
        #expect(try decoder.decode([PetProfile].self, from: encoder.encode(snapshot.pets)) == snapshot.pets)
        #expect(try decoder.decode([CareTask].self, from: encoder.encode(snapshot.tasks)) == snapshot.tasks)
        #expect(try decoder.decode([TaskOccurrence].self, from: encoder.encode(snapshot.occurrences)) == snapshot.occurrences)
        #expect(try decoder.decode([CareTeamMember].self, from: encoder.encode(snapshot.team)) == snapshot.team)
        #expect(try decoder.decode([Invitation].self, from: encoder.encode(snapshot.invitations)) == snapshot.invitations)
    }
}

@Suite("In-memory repository")
struct InMemoryRepositoryTests {
    func walk(_ repo: InMemoryRepository) async throws -> CareTask {
        try await repo.tasks(for: [SampleData.felix], includingArchived: false).first { $0.title == "Walk" }!
    }

    func member(_ repo: InMemoryRepository, _ user: UserID, of pet: PetID = SampleData.felix) async throws -> CareTeamMember {
        try await repo.team(for: [pet]).first { $0.userID == user }!
    }

    @Test func petsFollowTeamMembershipAndAccessWindows() async throws {
        let repo = seeded()
        #expect(try await repo.pets(visibleTo: SampleData.brian, at: now).map(\.name) == ["Felix", "Mochi"])
        #expect(try await repo.pets(visibleTo: SampleData.andrew, at: now).map(\.name) == ["Felix"])
        // Andrew's access ends after his last day.
        let nextWeek = now.addingTimeInterval(5 * 86_400)
        #expect(try await repo.pets(visibleTo: SampleData.andrew, at: nextWeek).isEmpty)
        #expect(try await repo.pets(visibleTo: UserID(), at: now).isEmpty)
    }

    @Test func staleSavesConflict() async throws {
        let repo = seeded()
        let felix = try await repo.pets(visibleTo: SampleData.brian, at: now).first { $0.id == SampleData.felix }!
        var brians = felix.revised(at: now)
        brians.medical = "Updated by Brian"
        try await repo.savePet(brians)
        // Kayla edited the copy she loaded before Brian's save.
        var kaylas = felix.revised(at: now)
        kaylas.breed = "Poodle mix"
        await #expect(throws: RepositoryError.conflict) { try await repo.savePet(kaylas) }
        // Saving an unchanged revision is a conflict too.
        await #expect(throws: RepositoryError.conflict) { try await repo.savePet(felix) }
    }

    @Test func notesAreSavedOnTheirOwn() async throws {
        let repo = seeded()
        var notes = try await repo.notes(for: [SampleData.felix])
        // Two people editing different notes don't collide.
        notes[0].body = "Loves everyone."
        notes[1].body = "Lights out at 11."
        try await repo.saveNote(notes[0].revised(at: now))
        try await repo.saveNote(notes[1].revised(at: now))
        let new = InstructionNote(petID: SampleData.felix, title: "Vet", body: "Hates the car.", sortOrder: 3).revised(at: now)
        try await repo.saveNote(new)
        try await repo.deleteNote(notes[2].id)
        #expect(try await repo.notes(for: [SampleData.felix]).map(\.body) == ["Loves everyone.", "Lights out at 11.", "Hates the car."])
    }

    @Test func teamAlwaysHasOneAdmin() async throws {
        let repo = seeded()
        let brian = try await member(repo, SampleData.brian)
        let kayla = try await member(repo, SampleData.kayla)
        await #expect(throws: RepositoryError.invalidTeam([.noAdmin])) { try await repo.removeMember(brian.id) }

        var secondAdmin = kayla.revised(at: now)
        secondAdmin.terms.setRole(.admin)
        await #expect(throws: RepositoryError.invalidTeam([.severalAdmins])) { try await repo.saveMember(secondAdmin) }

        try await repo.transferAdmin(of: SampleData.felix, to: kayla.id)
        #expect(try await member(repo, SampleData.kayla).role == .admin)
        #expect(try await member(repo, SampleData.brian).role == .coOwner)
        try await repo.removeMember(brian.id)
    }

    @Test func acceptingAnInvite() async throws {
        let repo = seeded()
        let sam = UserID()
        #expect(try await repo.invitation(code: "my4p9r").name == "Maya", "Codes aren't case sensitive")
        let joined = try await repo.acceptInvitation(code: "MY4P9R", by: sam, at: now)
        #expect(joined.role == .regularSitter)
        #expect(try await repo.pets(visibleTo: sam, at: now).map(\.name) == ["Felix"])
        #expect(try await repo.invitations(for: both).isEmpty, "No longer open")
        await #expect(throws: RepositoryError.invitationUnavailable) {
            try await repo.acceptInvitation(code: "MY4P9R", by: UserID(), at: now)
        }
        // The demo code was already used by Andrew.
        await #expect(throws: RepositoryError.invitationUnavailable) {
            try await repo.invitation(code: SampleData.demoInviteCode)
        }
    }

    @Test func joiningTwiceIsRejected() async throws {
        let repo = seeded()
        await #expect(throws: RepositoryError.invalidTeam([.duplicateUser(SampleData.brian)])) {
            try await repo.acceptInvitation(code: "MY4P9R", by: SampleData.brian, at: now)
        }
    }

    @Test func claimIsExclusive() async throws {
        let repo = seeded()
        let brian = try await member(repo, SampleData.brian).id
        let kayla = try await member(repo, SampleData.kayla).id
        let walk = try await walk(repo)
        let slot = OccurrenceID(taskID: walk.id, scheduleID: walk.schedules[0].id, day: today)

        let claimed = try await repo.claim(slot, by: brian, at: now)
        #expect(claimed.due == (try! Date("2026-11-30T12:00:00-05:00", strategy: .iso8601)), "Due time from the schedule")
        await #expect(throws: RepositoryError.rejected(.alreadyClaimed(by: brian))) {
            try await repo.claim(slot, by: kayla, at: now)
        }
        try await repo.release(slot, by: brian)
        try await repo.claim(slot, by: kayla, at: now)
    }

    @Test func unscheduledSlotsAreRejected() async throws {
        let repo = seeded()
        let walk = try await walk(repo)
        await #expect(throws: RepositoryError.notFound) {
            try await repo.complete(OccurrenceID(taskID: walk.id, scheduleID: ScheduleID(), day: today),
                                    with: .init(by: MemberID(), at: now))
        }
        await #expect(throws: RepositoryError.notFound) {
            try await repo.complete(OccurrenceID(taskID: TaskID(), scheduleID: walk.schedules[0].id, day: today),
                                    with: .init(by: MemberID(), at: now))
        }
    }

    @Test func completeAddDetailsAndUndo() async throws {
        let repo = seeded()
        let brian = try await member(repo, SampleData.brian).id
        let walk = try await walk(repo)
        let slot = OccurrenceID(taskID: walk.id, scheduleID: walk.schedules[0].id, day: today)

        let before = try await repo.occurrences(for: both, from: today, to: today).count
        try await repo.complete(slot, with: .init(by: brian, at: now))
        let photo = PhotoRef.stored("photos/walk.jpg")
        let detailed = try await repo.updateCompletionDetails(slot, quickAnswer: .minutes30, note: "Good boy", photo: photo)
        #expect(detailed.completion?.quickAnswer == .minutes30)
        #expect(detailed.completion?.photo == photo)
        #expect(try await repo.occurrences(for: both, from: today, to: today).count == before + 1)

        try await repo.undoCompletion(slot)
        // Nothing left on the slot, so it's no longer stored.
        #expect(try await repo.occurrences(for: both, from: today, to: today).count == before)
        await #expect(throws: RepositoryError.rejected(.notCompleted)) { try await repo.undoCompletion(slot) }
    }

    @Test func occurrencesByDayRange() async throws {
        let repo = seeded()
        let felixOnly = try await repo.occurrences(for: [SampleData.felix], from: today.adding(days: -3), to: today.adding(days: -1))
        #expect(felixOnly.count == 27, "9 tasks × 3 days")
        #expect(try await repo.occurrences(for: [SampleData.mochi], from: today.adding(days: -1), to: today.adding(days: -1)).count == 3)
    }

    @Test func archivedTasksLeaveTheRoutineButNotHistory() async throws {
        let repo = seeded()
        let walk = try await walk(repo)
        try await repo.archiveTask(walk.id, at: now)
        #expect(try await !repo.tasks(for: both, includingArchived: false).contains { $0.id == walk.id })
        #expect(try await repo.tasks(for: both, includingArchived: true).contains { $0.id == walk.id })
        let history = try await repo.occurrences(for: both, from: today.adding(days: -30), to: today)
        #expect(history.contains { $0.taskID == walk.id })
    }

    @Test func updatesComeInPagesNewestFirst() async throws {
        let repo = seeded()
        let first = try await repo.updates(for: both, before: nil, limit: 2)
        #expect(first.map(\.text) == ["Out like a light.", "Felix made a new best friend at the dog run!"])
        let next = try await repo.updates(for: both, before: first.last!.at, limit: 2)
        #expect(next.map(\.text) == ["Settled in great! Ate all his breakfast."])

        let arrived = PetUpdate(petID: SampleData.felix, at: now, by: MemberID(), kind: .arrived)
        try await repo.post(arrived)
        try await repo.post(arrived)
        #expect(try await repo.updates(for: both, before: nil, limit: 10).filter { $0.id == arrived.id }.count == 1,
                "Posting is idempotent")
    }

    @Test func snapshotLoadsOnlyWhatTheUserCanSee() async throws {
        let repo = seeded()
        let andrews = try await repo.snapshot(for: SampleData.andrew, at: now,
                                              occurrencesFrom: today.adding(days: -7), to: today)
        #expect(andrews.pets.map(\.name) == ["Felix"])
        #expect(Set(andrews.team.map(\.petID)) == [SampleData.felix])
        #expect(andrews.tasks.allSatisfy { $0.petID == SampleData.felix })
        #expect(andrews.updates.count == 3)
        #expect(Set(andrews.users.map(\.displayName)) == ["Andrew", "Brian", "Kayla"], "Teammates' profiles")

        let brians = try await repo.snapshot(for: SampleData.brian, at: now,
                                             occurrencesFrom: today.adding(days: -7), to: today)
        #expect(brians.pets.count == 2)
        #expect(brians.tasks.count == 12)
        #expect(brians.invitations.map(\.name) == ["Maya"])
    }
}
