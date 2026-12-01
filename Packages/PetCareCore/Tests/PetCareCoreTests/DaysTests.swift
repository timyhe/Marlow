import Foundation
import Testing
@testable import PetCareCore

@Suite("Days and times")
struct DaysTests {
    @Test func localDateFromInstantUsesTheGivenZone() {
        // 03:00 UTC on Nov 30 is still Nov 29 in New York and already midday Nov 30 in Tokyo.
        let moment = instant("2026-11-30T03:00:00Z")
        #expect(LocalDate(moment, in: newYork) == date(2026, 11, 29))
        #expect(LocalDate(moment, in: tokyo) == date(2026, 11, 30))
    }

    @Test func dueTimesAreInThePetsZone() {
        let day = date(2026, 11, 30)
        #expect(t(8).on(day, in: tokyo) == instant("2026-11-30T08:00:00+09:00"))
        #expect(t(8).on(day, in: newYork) == instant("2026-11-30T08:00:00-05:00"))
        #expect(t(0).on(day, in: newYork) == instant("2026-11-30T00:00:00-05:00"))
        #expect(t(23, 59).on(day, in: newYork) == instant("2026-11-30T23:59:00-05:00"))
    }

    @Test func wallClockTimesHoldAcrossSpringForward() {
        // 2026-03-08 in New York: clocks jump from 02:00 EST to 03:00 EDT.
        let day = date(2026, 3, 8)
        #expect(t(1, 30).on(day, in: newYork) == instant("2026-03-08T01:30:00-05:00"))
        #expect(t(8).on(day, in: newYork) == instant("2026-03-08T08:00:00-04:00"))
        #expect(t(20).on(day, in: newYork) == instant("2026-03-08T20:00:00-04:00"))
        // 8:00 is 8:00 local on both sides of the change, 23 hours apart rather than 24.
        let before = t(8).on(date(2026, 3, 7), in: newYork)
        #expect(t(8).on(day, in: newYork).timeIntervalSince(before) == 23 * 3600)
    }

    @Test func skippedTimeMovesForwardOnSpringForward() {
        // 02:30 does not exist that night; it becomes 03:30 EDT.
        #expect(t(2, 30).on(date(2026, 3, 8), in: newYork) == instant("2026-03-08T03:30:00-04:00"))
    }

    @Test func repeatedTimeIsTheFirstOnFallBack() {
        // 2026-11-01 in New York: 01:00 to 02:00 happens twice; 01:30 means the first (EDT) one.
        let day = date(2026, 11, 1)
        #expect(t(1, 30).on(day, in: newYork) == instant("2026-11-01T01:30:00-04:00"))
        #expect(t(8).on(day, in: newYork) == instant("2026-11-01T08:00:00-05:00"))
        let before = t(8).on(date(2026, 10, 31), in: newYork)
        #expect(t(8).on(day, in: newYork).timeIntervalSince(before) == 25 * 3600)
    }

    @Test func zonesWithoutDaylightSavingAreUnaffected() {
        #expect(t(2, 30).on(date(2026, 3, 8), in: tokyo) == instant("2026-03-08T02:30:00+09:00"))
    }

    @Test func dateAndTimeUsePostgresText() throws {
        #expect(try encode([date(2026, 3, 8)]) == #"["2026-03-08"]"#)
        #expect(try encode([t(8, 15)]) == #"["08:15:00"]"#)
        #expect(try decode([TimeOfDay].self, #"["08:15:00","19:45:00"]"#) == [t(8, 15), t(19, 45)])
        for bad in [#"["25:00:00"]"#, #"["08:15"]"#, #"["08:15:30"]"#] {
            #expect(throws: DecodingError.self) { try decode([TimeOfDay].self, bad) }
        }
        #expect(throws: DecodingError.self) { try decode([LocalDate].self, #"["March 8"]"#) }
    }
}
