import Foundation
import Testing
import PetCareDomain
@testable import PetCareData

let newYork = TimeZone(identifier: "America/New_York")!
/// Monday Nov 30 2026, 10:00 in New York.
let now = try! Date("2026-11-30T10:00:00-05:00", strategy: .iso8601)
let today = LocalDate(now, in: newYork)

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

    @Test func eachPetHasExactlyOneAdmin() {
        for pet in snapshot.pets {
            #expect(snapshot.team.filter { $0.petID == pet.id && $0.role == .admin }.count == 1)
        }
    }

    @Test func andrewIsSittingThisWeekAndOnDuty() throws {
        let andrew = try #require(snapshot.team.first { $0.userID == SampleData.andrew })
        #expect(andrew.accessStatus(on: today) == .active)
        #expect(andrew.inviteCode == SampleData.demoInviteCode)
        let felixTeam = snapshot.team.filter { $0.petID == SampleData.felix }
        #expect(OnDuty.team(felixTeam, on: today).map(\.name) == ["Andrew"])
        #expect(OnDuty.team(felixTeam, on: today.adding(days: 4)).map(\.name) == ["Brian", "Kayla"])
    }

    @Test func felixRoutineIsInTimeOrder() {
        let felix = snapshot.tasks.filter { $0.petID == SampleData.felix }.sorted { $0.routineOrder < $1.routineOrder }
        #expect(felix.map(\.title) == ["Morning potty", "Joint supplement", "Breakfast", "Walk", "Park & social time",
                                       "Afternoon potty", "Treats", "Last water", "Bedtime potty"])
        #expect(felix.map(\.routineOrder) == Array(0..<9))
    }

    @Test func todayIsDoneOnlyUpTo20MinutesAgo() {
        // At 10:00, slots due by 9:40 are done (8:00, 8:15, 8:15); noon onwards are open.
        let doneToday = snapshot.occurrences.filter { LocalDate($0.due, in: newYork) == today }
        #expect(doneToday.count == 3)
        #expect(doneToday.allSatisfy { $0.completion != nil && $0.due.addingTimeInterval(1200) < now })
    }

    @Test func completionsAreCreditedToTeamMembers() {
        let memberIDs = Set(snapshot.team.map(\.id))
        #expect(snapshot.occurrences.allSatisfy { memberIDs.contains($0.completion!.by) })
        #expect(snapshot.updates.allSatisfy { memberIDs.contains($0.by) })
    }

    @Test func noDoorCodesOrWiFi() throws {
        let json = String(decoding: try JSONEncoder().encode(snapshot.pets), as: UTF8.self)
        #expect(!json.contains("4821"))
        #expect(!json.lowercased().contains("wifi"))
    }

    @Test func seedsOnADaylightSavingDay() {
        let springForward = try! Date("2026-03-08T12:00:00-04:00", strategy: .iso8601)
        let snapshot = SampleData.snapshot(now: springForward, timeZone: newYork)
        let felixToday = snapshot.occurrences.filter {
            LocalDate($0.due, in: newYork) == LocalDate(springForward, in: newYork)
        }
        // 8:00, 8:15, 8:15 are done, all in EDT; the 12:00 walk isn't yet.
        #expect(felixToday.count == 3)
        #expect(felixToday.map(\.due).min() == (try! Date("2026-03-08T08:00:00-04:00", strategy: .iso8601)))
    }

    @Test func snapshotRoundTripsAsJSON() throws {
        let encoder = JSONEncoder()
        let decoder = JSONDecoder()
        #expect(try decoder.decode([PetProfile].self, from: encoder.encode(snapshot.pets)) == snapshot.pets)
        #expect(try decoder.decode([CareTask].self, from: encoder.encode(snapshot.tasks)) == snapshot.tasks)
        #expect(try decoder.decode([TaskOccurrence].self, from: encoder.encode(snapshot.occurrences)) == snapshot.occurrences)
        #expect(try decoder.decode([CareTeamMember].self, from: encoder.encode(snapshot.team)) == snapshot.team)
    }
}

@Suite("In-memory repository")
struct InMemoryRepositoryTests {
    @Test func petsFollowTeamMembershipAndAccessWindows() async throws {
        let repo = seeded()
        #expect(try await repo.pets(visibleTo: SampleData.brian, at: now).map(\.name) == ["Felix", "Mochi"])
        #expect(try await repo.pets(visibleTo: SampleData.andrew, at: now).map(\.name) == ["Felix"])
        // Andrew's access ends after his last day.
        let nextWeek = now.addingTimeInterval(5 * 86_400)
        #expect(try await repo.pets(visibleTo: SampleData.andrew, at: nextWeek).isEmpty)
        #expect(try await repo.pets(visibleTo: UserID(), at: now).isEmpty)
    }

