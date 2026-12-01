import Foundation
import Testing
@testable import PetCareDomain

/// Monday Nov 30 2026.
let monday = LocalDate(year: 2026, month: 11, day: 30)

func slot(_ day: LocalDate = monday, due: Date, task: TaskID = TaskID(), schedule: ScheduleID = ScheduleID()) -> TaskOccurrence {
    TaskOccurrence(id: OccurrenceID(taskID: task, scheduleID: schedule, day: day), due: due)
}

@Suite("Late rules")
struct LateRuleTests {
    let brian = MemberID()
    let due = instant("2026-11-30T08:00:00-05:00")

    func occurrence(claimed: Bool = false, done: Bool = false) -> TaskOccurrence {
        var o = slot(due: due)
        if claimed { o.claim = .init(by: brian, at: due) }
        if done { o.completion = .init(by: brian, at: due) }
        return o
    }

    @Test func unclaimedIsLateAtTheEndOfTheWindow() {
        let o = occurrence()
        #expect(o.deadline(window: .minutes(30), in: newYork) == instant("2026-11-30T08:30:00-05:00"))
        #expect(!o.isLate(window: .minutes(30), at: instant("2026-11-30T08:29:59-05:00"), in: newYork))
        #expect(o.isLate(window: .minutes(30), at: instant("2026-11-30T08:30:00-05:00"), in: newYork))
    }

    @Test func claimedGets30MoreMinutes() {
        let o = occurrence(claimed: true)
        #expect(o.deadline(window: .minutes(30), in: newYork) == instant("2026-11-30T09:00:00-05:00"))
        #expect(!o.isLate(window: .minutes(30), at: instant("2026-11-30T08:45:00-05:00"), in: newYork))
        #expect(o.isLate(window: .minutes(30), at: instant("2026-11-30T09:00:00-05:00"), in: newYork))
    }

    @Test func zeroMinuteWindowIsLateRightAway() {
        #expect(occurrence().isLate(window: .minutes(0), at: due, in: newYork))
    }

    @Test func anyTimeIsLateOnlyAfterTheDayEnds() {
        let o = occurrence()
        #expect(o.deadline(window: .anyTimeThatDay, in: newYork) == instant("2026-12-01T00:00:00-05:00"))
        #expect(!o.isLate(window: .anyTimeThatDay, at: instant("2026-11-30T23:59:00-05:00"), in: newYork))
        #expect(o.isLate(window: .anyTimeThatDay, at: instant("2026-12-01T00:00:00-05:00"), in: newYork))
    }

    @Test func anyTimeEndOfDayOnSpringForward() {
        // The day is 23 hours long; it ends at midnight EDT, not 24 hours after midnight EST.
        let o = slot(LocalDate(year: 2026, month: 3, day: 8), due: instant("2026-03-08T09:00:00-04:00"))
        #expect(o.deadline(window: .anyTimeThatDay, in: newYork) == instant("2026-03-09T00:00:00-04:00"))
    }

    @Test func claimDoesNotExtendAnyTime() {
        #expect(occurrence(claimed: true).deadline(window: .anyTimeThatDay, in: newYork)
                == instant("2026-12-01T00:00:00-05:00"))
    }

    @Test func doneIsNeverLate() {
        #expect(!occurrence(done: true).isLate(window: .minutes(30), at: due.addingTimeInterval(86_400), in: newYork))
    }

    @Test func windowSpanningTheDaylightSavingJump() {
        // Due 01:30 EST on spring-forward night with a 60-minute window: the deadline is an hour
        // of real time later, 03:30 EDT on the wall clock.
        let o = slot(LocalDate(year: 2026, month: 3, day: 8), due: instant("2026-03-08T01:30:00-05:00"))
        #expect(o.deadline(window: .minutes(60), in: newYork) == instant("2026-03-08T03:30:00-04:00"))
    }
}

@Suite("Occurrence actions")
struct OccurrenceActionTests {
    let brian = MemberID()
    let kayla = MemberID()
    let due = instant("2026-11-30T08:00:00-05:00")

    @Test func claimOnlyWhenNobodyElseHoldsIt() throws {
        var o = slot(due: due)
        try o.claim(by: brian, at: due)
        #expect(o.claim?.by == brian)
        // Claiming again yourself is harmless.
        try o.claim(by: brian, at: due.addingTimeInterval(60))
        #expect(throws: TaskOccurrence.ActionError.alreadyClaimed(by: brian)) {
            try o.claim(by: kayla, at: due)
        }
    }

    @Test func onlyTheClaimerReleases() throws {
        var o = slot(due: due)
        try o.claim(by: brian, at: due)
        #expect(throws: TaskOccurrence.ActionError.notClaimedBy(kayla)) { try o.release(by: kayla) }
        try o.release(by: brian)
        #expect(o.claim == nil)
        #expect(o.isEmpty)
    }

    @Test func anyoneCompletesAndIsCredited() throws {
        var o = slot(due: due)
        try o.claim(by: brian, at: due)
        try o.complete(.init(by: kayla, at: due.addingTimeInterval(-600), quickAnswer: .ateAll))
        #expect(o.completion?.by == kayla)
        #expect(o.completion?.quickAnswer == .ateAll)
        #expect(o.isDone)
        #expect(throws: TaskOccurrence.ActionError.alreadyCompleted) {
            try o.complete(.init(by: brian, at: due))
        }
        #expect(throws: TaskOccurrence.ActionError.alreadyCompleted) {
            try o.claim(by: brian, at: due)
        }
    }

    @Test func undoKeepsTheClaim() throws {
        var o = slot(due: due)
        #expect(throws: TaskOccurrence.ActionError.notCompleted) { try o.undo() }
        try o.claim(by: brian, at: due)
        try o.complete(.init(by: brian, at: due))
        try o.undo()
        #expect(o.completion == nil)
        #expect(o.claim?.by == brian)
    }

    @Test func slotsAreKeyedByTaskScheduleAndDay() throws {
        let task = TaskID(), morning = ScheduleID(), evening = ScheduleID()
        let a = OccurrenceID(taskID: task, scheduleID: morning, day: monday)
        #expect(a != OccurrenceID(taskID: task, scheduleID: evening, day: monday))
        #expect(a != OccurrenceID(taskID: task, scheduleID: morning, day: monday.adding(days: 1)))
        // The key survives a JSON round trip exactly, unlike a floating-point instant.
        let data = try JSONEncoder().encode(a)
        #expect(try JSONDecoder().decode(OccurrenceID.self, from: data) == a)
    }
}

