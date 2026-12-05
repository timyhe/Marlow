import Foundation

/// A calendar day with no time and no time zone. Encodes as "2026-11-30", like a Postgres `date`.
public struct LocalDate: Hashable, Comparable, Codable, Sendable, CustomStringConvertible {
    public var year: Int
    public var month: Int
    public var day: Int

    public init(year: Int, month: Int, day: Int) {
        self.year = year
        self.month = month
        self.day = day
    }

    /// The day `date` falls on in `timeZone`.
    public init(_ date: Date, in timeZone: TimeZone) {
        let parts = Calendar.gregorian(in: timeZone).dateComponents([.year, .month, .day], from: date)
        self.init(year: parts.year!, month: parts.month!, day: parts.day!)
    }

    /// The first instant of this day in `timeZone`. On a day that skips midnight (some zones
    /// start daylight saving at 00:00) that is not 00:00.
    public func start(in timeZone: TimeZone) -> Date {
        let calendar = Calendar.gregorian(in: timeZone)
        let noon = calendar.date(from: DateComponents(year: year, month: month, day: day, hour: 12))!
        return calendar.startOfDay(for: noon)
    }

    /// The day of the week, ISO style like Postgres's `isodow`: 1 is Monday, 7 is Sunday.
    public var isoWeekday: Int {
        let calendar = Calendar.gregorian(in: .gmt)
        let weekday = calendar.component(.weekday, from: start(in: .gmt))   // 1 is Sunday
        return (weekday + 5) % 7 + 1
    }

    public static func < (lhs: LocalDate, rhs: LocalDate) -> Bool {
        (lhs.year, lhs.month, lhs.day) < (rhs.year, rhs.month, rhs.day)
    }

    public var description: String {
        String(format: "%04d-%02d-%02d", year, month, day)
    }

    public init(from decoder: Decoder) throws {
        let text = try decoder.singleValueContainer().decode(String.self)
        let parts = text.split(separator: "-", omittingEmptySubsequences: false).compactMap { Int($0) }
        guard parts.count == 3, (1...12).contains(parts[1]), (1...31).contains(parts[2]) else {
            throw DecodingError.dataCorrupted(.init(codingPath: decoder.codingPath,
                                                    debugDescription: "Expected yyyy-MM-dd, got \(text)"))
        }
        self.init(year: parts[0], month: parts[1], day: parts[2])
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(description)
    }
}

/// A wall-clock time to the minute, read in the pet's time zone. Encodes as "08:15:00", like a
/// Postgres `time`.
public struct TimeOfDay: Hashable, Comparable, Codable, Sendable, CustomStringConvertible {
    public var hour: Int
    public var minute: Int

    public init(hour: Int, minute: Int) {
        precondition((0..<24).contains(hour) && (0..<60).contains(minute), "Invalid time \(hour):\(minute)")
        self.hour = hour
        self.minute = minute
    }

    public static func < (lhs: TimeOfDay, rhs: TimeOfDay) -> Bool {
        (lhs.hour, lhs.minute) < (rhs.hour, rhs.minute)
    }

    public var description: String { String(format: "%02d:%02d:00", hour, minute) }

    public init(from decoder: Decoder) throws {
        let text = try decoder.singleValueContainer().decode(String.self)
        let parts = text.split(separator: ":", omittingEmptySubsequences: false).map { Int($0) }
        guard parts.count == 3, let hour = parts[0], let minute = parts[1], parts[2] == 0,
              (0..<24).contains(hour), (0..<60).contains(minute) else {
            throw DecodingError.dataCorrupted(.init(codingPath: decoder.codingPath,
                                                    debugDescription: "Expected HH:mm:00, got \(text)"))
        }
        self.init(hour: hour, minute: minute)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(description)
    }

    /// The instant this time falls on `day` in `timeZone`.
    /// A time skipped by a daylight-saving jump (02:30 on a spring-forward night) moves
    /// forward by the size of the jump, to 03:30. A time that happens twice (01:30 on a
    /// fall-back night) is the first of the two.
    public func on(_ day: LocalDate, in timeZone: TimeZone) -> Date {
        let calendar = Calendar.gregorian(in: timeZone)
        let components = DateComponents(year: day.year, month: day.month, day: day.day,
                                        hour: hour, minute: minute)
        let midnight = day.start(in: timeZone)
        return calendar.nextDate(after: midnight.addingTimeInterval(-1),
                                 matching: DateComponents(hour: hour, minute: minute),
                                 matchingPolicy: .nextTimePreservingSmallerComponents,
                                 repeatedTimePolicy: .first,
                                 direction: .forward)
            .flatMap { LocalDate($0, in: timeZone) == day ? $0 : nil }
            ?? calendar.date(from: components)!
    }
}

extension Calendar {
    static func gregorian(in timeZone: TimeZone) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        return calendar
    }
}
