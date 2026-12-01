import Foundation
import Testing
@testable import PetCareDomain

let newYork = TimeZone(identifier: "America/New_York")!
let tokyo = TimeZone(identifier: "Asia/Tokyo")!

/// An instant written as wall-clock time plus UTC offset, e.g. "2026-03-08T03:30:00-04:00".
func instant(_ iso: String) -> Date {
    try! Date(iso, strategy: .iso8601)
}

func t(_ hour: Int, _ minute: Int = 0) -> TimeOfDay { TimeOfDay(hour: hour, minute: minute) }

@Suite("Calendar values")
struct CalendarValueTests {
    @Test func localDateFromInstantUsesTheGivenZone() {
        // 03:00 UTC on Nov 30 is still Nov 29 in New York and already midday Nov 30 in Tokyo.
        let date = instant("2026-11-30T03:00:00Z")
        #expect(LocalDate(date, in: newYork) == LocalDate(year: 2026, month: 11, day: 29))
        #expect(LocalDate(date, in: tokyo) == LocalDate(year: 2026, month: 11, day: 30))
    }

    @Test func dayStartAndEndFollowDaylightSaving() {
        let springForward = LocalDate(year: 2026, month: 3, day: 8)
        #expect(springForward.start(in: newYork) == instant("2026-03-08T00:00:00-05:00"))
        #expect(springForward.end(in: newYork) == instant("2026-03-09T00:00:00-04:00"))
        #expect(springForward.end(in: newYork).timeIntervalSince(springForward.start(in: newYork)) == 23 * 3600)

        let fallBack = LocalDate(year: 2026, month: 11, day: 1)
        #expect(fallBack.end(in: newYork).timeIntervalSince(fallBack.start(in: newYork)) == 25 * 3600)
    }

    @Test func localDateArithmetic() {
        let day = LocalDate(year: 2026, month: 2, day: 27)
        #expect(day.adding(days: 2) == LocalDate(year: 2026, month: 3, day: 1))
        #expect(day.adding(days: -27) == LocalDate(year: 2026, month: 1, day: 31))
        #expect(day.days(until: LocalDate(year: 2026, month: 3, day: 3)) == 4)
        #expect(LocalDate(year: 2026, month: 12, day: 31).adding(days: 1) == LocalDate(year: 2027, month: 1, day: 1))
        #expect(LocalDate(year: 2026, month: 1, day: 9) < LocalDate(year: 2026, month: 1, day: 10))
    }

