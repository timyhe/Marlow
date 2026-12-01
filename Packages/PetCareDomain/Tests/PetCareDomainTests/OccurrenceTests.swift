import Foundation
import Testing
@testable import PetCareDomain

@Suite("Late rules")
struct LateRuleTests {
    let brian = MemberID()
    let due = instant("2026-11-30T08:00:00-05:00")

    func occurrence(claimed: Bool = false, done: Bool = false) -> TaskOccurrence {
        TaskOccurrence(taskID: TaskID(), due: due,
                       claim: claimed ? .init(by: brian, at: due) : nil,
                       completion: done ? .init(by: brian, at: due) : nil)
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
        let o = TaskOccurrence(taskID: TaskID(), due: instant("2026-03-08T09:00:00-04:00"))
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
        let o = TaskOccurrence(taskID: TaskID(), due: instant("2026-03-08T01:30:00-05:00"))
        #expect(o.deadline(window: .minutes(60), in: newYork) == instant("2026-03-08T03:30:00-04:00"))
    }
}

@Suite("Occurrence actions")
struct OccurrenceActionTests {
    let brian = MemberID()
    let kayla = MemberID()
    let due = instant("2026-11-30T08:00:00-05:00")

    @Test func claimOnlyWhenNobodyElseHoldsIt() throws {
        var o = TaskOccurrence(taskID: TaskID(), due: due)
        try o.claim(by: brian, at: due)
        #expect(o.claim?.by == brian)
        // Claiming again yourself is harmless.
        try o.claim(by: brian, at: due.addingTimeInterval(60))
        #expect(throws: TaskOccurrence.ActionError.alreadyClaimed(by: brian)) {
            try o.claim(by: kayla, at: due)
        }
    }

    @Test func onlyTheClaimerReleases() throws {
        var o = TaskOccurrence(taskID: TaskID(), due: due)
        try o.claim(by: brian, at: due)
        #expect(throws: TaskOccurrence.ActionError.notClaimedBy(kayla)) { try o.release(by: kayla) }
        try o.release(by: brian)
        #expect(o.claim == nil)
        #expect(o.isEmpty)
    }

    @Test func anyoneCompletesAndIsCredited() throws {
        var o = TaskOccurrence(taskID: TaskID(), due: due)
        try o.claim(by: brian, at: due)
        try o.complete(.init(by: kayla, at: due.addingTimeInterval(-600), quickAnswer: "Ate it all"))
        #expect(o.completion?.by == kayla)
        #expect(o.isDone)
        #expect(throws: TaskOccurrence.ActionError.alreadyCompleted) {
            try o.complete(.init(by: brian, at: due))
        }
        #expect(throws: TaskOccurrence.ActionError.alreadyCompleted) {
            try o.claim(by: brian, at: due)
        }
    }

    @Test func undoKeepsTheClaim() throws {
        var o = TaskOccurrence(taskID: TaskID(), due: due)
        #expect(throws: TaskOccurrence.ActionError.notCompleted) { try o.undo() }
        try o.claim(by: brian, at: due)
        try o.complete(.init(by: brian, at: due))
        try o.undo()
        #expect(o.completion == nil)
        #expect(o.claim?.by == brian)
    }

    @Test func occurrencesAreKeyedByTaskAndDueTime() {
        let task = TaskID()
        let morning = TaskOccurrence(taskID: task, due: due)
        let evening = TaskOccurrence(taskID: task, due: due.addingTimeInterval(10 * 3600))
        #expect(morning.id != evening.id)
        #expect(morning.id == OccurrenceID(taskID: task, due: due))
    }

    @Test func dayViewMergesRecordedSlotsIntoTheSchedule() {
        let pet = PetID()
        let task = CareTask(petID: pet, kind: .food, title: "Meals", schedule: .daily(at: t(8), t(18)))
        let day = LocalDate(year: 2026, month: 11, day: 30)
        let evening = instant("2026-11-30T18:00:00-05:00")
        let recorded = [
            TaskOccurrence(taskID: task.id, due: evening, completion: .init(by: brian, at: evening)),
            // Another task's slot and another day's slot are ignored.
            TaskOccurrence(taskID: TaskID(), due: due, completion: .init(by: brian, at: due)),
            TaskOccurrence(taskID: task.id, due: due.addingTimeInterval(-86_400), completion: .init(by: brian, at: due)),
        ]
        let slots = task.occurrences(on: day, in: newYork, recorded: recorded)
        #expect(slots.map(\.due) == [due, evening])
        #expect(slots[0].isEmpty)
        #expect(slots[1].completion?.by == brian)
    }
}