@Suite("Day view")
struct DayViewTests {
    let brian = MemberID()
    let pet = PetID()

    @Test func oneSlotPerScheduleDueThatDay() {
        let breakfast = TaskSchedule.weekly(at: t(8))
        let weekendDinner = TaskSchedule.weekly(at: t(18), on: [.saturday, .sunday])
        let task = CareTask(petID: pet, kind: .food, title: "Meals", schedules: [weekendDinner, breakfast])
        #expect(task.occurrences(on: monday, in: newYork, recorded: []).map(\.id.scheduleID) == [breakfast.id])
        let sunday = monday.adding(days: 6)
        #expect(task.occurrences(on: sunday, in: newYork, recorded: []).map(\.id.scheduleID) == [breakfast.id, weekendDinner.id])
    }

    @Test func mergesWhatWasRecorded() {
        let morning = TaskSchedule.weekly(at: t(8)), evening = TaskSchedule.weekly(at: t(18))
        let task = CareTask(petID: pet, kind: .food, title: "Meals", schedules: [morning, evening])
        let eveningDue = instant("2026-11-30T18:00:00-05:00")
        let recorded = [
            TaskOccurrence(id: OccurrenceID(taskID: task.id, scheduleID: evening.id, day: monday), due: eveningDue,
                           completion: .init(by: brian, at: eveningDue)),
            // Another task's slot and another day's slot are ignored.
            TaskOccurrence(id: OccurrenceID(taskID: TaskID(), scheduleID: morning.id, day: monday), due: eveningDue,
                           completion: .init(by: brian, at: eveningDue)),
            TaskOccurrence(id: OccurrenceID(taskID: task.id, scheduleID: morning.id, day: monday.adding(days: -1)),
                           due: eveningDue, completion: .init(by: brian, at: eveningDue)),
        ]
        let slots = task.occurrences(on: monday, in: newYork, recorded: recorded)
        #expect(slots.map(\.due) == [instant("2026-11-30T08:00:00-05:00"), eveningDue])
        #expect(slots[0].isEmpty)
        #expect(slots[1].completion?.by == brian)
    }

    @Test func movingTheTimeMovesOpenSlotsButNotDoneOnes() {
        var breakfast = TaskSchedule.weekly(at: t(8))
        var task = CareTask(petID: pet, kind: .food, title: "Breakfast", schedules: [breakfast])
        let oldDue = instant("2026-11-30T08:00:00-05:00")
        let id = OccurrenceID(taskID: task.id, scheduleID: breakfast.id, day: monday)
        let claimed = TaskOccurrence(id: id, due: oldDue, claim: .init(by: brian, at: oldDue))

        breakfast.time = t(7, 30)
        task.schedules = [breakfast]
        let open = task.occurrences(on: monday, in: newYork, recorded: [claimed])[0]
        #expect(open.id == id, "Same slot after the edit")
        #expect(open.claim?.by == brian)
        #expect(open.due == instant("2026-11-30T07:30:00-05:00"))

        var done = claimed
        done.completion = .init(by: brian, at: oldDue)
        #expect(task.occurrences(on: monday, in: newYork, recorded: [done])[0].due == oldDue)
    }

    @Test func windowComesFromTheSlotsSchedule() {
        let strict = TaskSchedule.weekly(at: t(8), window: .minutes(15))
        let relaxed = TaskSchedule.weekly(at: t(20), window: .anyTimeThatDay)
        let task = CareTask(petID: pet, kind: .medication, title: "Meds", schedules: [strict, relaxed])
        let slots = task.occurrences(on: monday, in: newYork, recorded: [])
        #expect(task.window(for: slots[0]) == .minutes(15))
        #expect(task.window(for: slots[1]) == .anyTimeThatDay)
    }
}

@Suite("Revisions")
struct RevisionTests {
    @Test func eachSaveFollowsTheLast() {
        let pet = PetProfile(name: "Felix", species: .dog, birthMonth: BirthMonth(year: 2018, month: 3),
                             timeZoneID: "America/New_York")
        let now = instant("2026-11-30T08:00:00-05:00")
        let first = pet.revised(at: now)
        #expect(first.revision == 1)
        #expect(first.updatedAt == now)
        #expect(first.follows(nil))
        #expect(!pet.follows(nil), "An unsaved record isn't a save")

        let second = first.revised(at: now)
        #expect(second.follows(first))
        // Someone else saved in between: the stale edit doesn't follow.
        let stale = first.revised(at: now)
        #expect(!stale.follows(second))
    }
}
