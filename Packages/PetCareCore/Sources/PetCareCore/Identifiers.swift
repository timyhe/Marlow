import Foundation

/// A typed identifier. `PetID` and `TaskID` are different types, so a pet id can never be
/// passed where a task id is expected. Encodes as a bare UUID string.
public struct ID<Entity>: Hashable, Comparable, Codable, Sendable, CustomStringConvertible {
    public let rawValue: UUID

    public init(_ rawValue: UUID = UUID()) {
        self.rawValue = rawValue
    }

    public init?(uuidString: String) {
        guard let uuid = UUID(uuidString: uuidString) else { return nil }
        self.rawValue = uuid
    }

    public init(from decoder: Decoder) throws {
        rawValue = try decoder.singleValueContainer().decode(UUID.self)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }

    public static func < (lhs: ID, rhs: ID) -> Bool {
        lhs.rawValue.uuidString < rhs.rawValue.uuidString
    }

    public var description: String { rawValue.uuidString }
}

public typealias PersonID = ID<Person>
public typealias PetID = ID<Pet>
public typealias TaskID = ID<CareTask>
public typealias UpdateID = ID<PetUpdate>

/// A task occurrence is keyed by its task and day, matching the table's primary key.
public struct OccurrenceID: Hashable, Sendable {
    public var taskID: TaskID
    public var day: LocalDate

    public init(taskID: TaskID, day: LocalDate) {
        self.taskID = taskID
        self.day = day
    }
}

extension TaskOccurrence {
    public var id: OccurrenceID { OccurrenceID(taskID: taskID, day: day) }
}
