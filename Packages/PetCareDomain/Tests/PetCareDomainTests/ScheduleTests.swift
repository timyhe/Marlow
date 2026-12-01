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

/// Every due time for `task` on `day`, earliest first.
func dueTimes(_ schedules: [TaskSchedule], on day: LocalDate, in zone: TimeZone) -> [Date] {
    schedules.compactMap { $0.due(on: day, in: zone) }.sorted()
}

@Suite("Schedule expansion")
struct ScheduleExpansionTests {
    /// A Monday.
    let ordinaryDay = LocalDate(year: 2026, month: 11, day: 30)

    @Test func weekdaysFromCalendarDays() {
        #expect(Weekday(ordinaryDay) == .monday)
        #expect(Weekday(ordinaryDay.adding(days: 6)) == .sunday)
        #expect(Weekday(LocalDate(year: 2026, month: 3, day: 8)) == .sunday)
        #expect(Weekday.allCases.sorted().first == .monday)
    }

    @Test func dueAtTheTimeOnChosenDaysOnly() {
        let schedule = TaskSchedule.weekly(at: t(12), on: [.monday, .wednesday, .friday])
        #expect(schedule.due(on: ordinaryDay, in: newYork) == instant("2026-11-30T12:00:00-05:00"))
        #expect(schedule.due(on: ordinaryDay.adding(days: 1), in: newYork) == nil, "Tuesday")
        #expect(schedule.due(on: ordinaryDay.adding(days: 2), in: newYork) == instant("2026-12-02T12:00:00-05:00"))
        #expect(schedule.days == [.monday, .wednesday, .friday])
    }

    @Test func everyDayByDefault() {
        let schedule = TaskSchedule.weekly(at: t(8))
        for offset in 0..<7 {
            #expect(schedule.due(on: ordinaryDay.adding(days: offset), in: newYork) != nil)
        }
    }

    @Test func dueTimesAreInThePetsTimezone() {
        let schedule = TaskSchedule.weekly(at: t(8))
        #expect(schedule.due(on: ordinaryDay, in: tokyo) == instant("2026-11-30T08:00:00+09:00"))
        #expect(schedule.due(on: ordinaryDay, in: newYork) == instant("2026-11-30T08:00:00-05:00"))
    }

    @Test func weekdayIsThePetsCalendarDay() {
        // Monday Nov 30 in Tokyo is still Sunday evening in New York, but a Monday-only task is
        // due on the pet's Monday.
        let schedule = TaskSchedule.weekly(at: t(9), on: [.monday])
        #expect(schedule.due(on: ordinaryDay, in: tokyo) == instant("2026-11-30T09:00:00+09:00"))
        #expect(instant("2026-11-30T09:00:00+09:00") < instant("2026-11-30T00:00:00-05:00"))
    }

    @Test func midnightAndLastMinute() {
        #expect(dueTimes([.weekly(at: t(23, 59)), .weekly(at: t(0))], on: ordinaryDay, in: newYork) == [
            instant("2026-11-30T00:00:00-05:00"),
            instant("2026-11-30T23:59:00-05:00"),
        ])
    }

    @Test func wallClockTimesHoldAcrossSpringForward() {
        // 2026-03-08 in New York: clocks jump from 02:00 EST to 03:00 EDT.
        let day = LocalDate(year: 2026, month: 3, day: 8)
        #expect(dueTimes([.weekly(at: t(1, 30)), .weekly(at: t(8)), .weekly(at: t(20))], on: day, in: newYork) == [
            instant("2026-03-08T01:30:00-05:00"),
            instant("2026-03-08T08:00:00-04:00"),
            instant("2026-03-08T20:00:00-04:00"),
        ])
        // 8:00 is 8:00 local on both sides of the change, 23 hours apart rather than 24.
        let breakfast = TaskSchedule.weekly(at: t(8))
        let before = breakfast.due(on: day.adding(days: -1), in: newYork)!
        let after = breakfast.due(on: day, in: newYork)!
        #expect(after.timeIntervalSince(before) == 23 * 3600)
    }

    @Test func skippedTimeMovesForwardOnSpringForward() {
        // 02:30 doesn't exist that night; it becomes 03:30 EDT.
        let day = LocalDate(year: 2026, month: 3, day: 8)
        #expect(TaskSchedule.weekly(at: t(2, 30)).due(on: day, in: newYork) == instant("2026-03-08T03:30:00-04:00"))
    }

    @Test func repeatedTimeIsTheFirstOnFallBack() {
        // 2026-11-01 in New York: 01:00–02:00 happens twice; 01:30 means the first (EDT) one.
        let day = LocalDate(year: 2026, month: 11, day: 1)
        #expect(TaskSchedule.weekly(at: t(1, 30)).due(on: day, in: newYork) == instant("2026-11-01T01:30:00-04:00"))
        #expect(TaskSchedule.weekly(at: t(8)).due(on: day, in: newYork) == instant("2026-11-01T08:00:00-05:00"))
    }

    @Test func zonesWithoutDaylightSavingAreUnaffected() {
        let day = LocalDate(year: 2026, month: 3, day: 8)
        #expect(TaskSchedule.weekly(at: t(2, 30)).due(on: day, in: tokyo) == instant("2026-03-08T02:30:00+09:00"))
    }

    @Test func movingTheTimeKeepsTheSchedule() {
        var schedule = TaskSchedule.weekly(at: t(8), on: [.monday])
        let id = schedule.id
        schedule.time = t(7, 30)
        #expect(schedule.id == id)
        #expect(schedule.time == t(7, 30))
        #expect(schedule.days == [.monday])
    }

    @Test func unsupportedPatternsHaveNoDueTimes() {
        let schedule = TaskSchedule(pattern: .unsupported(kind: "every", json: Data("{}".utf8)))
        #expect(schedule.due(on: ordinaryDay, in: newYork) == nil)
        #expect(schedule.time == nil)
    }
}

