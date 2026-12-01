import Foundation

/// A typed identifier. `ID<PetProfile>` and `ID<CareTask>` are different types, so a pet id
/// can never be passed where a task id is expected. Encodes as a bare UUID string.
public struct ID<Entity>: Hashable, Comparable, Codable, Sendable, CustomStringConvertible {
    public let rawValue: UUID

    public init(_ rawValue: UUID = UUID()) {
        self.rawValue = rawValue
    }

    /// For fixed ids in seed data and tests. Returns nil for a malformed string.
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

public typealias UserID = ID<UserProfile>
public typealias PetID = ID<PetProfile>
public typealias MemberID = ID<CareTeamMember>
public typealias TaskID = ID<CareTask>
public typealias UpdateID = ID<PetUpdate>
public typealias PhotoID = ID<PhotoRef>
public typealias NoteID = ID<InstructionNote>
public typealias ContactID = ID<EmergencyContact>
public typealias ScheduleID = ID<TaskSchedule>
public typealias InvitationID = ID<Invitation>

// Value-like enums identify themselves, so lists of them can be shown directly.
extension Species: Identifiable { public var id: Self { self } }
extension PetSize: Identifiable { public var id: Self { self } }
extension VetPermission: Identifiable { public var id: Self { self } }
extension TaskKind: Identifiable { public var id: Self { self } }
extension Role: Identifiable { public var id: Self { self } }
extension PhotoFrequency: Identifiable { public var id: Self { self } }
extension Mood: Identifiable { public var id: Self { self } }
extension Weekday: Identifiable { public var id: Self { self } }