    @Test func localDateAndTimeOfDayEncodeAsText() throws {
        let data = try JSONEncoder().encode([LocalDate(year: 2026, month: 3, day: 8)])
        #expect(String(decoding: data, as: UTF8.self) == #"["2026-03-08"]"#)
        let times = try JSONDecoder().decode([TimeOfDay].self, from: Data(#"["08:15","19:45"]"#.utf8))
        #expect(times == [t(8, 15), t(19, 45)])
        #expect(throws: DecodingError.self) {
            try JSONDecoder().decode([TimeOfDay].self, from: Data(#"["25:00"]"#.utf8))
        }
        #expect(throws: DecodingError.self) {
            try JSONDecoder().decode([LocalDate].self, from: Data(#"["March 8"]"#.utf8))
        }
    }

    @Test func birthMonthAge() {
        let born = BirthMonth(year: 2018, month: 3)
        #expect(born.age(on: instant("2026-02-28T12:00:00-05:00"), in: newYork) == 7)
        #expect(born.age(on: instant("2026-03-01T12:00:00-05:00"), in: newYork) == 8)
        #expect(BirthMonth(year: 2030, month: 1).age(on: instant("2026-03-01T12:00:00Z"), in: .gmt) == 0)

        let now = instant("2026-11-30T12:00:00-05:00")
        let fromAge = BirthMonth(age: 8, on: now, in: newYork)
        #expect(fromAge == BirthMonth(year: 2018, month: 11))
        #expect(fromAge.age(on: now, in: newYork) == 8)
    }

    @Test func typedIDsEncodeAsBareUUIDs() throws {
        let uuid = UUID(uuidString: "6F1D2E1A-7D0B-4D7A-9E4B-0C0D5B1A2F33")!
        let data = try JSONEncoder().encode([PetID(uuid)])
        #expect(String(decoding: data, as: UTF8.self) == #"["6F1D2E1A-7D0B-4D7A-9E4B-0C0D5B1A2F33"]"#)
        #expect(try JSONDecoder().decode([PetID].self, from: data) == [PetID(uuid)])
        #expect(PetID(uuidString: "not a uuid") == nil)
    }
}

@Suite("Schedule expansion")
struct ScheduleExpansionTests {
    let ordinaryDay = LocalDate(year: 2026, month: 11, day: 30)

    @Test func fixedTimesOnAnOrdinaryDay() {
        let schedule = TaskSchedule.daily(at: t(18), t(8))
        #expect(schedule.dueTimes(on: ordinaryDay, in: newYork) == [
            instant("2026-11-30T08:00:00-05:00"),
            instant("2026-11-30T18:00:00-05:00"),
        ])
        #expect(schedule.times == [t(8), t(18)], "Times are kept sorted")
    }

    @Test func dueTimesAreInThePetsTimezone() {
        let schedule = TaskSchedule.daily(at: t(8))
        #expect(schedule.dueTimes(on: ordinaryDay, in: tokyo) == [instant("2026-11-30T08:00:00+09:00")])
        #expect(schedule.dueTimes(on: ordinaryDay, in: newYork) == [instant("2026-11-30T08:00:00-05:00")])
    }

    @Test func midnightAndLastMinute() {
        let schedule = TaskSchedule.daily(at: t(0), t(23, 59))
        #expect(schedule.dueTimes(on: ordinaryDay, in: newYork) == [
            instant("2026-11-30T00:00:00-05:00"),
            instant("2026-11-30T23:59:00-05:00"),
        ])
    }

    @Test func wallClockTimesHoldAcrossSpringForward() {
        // 2026-03-08 in New York: clocks jump from 02:00 EST to 03:00 EDT.
        let day = LocalDate(year: 2026, month: 3, day: 8)
        let schedule = TaskSchedule.daily(at: t(1, 30), t(8), t(20))
        #expect(schedule.dueTimes(on: day, in: newYork) == [
            instant("2026-03-08T01:30:00-05:00"),
            instant("2026-03-08T08:00:00-04:00"),
            instant("2026-03-08T20:00:00-04:00"),
        ])
        // 8:00 is 8:00 local on both sides of the change, 23 hours apart rather than 24.
        let before = TaskSchedule.daily(at: t(8)).dueTimes(on: day.adding(days: -1), in: newYork)[0]
        let after = TaskSchedule.daily(at: t(8)).dueTimes(on: day, in: newYork)[0]
        #expect(after.timeIntervalSince(before) == 23 * 3600)
    }

    @Test func skippedTimeMovesForwardOnSpringForward() {
        // 02:30 doesn't exist that night; it becomes 03:30 EDT.
        let day = LocalDate(year: 2026, month: 3, day: 8)
        #expect(TaskSchedule.daily(at: t(2, 30)).dueTimes(on: day, in: newYork) == [instant("2026-03-08T03:30:00-04:00")])
    }

    @Test func timesThatCollideAfterTheJumpCountOnce() {
        // 02:00 is skipped and lands on 03:00, which is also scheduled.
        let day = LocalDate(year: 2026, month: 3, day: 8)
        let due = TaskSchedule.daily(at: t(2), t(3)).dueTimes(on: day, in: newYork)
        #expect(due == [instant("2026-03-08T03:00:00-04:00")])
    }

    @Test func repeatedTimeIsTheFirstOnFallBack() {
        // 2026-11-01 in New York: 01:00–02:00 happens twice; 01:30 means the first (EDT) one.
        let day = LocalDate(year: 2026, month: 11, day: 1)
        let schedule = TaskSchedule.daily(at: t(1, 30), t(8))
        #expect(schedule.dueTimes(on: day, in: newYork) == [
            instant("2026-11-01T01:30:00-04:00"),
            instant("2026-11-01T08:00:00-05:00"),
        ])
    }

    @Test func zonesWithoutDaylightSavingAreUnaffected() {
        let day = LocalDate(year: 2026, month: 3, day: 8)
        #expect(TaskSchedule.daily(at: t(2, 30)).dueTimes(on: day, in: tokyo) == [instant("2026-03-08T02:30:00+09:00")])
    }

    @Test func unsupportedKindsHaveNoDueTimes() {
        let schedule = TaskSchedule.unsupported(kind: "every", json: Data("{}".utf8))
        #expect(schedule.dueTimes(on: ordinaryDay, in: newYork).isEmpty)
        #expect(schedule.window == nil)
    }
}