@Suite("Schedule storage")
struct ScheduleCodingTests {
    let id = ScheduleID(uuidString: "6F1D2E1A-7D0B-4D7A-9E4B-0C0D5B1A2F33")!

    func json<T: Encodable>(_ value: T) throws -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        return String(decoding: try encoder.encode(value), as: UTF8.self)
    }

    func decode(_ text: String) throws -> TaskSchedule {
        try JSONDecoder().decode(TaskSchedule.self, from: Data(text.utf8))
    }

    @Test func weeklyHasAStableVersionedShape() throws {
        let schedule = TaskSchedule(id: id, pattern: .weekly(time: t(8), days: [.friday, .monday]), window: .minutes(45))
        #expect(try json(schedule) == #"{"days":["mon","fri"],"id":"6F1D2E1A-7D0B-4D7A-9E4B-0C0D5B1A2F33","kind":"weekly","time":"08:00","version":1,"window":{"minutes":45}}"#)
        #expect(try decode(json(schedule)) == schedule)
    }

    @Test func anyTimeWindowRoundTrips() throws {
        let schedule = TaskSchedule.weekly(at: t(9), window: .anyTimeThatDay)
        #expect(try json(schedule).contains(#""window":{"any_time":true}"#))
        #expect(try decode(json(schedule)) == schedule)
    }

    @Test func unknownKindIsKeptAndWrittenBackUntouched() throws {
        let stored = #"{"every":{"hours":3},"id":"6F1D2E1A-7D0B-4D7A-9E4B-0C0D5B1A2F33","kind":"every","version":1,"window":{"minutes":30}}"#
        let decoded = try decode(stored)
        guard case .unsupported(let kind, _) = decoded.pattern else {
            Issue.record("Expected .unsupported, got \(decoded)")
            return
        }
        #expect(kind == "every")
        #expect(decoded.id == id)
        #expect(try json(decoded) == stored)
    }

    @Test func newerVersionIsKeptRatherThanFailingTheTask() throws {
        let stored = #"{"days":["mon"],"id":"6F1D2E1A-7D0B-4D7A-9E4B-0C0D5B1A2F33","kind":"weekly","skip":["2026-12-25"],"time":"08:00","version":2,"window":{"minutes":30}}"#
        let decoded = try decode(stored)
        guard case .unsupported(let kind, _) = decoded.pattern else {
            Issue.record("Expected .unsupported, got \(decoded)")
            return
        }
        #expect(kind == "weekly")
        #expect(try json(decoded) == stored)
    }

    @Test func taskWithSeveralSchedulesRoundTrips() throws {
        let task = CareTask(petID: PetID(), kind: .food, title: "Meals",
                            amount: TaskAmount(quantity: "1", unit: "cup"),
                            schedules: [.weekly(at: t(8)), .weekly(at: t(18), on: [.saturday, .sunday])],
                            isStrict: true, mustDoRank: 1, routineOrder: 3)
        let data = try JSONEncoder().encode(task)
        #expect(try JSONDecoder().decode(CareTask.self, from: data) == task)
        #expect(task.firstTime == t(8))
    }

    @Test func quickAnswersAreStableKeys() throws {
        #expect(try json([QuickAnswer.ateAll, .minutes30]) == #"["ate_all","min_30"]"#)
        // A key from a newer build survives.
        #expect(try JSONDecoder().decode([QuickAnswer].self, from: Data(#"["licked_bowl"]"#.utf8)) == [QuickAnswer(rawValue: "licked_bowl")])
        #expect(TaskKind.food.quickAnswers.first == .ateAll)
        #expect(TaskKind.custom.quickAnswers.isEmpty)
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
