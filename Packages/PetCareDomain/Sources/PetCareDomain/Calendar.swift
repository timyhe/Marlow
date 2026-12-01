import Foundation

/// A calendar day with no time and no timezone, such as a sitter's last day.
/// Turn it into instants with `start(in:)` using the pet's timezone.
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

    /// Midnight at the start of this day in `timeZone`. On the rare day that skips midnight
    /// (some zones start daylight saving at 00:00), the first instant of the day.
    public func start(in timeZone: TimeZone) -> Date {
        let calendar = Calendar.gregorian(in: timeZone)
        let noon = calendar.date(from: DateComponents(year: year, month: month, day: day, hour: 12))!
        return calendar.startOfDay(for: noon)
    }

    /// The first instant of the next day in `timeZone`; a day can be 23, 24 or 25 hours long.
    public func end(in timeZone: TimeZone) -> Date {
        adding(days: 1).start(in: timeZone)
    }

    public func adding(days: Int) -> LocalDate {
        let calendar = Calendar.gregorian(in: .gmt)
        let date = calendar.date(byAdding: .day, value: days, to: start(in: .gmt))!
        return LocalDate(date, in: .gmt)
    }

    /// Whole days from `self` to `other`; negative when `other` is earlier.
    public func days(until other: LocalDate) -> Int {
        Calendar.gregorian(in: .gmt).dateComponents([.day], from: start(in: .gmt), to: other.start(in: .gmt)).day!
    }

    public static func < (lhs: LocalDate, rhs: LocalDate) -> Bool {
        (lhs.year, lhs.month, lhs.day) < (rhs.year, rhs.month, rhs.day)
    }

    /// ISO 8601, e.g. "2026-03-08".
    public var description: String {
        String(format: "%04d-%02d-%02d", year, month, day)
    }

    public init(from decoder: Decoder) throws {
        let text = try decoder.singleValueContainer().decode(String.self)
        let parts = text.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else {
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

/// A wall-clock time, such as 08:15, interpreted in the pet's timezone.
public struct TimeOfDay: Hashable, Comparable, Codable, Sendable, CustomStringConvertible {
    public var hour: Int
    public var minute: Int

    public init(hour: Int, minute: Int) {
        precondition((0..<24).contains(hour) && (0..<60).contains(minute), "Invalid time \(hour):\(minute)")
        self.hour = hour
        self.minute = minute
    }

    public var minutesSinceMidnight: Int { hour * 60 + minute }

    public static func < (lhs: TimeOfDay, rhs: TimeOfDay) -> Bool {
        lhs.minutesSinceMidnight < rhs.minutesSinceMidnight
    }

    /// 24-hour "HH:mm".
    public var description: String { String(format: "%02d:%02d", hour, minute) }

    public init(from decoder: Decoder) throws {
        let text = try decoder.singleValueContainer().decode(String.self)
        let parts = text.split(separator: ":").compactMap { Int($0) }
        guard parts.count == 2, (0..<24).contains(parts[0]), (0..<60).contains(parts[1]) else {
            throw DecodingError.dataCorrupted(.init(codingPath: decoder.codingPath,
                                                    debugDescription: "Expected HH:mm, got \(text)"))
        }
        self.init(hour: parts[0], minute: parts[1])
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

/// A month and year, used for a pet's birth month instead of an age that goes stale.
public struct BirthMonth: Hashable, Codable, Sendable {
    public var year: Int
    public var month: Int

    public init(year: Int, month: Int) {
        self.year = year
        self.month = month
    }

    /// The month that was `years` years before `date`'s month in `timeZone`.
    public init(age years: Int, on date: Date, in timeZone: TimeZone) {
        let today = LocalDate(date, in: timeZone)
        self.init(year: today.year - years, month: today.month)
    }

    /// Completed years on `date`: a pet born in March 2018 is 7 until March 2025, then 8.
    public func age(on date: Date, in timeZone: TimeZone) -> Int {
        let today = LocalDate(date, in: timeZone)
        let years = today.year - year - (today.month < month ? 1 : 0)
        return max(years, 0)
    }
}

extension Calendar {
    static func gregorian(in timeZone: TimeZone) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        return calendar
    }
}

/// A day of the week, Monday first (ISO 8601). Encodes as "mon", "tue" and so on.
public enum Weekday: String, CaseIterable, Comparable, Codable, Sendable {
    case monday = "mon", tuesday = "tue", wednesday = "wed", thursday = "thu"
    case friday = "fri", saturday = "sat", sunday = "sun"

    /// The weekday `day` falls on.
    public init(_ day: LocalDate) {
        let weekday = Calendar.gregorian(in: .gmt).component(.weekday, from: day.start(in: .gmt))
        // Foundation counts Sunday as 1.
        self = Weekday.allCases[(weekday + 5) % 7]
    }

    public static func < (lhs: Weekday, rhs: Weekday) -> Bool {
        allCases.firstIndex(of: lhs)! < allCases.firstIndex(of: rhs)!
    }
}

/// Every day of the week.
public extension Set where Element == Weekday {
    static let everyDay = Set(Weekday.allCases)
}