@Suite("Schedule storage")
struct ScheduleCodingTests {
    func json(_ schedule: TaskSchedule) throws -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        return String(decoding: try encoder.encode(schedule), as: UTF8.self)
    }

    @Test func atTimesHasAStableVersionedShape() throws {
        let schedule = TaskSchedule.daily(at: t(8), t(18), window: .minutes(45))
        #expect(try json(schedule) == #"{"kind":"at_times","times":["08:00","18:00"],"version":1,"window":{"minutes":45}}"#)
        #expect(try JSONDecoder().decode(TaskSchedule.self, from: Data(json(schedule).utf8)) == schedule)
    }

    @Test func anyTimeWindowRoundTrips() throws {
        let schedule = TaskSchedule.daily(at: t(9), window: .anyTimeThatDay)
        #expect(try json(schedule).contains(#""window":{"any_time":true}"#))
        #expect(try JSONDecoder().decode(TaskSchedule.self, from: Data(json(schedule).utf8)) == schedule)
    }

    @Test func unknownKindIsKeptAndWrittenBackUntouched() throws {
        let stored = #"{"every":{"hours":3},"kind":"every","version":1,"window":{"minutes":30}}"#
        let decoded = try JSONDecoder().decode(TaskSchedule.self, from: Data(stored.utf8))
        guard case .unsupported(let kind, _) = decoded else {
            Issue.record("Expected .unsupported, got \(decoded)")
            return
        }
        #expect(kind == "every")
        #expect(try json(decoded) == stored)
    }

    @Test func newerVersionIsRejected() {
        let stored = #"{"kind":"at_times","times":["08:00"],"version":2,"window":{"minutes":30}}"#
        #expect(throws: TaskSchedule.DecodingFailure.unsupportedVersion(2)) {
            try JSONDecoder().decode(TaskSchedule.self, from: Data(stored.utf8))
        }
    }

    @Test func wholeTaskRoundTrips() throws {
        let task = CareTask(petID: PetID(), kind: .food, title: "Breakfast",
                            amount: TaskAmount(quantity: "1", unit: "cup"),
                            schedule: .daily(at: t(8)), isStrict: true, mustDoRank: 1, routineOrder: 3)
        let data = try JSONEncoder().encode(task)
        #expect(try JSONDecoder().decode(CareTask.self, from: data) == task)
    }
}

@Suite("Task amounts")
struct TaskAmountTests {
    @Test(arguments: [
        ("1 cup kibble", "1", "cup kibble"),
        ("30 min", "30", "min"),
        ("1–2 biscuits", "1–2", "biscuits"),
        ("½ can", "½", "can"),
        ("Fill bowl", "", "Fill bowl"),
        ("Rinse & refill", "", "Rinse & refill"),
        ("  2 scoops ", "2", "scoops"),
        ("", "", ""),
    ])
    func parsesQuantityAndUnit(text: String, quantity: String, unit: String) {
        let amount = TaskAmount(parsing: text)
        #expect(amount.quantity == quantity)
        #expect(amount.unit == unit)
    }

    @Test func describesAsTyped() {
        #expect(TaskAmount(parsing: "1 cup kibble").description == "1 cup kibble")
        #expect(TaskAmount(parsing: "Fill bowl").description == "Fill bowl")
        #expect(TaskAmount().isEmpty)
    }
}