    @Test func claimIsExclusive() async throws {
        let repo = seeded()
        let team = try await repo.team(for: SampleData.felix)
        let brian = team.first { $0.name == "Brian" }!.id, kayla = team.first { $0.name == "Kayla" }!.id
        let walk = try await repo.tasks(for: SampleData.felix, includingArchived: false).first { $0.title == "Walk" }!
        let slot = OccurrenceID(taskID: walk.id, due: walk.schedule.dueTimes(on: today, in: newYork)[0])

        try await repo.claim(slot, by: brian, at: now)
        await #expect(throws: RepositoryError.rejected(.alreadyClaimed(by: brian))) {
            try await repo.claim(slot, by: kayla, at: now)
        }
        try await repo.release(slot, by: brian)
        try await repo.claim(slot, by: kayla, at: now)
    }

    @Test func completeAddDetailsAndUndo() async throws {
        let repo = seeded()
        let member = try await repo.team(for: SampleData.felix)[0].id
        let walk = try await repo.tasks(for: SampleData.felix, includingArchived: false).first { $0.title == "Walk" }!
        let due = walk.schedule.dueTimes(on: today, in: newYork)[0]
        let slot = OccurrenceID(taskID: walk.id, due: due)
        let dayRange = (today.start(in: newYork), today.end(in: newYork))

        let before = try await repo.occurrences(for: SampleData.felix, from: dayRange.0, to: dayRange.1).count
        try await repo.complete(slot, with: .init(by: member, at: now))
        let photo = PhotoRef(path: "local/walk.jpg")
        let detailed = try await repo.updateCompletionDetails(slot, quickAnswer: "30 min", note: "Good boy", photo: photo)
        #expect(detailed.completion?.quickAnswer == "30 min")
        #expect(detailed.completion?.photo == photo)
        #expect(try await repo.occurrences(for: SampleData.felix, from: dayRange.0, to: dayRange.1).count == before + 1)

        try await repo.undoCompletion(slot)
        // Nothing left on the slot, so it's no longer stored.
        #expect(try await repo.occurrences(for: SampleData.felix, from: dayRange.0, to: dayRange.1).count == before)
        await #expect(throws: RepositoryError.rejected(.notCompleted)) {
            try await repo.undoCompletion(slot)
        }
    }

    @Test func occurrencesForUnknownTasksAreRejected() async {
        await #expect(throws: RepositoryError.notFound) {
            try await seeded().complete(OccurrenceID(taskID: TaskID(), due: now), with: .init(by: MemberID(), at: now))
        }
    }

    @Test func archivedTasksLeaveTheRoutineButNotHistory() async throws {
        let repo = seeded()
        let walk = try await repo.tasks(for: SampleData.felix, includingArchived: false).first { $0.title == "Walk" }!
        try await repo.archiveTask(walk.id, at: now)
        #expect(try await !repo.tasks(for: SampleData.felix, includingArchived: false).contains { $0.id == walk.id })
        #expect(try await repo.tasks(for: SampleData.felix, includingArchived: true).contains { $0.id == walk.id })
        let history = try await repo.occurrences(for: SampleData.felix, from: .distantPast, to: .distantFuture)
        #expect(history.contains { $0.taskID == walk.id })
    }

    @Test func saveAndRemoveTeamMembers() async throws {
        let repo = seeded()
        let sitter = CareTeamMember(petID: SampleData.mochi, name: "Sam", role: .petSitter, status: .invited,
                                    accessStart: today, accessEnd: today.adding(days: 2))
        try await repo.saveMember(sitter)
        #expect(try await repo.team(for: SampleData.mochi).map(\.name) == ["Kayla", "Brian", "Sam"])
        var renamed = sitter
        renamed.name = "Samantha"
        try await repo.saveMember(renamed)
        #expect(try await repo.team(for: SampleData.mochi).last?.name == "Samantha")
        try await repo.removeMember(sitter.id)
        #expect(try await repo.team(for: SampleData.mochi).count == 2)
        await #expect(throws: RepositoryError.notFound) { try await repo.removeMember(sitter.id) }
    }

    @Test func snapshotLoadsOnlyWhatTheUserCanSee() async throws {
        let repo = seeded()
        let andrews = try await repo.snapshot(for: SampleData.andrew, at: now,
                                              occurrencesFrom: .distantPast, to: .distantFuture)
        #expect(andrews.pets.map(\.name) == ["Felix"])
        #expect(Set(andrews.team.map(\.petID)) == [SampleData.felix])
        #expect(andrews.tasks.allSatisfy { $0.petID == SampleData.felix })
        #expect(andrews.updates.count == 3)

        let brians = try await repo.snapshot(for: SampleData.brian, at: now,
                                             occurrencesFrom: .distantPast, to: .distantFuture)
        #expect(brians.pets.count == 2)
        #expect(brians.tasks.count == 12)
    }

    @Test func postUpdates() async throws {
        let repo = InMemoryRepository()
        let pet = PetID(), member = MemberID()
        try await repo.post(PetUpdate(petID: pet, at: now, by: member, kind: .arrived))
        try await repo.post(PetUpdate(petID: pet, at: now.addingTimeInterval(-60), by: member, text: "Hi"))
        #expect(try await repo.updates(for: pet).map(\.kind) == [.post, .arrived], "Oldest first")
    }
}
