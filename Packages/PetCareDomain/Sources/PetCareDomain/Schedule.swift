import Foundation

/// One recurring time slot of a task: a pattern saying which days and when, plus the window
/// that still counts as on time. A task has one or more of these.
///
/// Stored as versioned JSON, for example
/// `{"version":1,"kind":"weekly","time":"08:00","days":["mon","wed","fri"],"window":{"minutes":30}}`.
/// The one kind today is `weekly`: a time of day on chosen days of the week. New kinds (every N
/// hours, N times a week, once, as needed) become new `Pattern` cases. A kind or version this
/// build doesn't know decodes to `.unsupported`, keeping its JSON so it round-trips untouched,
/// instead of failing the whole task.
public struct TaskSchedule: Identifiable, Hashable, Sendable {
    public enum Pattern: Hashable, Sendable {
        /// At `time` on each of `days`.
        case weekly(time: TimeOfDay, days: Set<Weekday>)
        /// A kind or version from a newer build: the whole stored JSON object.
        case unsupported(kind: String, json: Data)
    }

    /// How long after the due time the task still counts as on time.
    public enum Window: Hashable, Sendable {
        case minutes(Int)
        /// Fine any time that day; late only once the day is over.
        case anyTimeThatDay
    }

    /// Identifies the slot across edits: moving breakfast from 8:00 to 7:30 keeps the same
    /// schedule, so today's slot (and anything recorded on it) stays the same slot.
    public var id: ScheduleID
    public var pattern: Pattern
    public var window: Window

    public init(id: ScheduleID = ScheduleID(), pattern: Pattern, window: Window = .minutes(30)) {
        self.id = id
        self.pattern = pattern
        self.window = window
    }

    /// At `time` on `days` (every day by default).
    public static func weekly(at time: TimeOfDay, on days: Set<Weekday> = .everyDay,
                              window: Window = .minutes(30)) -> TaskSchedule {
        TaskSchedule(pattern: .weekly(time: time, days: days), window: window)
    }

    /// The storage version this build writes and fully understands.
    public static let currentVersion = 1

    /// The time of day, for patterns that have one.
    public var time: TimeOfDay? {
        get {
            if case .weekly(let time, _) = pattern { return time }
            return nil
        }
        set {
            guard let newValue, case .weekly(_, let days) = pattern else { return }
            pattern = .weekly(time: newValue, days: days)
        }
    }

    /// The days of the week, for patterns that have them.
    public var days: Set<Weekday>? {
        if case .weekly(_, let days) = pattern { return days }
        return nil
    }

    /// When this slot is due on `day`, a calendar day in the pet's timezone, or nil if it isn't
    /// due that day. Times keep their wall-clock meaning across daylight saving: 8:00 stays 8:00.
    public func due(on day: LocalDate, in timeZone: TimeZone) -> Date? {
        switch pattern {
        case .weekly(let time, let days):
            return days.contains(Weekday(day)) ? time.on(day, in: timeZone) : nil
        case .unsupported:
            return nil
        }
    }
}

// MARK: - Coding

extension TaskSchedule.Window: Codable {
    private enum CodingKeys: String, CodingKey { case minutes, anyTime = "any_time" }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        if try container.decodeIfPresent(Bool.self, forKey: .anyTime) == true {
            self = .anyTimeThatDay
        } else {
            self = .minutes(try container.decode(Int.self, forKey: .minutes))
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .minutes(let m): try container.encode(m, forKey: .minutes)
        case .anyTimeThatDay: try container.encode(true, forKey: .anyTime)
        }
    }
}

extension TaskSchedule: Codable {
    private enum CodingKeys: String, CodingKey { case id, version, kind, time, days, window }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(ScheduleID.self, forKey: .id)
        let version = try container.decode(Int.self, forKey: .version)
        let kind = try container.decode(String.self, forKey: .kind)
        // Newer versions and unknown kinds are kept as-is rather than half-understood.
        guard version <= Self.currentVersion, kind == "weekly" else {
            window = (try? container.decode(Window.self, forKey: .window)) ?? .anyTimeThatDay
            pattern = .unsupported(kind: kind, json: try JSONEncoder().encode(AnyJSON(from: decoder)))
            return
        }
        let days = try container.decode([Weekday].self, forKey: .days)
        pattern = .weekly(time: try container.decode(TimeOfDay.self, forKey: .time), days: Set(days))
        window = try container.decode(Window.self, forKey: .window)
    }

    public func encode(to encoder: Encoder) throws {
        switch pattern {
        case .weekly(let time, let days):
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(id, forKey: .id)
            try container.encode(Self.currentVersion, forKey: .version)
            try container.encode("weekly", forKey: .kind)
            try container.encode(time, forKey: .time)
            try container.encode(days.sorted(), forKey: .days)
            try container.encode(window, forKey: .window)
        case .unsupported(_, let json):
            try JSONDecoder().decode(AnyJSON.self, from: json).encode(to: encoder)
        }
    }
}

/// Any JSON value, so a schedule this build doesn't understand survives a round trip.
private enum AnyJSON: Codable, Hashable {
    case null, bool(Bool), number(Double), string(String), array([AnyJSON]), object([String: AnyJSON])

    init(from decoder: Decoder) throws {
        if let container = try? decoder.container(keyedBy: AnyKey.self) {
            var object: [String: AnyJSON] = [:]
            for key in container.allKeys { object[key.stringValue] = try container.decode(AnyJSON.self, forKey: key) }
            self = .object(object)
        } else if var container = try? decoder.unkeyedContainer() {
            var array: [AnyJSON] = []
            while !container.isAtEnd { array.append(try container.decode(AnyJSON.self)) }
            self = .array(array)
        } else {
            let container = try decoder.singleValueContainer()
            if container.decodeNil() { self = .null }
            else if let b = try? container.decode(Bool.self) { self = .bool(b) }
            else if let n = try? container.decode(Double.self) { self = .number(n) }
            else { self = .string(try container.decode(String.self)) }
        }
    }

    func encode(to encoder: Encoder) throws {
        switch self {
        case .object(let object):
            var container = encoder.container(keyedBy: AnyKey.self)
            for (key, value) in object { try container.encode(value, forKey: AnyKey(stringValue: key)) }
        case .array(let array):
            var container = encoder.unkeyedContainer()
            for value in array { try container.encode(value) }
        case .null:
            var container = encoder.singleValueContainer(); try container.encodeNil()
        case .bool(let b):
            var container = encoder.singleValueContainer(); try container.encode(b)
        case .number(let n):
            var container = encoder.singleValueContainer()
            if n.rounded() == n, abs(n) < 1e15 { try container.encode(Int(n)) } else { try container.encode(n) }
        case .string(let s):
            var container = encoder.singleValueContainer(); try container.encode(s)
        }
    }

    private struct AnyKey: CodingKey {
        var stringValue: String
        var intValue: Int? { nil }
        init(stringValue: String) { self.stringValue = stringValue }
        init?(intValue: Int) { nil }
    }
}
