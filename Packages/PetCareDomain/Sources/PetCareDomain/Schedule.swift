import Foundation

/// When a task is due. A versioned enum: each case is one schedule kind, and new kinds (every
/// N hours, chosen weekdays, N times per period, once, as needed) are added as new cases without
/// changing how existing ones are stored.
///
/// Stored as JSON like `{"version":1,"kind":"at_times","times":["08:00","18:00"],"window":{"minutes":30}}`.
/// A kind this build doesn't know decodes to `.unsupported`, keeping its JSON so it round-trips
/// untouched, instead of failing the whole task.
public enum TaskSchedule: Hashable, Sendable {
    /// Fixed times of day, every day.
    case atTimes(AtTimes)
    /// A kind added by a newer version of the app.
    case unsupported(kind: String, json: Data)

    /// Fixed times of day, every day, each with the same on-time window.
    public struct AtTimes: Hashable, Codable, Sendable {
        public var times: [TimeOfDay]
        public var window: Window

        public init(times: [TimeOfDay], window: Window = .minutes(30)) {
            self.times = times.sorted()
            self.window = window
        }
    }

    /// How long after the due time the task still counts as on time.
    public enum Window: Hashable, Sendable {
        case minutes(Int)
        /// Fine any time that day; late only once the day is over.
        case anyTimeThatDay
    }

    public static func daily(at times: TimeOfDay..., window: Window = .minutes(30)) -> TaskSchedule {
        .atTimes(AtTimes(times: times, window: window))
    }

    /// The current storage version. Bump it when a stored shape changes, and keep decoding older ones.
    public static let currentVersion = 1

    public var window: Window? {
        switch self {
        case .atTimes(let s): s.window
        case .unsupported: nil
        }
    }

    /// The scheduled times of day, earliest first.
    public var times: [TimeOfDay] {
        switch self {
        case .atTimes(let s): s.times
        case .unsupported: []
        }
    }

    /// Every due time on `day`, a calendar day in the pet's timezone, earliest first.
    /// Times keep their wall-clock meaning across daylight saving: 8:00 stays 8:00.
    public func dueTimes(on day: LocalDate, in timeZone: TimeZone) -> [Date] {
        switch self {
        case .atTimes(let s):
            // Two times can land on the same instant when one is skipped by a DST jump.
            var seen = Set<Date>()
            return s.times.map { $0.on(day, in: timeZone) }.filter { seen.insert($0).inserted }.sorted()
        case .unsupported:
            return []
        }
    }
}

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
    private enum CodingKeys: String, CodingKey { case version, kind, times, window }

    public enum DecodingFailure: Error, Equatable {
        case unsupportedVersion(Int)
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let version = try container.decode(Int.self, forKey: .version)
        guard version <= Self.currentVersion else {
            throw DecodingFailure.unsupportedVersion(version)
        }
        let kind = try container.decode(String.self, forKey: .kind)
        switch kind {
        case "at_times":
            self = .atTimes(AtTimes(times: try container.decode([TimeOfDay].self, forKey: .times),
                                    window: try container.decode(Window.self, forKey: .window)))
        default:
            let raw = try AnyJSON(from: decoder)
            self = .unsupported(kind: kind, json: try JSONEncoder().encode(raw))
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .atTimes(let s):
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(Self.currentVersion, forKey: .version)
            try container.encode("at_times", forKey: .kind)
            try container.encode(s.times, forKey: .times)
            try container.encode(s.window, forKey: .window)
        case .unsupported(_, let json):
            try JSONDecoder().decode(AnyJSON.self, from: json).encode(to: encoder)
        }
    }
}

/// Any JSON value, so a schedule kind this build doesn't know survives a round trip.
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
