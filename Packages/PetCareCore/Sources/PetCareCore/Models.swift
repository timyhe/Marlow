import Foundation

// Each struct mirrors one table in supabase/migrations: one property per
// column, named in camelCase. Read and write them with `JSONDecoder.database` and
// `JSONEncoder.database`.

public struct Person: Codable, Hashable, Sendable, Identifiable {
    public var id: PersonID
    public var phone: PhoneNumber?   // nil only when deleted
    public var name: String
    public var photoPath: String?
    public var createdAt: Date
    public var deletedAt: Date?

    public init(id: PersonID, phone: PhoneNumber?, name: String, photoPath: String?,
                createdAt: Date, deletedAt: Date?) {
        self.id = id
        self.phone = phone
        self.name = name
        self.photoPath = photoPath
        self.createdAt = createdAt
        self.deletedAt = deletedAt
    }
}

public struct Pet: Codable, Hashable, Sendable, Identifiable {
    public var id: PetID
    public var name: String
    public var species: Species
    public var breed: String
    public var bornOn: LocalDate     // first of the birth month
    public var size: PetSize
    public var timeZone: String      // IANA id
    public var photoPath: String?
    public var mustNotEat: [String]
    public var medical: String
    public var notes: [PetNote]      // in display order
    public var vetClinic: String
    public var vetPhone: String
    public var vetAddress: String
    public var createdAt: Date
    public var color: PetColor?              // nil = picked from the id
    public var vetPermission: VetPermission? // nil = not said
    public var contacts: [PetContact]        // besides the owners, in display order

    public init(id: PetID, name: String, species: Species, breed: String, bornOn: LocalDate,
                size: PetSize, timeZone: String, photoPath: String?, mustNotEat: [String],
                medical: String, notes: [PetNote], vetClinic: String, vetPhone: String,
                vetAddress: String, createdAt: Date,
                color: PetColor? = nil, vetPermission: VetPermission? = nil, contacts: [PetContact] = []) {
        self.id = id
        self.name = name
        self.species = species
        self.breed = breed
        self.bornOn = bornOn
        self.size = size
        self.timeZone = timeZone
        self.photoPath = photoPath
        self.mustNotEat = mustNotEat
        self.medical = medical
        self.notes = notes
        self.vetClinic = vetClinic
        self.vetPhone = vetPhone
        self.vetAddress = vetAddress
        self.createdAt = createdAt
        self.color = color
        self.vetPermission = vetPermission
        self.contacts = contacts
    }
}

public struct PetNote: Codable, Hashable, Sendable {
    public var title: String
    public var body: String

    public init(title: String, body: String) {
        self.title = title
        self.body = body
    }
}

/// Someone to call about a pet if its owners can't be reached.
public struct PetContact: Codable, Hashable, Sendable {
    public var name: String
    public var relation: String
    public var phone: String

    public init(name: String, relation: String, phone: String) {
        self.name = name
        self.relation = relation
        self.phone = phone
    }
}

public struct PetRelation: Codable, Hashable, Sendable {
    public var petID: PetID
    public var personID: PersonID
    public var role: Role
    public var invitedBy: PersonID?  // nil for the person who created the pet
    public var joinedAt: Date?       // nil = invited, not joined yet
    public var createdAt: Date
    public var startsOn: LocalDate?  // a sitter's dates, in the pet's time zone; nil = always
    public var endsOn: LocalDate?
    public var canEditTasks: Bool
    public var seesHome: Bool
    public var notifyOnComplete: Bool
    public var photoFrequency: PhotoFrequency
    public var checkInOut: Bool
    public var notificationsSeenAt: Date

    public init(petID: PetID, personID: PersonID, role: Role, invitedBy: PersonID?,
                joinedAt: Date?, createdAt: Date, startsOn: LocalDate? = nil, endsOn: LocalDate? = nil,
                canEditTasks: Bool = false, seesHome: Bool = true, notifyOnComplete: Bool = true,
                photoFrequency: PhotoFrequency = .none, checkInOut: Bool = false, notificationsSeenAt: Date = Date()) {
        self.petID = petID
        self.personID = personID
        self.role = role
        self.invitedBy = invitedBy
        self.joinedAt = joinedAt
        self.createdAt = createdAt
        self.startsOn = startsOn
        self.endsOn = endsOn
        self.canEditTasks = canEditTasks
        self.seesHome = seesHome
        self.notifyOnComplete = notifyOnComplete
        self.photoFrequency = photoFrequency
        self.checkInOut = checkInOut
        self.notificationsSeenAt = notificationsSeenAt
    }
}

public struct CareTask: Codable, Hashable, Sendable, Identifiable {
    public var id: TaskID
    public var petID: PetID
    public var kind: TaskKind
    public var title: String
    public var instructions: String
    public var dueTime: TimeOfDay    // on each day it happens, in the pet's time zone
    public var createdAt: Date
    public var deletedAt: Date?
    public var amount: String        // such as "1 cup"
    public var timeSensitive: Bool   // has to happen at its due time
    public var photoPaths: [String]
    public var repeats: Repeats
    public var weekday: Int?         // weekly: ISO day, 1 = Monday
    public var onceOn: LocalDate?    // once: the day, in the pet's time zone

    public init(id: TaskID, petID: PetID, kind: TaskKind, title: String, instructions: String,
                dueTime: TimeOfDay, createdAt: Date, deletedAt: Date?,
                amount: String = "", timeSensitive: Bool = false, photoPaths: [String] = [],
                repeats: Repeats = .daily, weekday: Int? = nil, onceOn: LocalDate? = nil) {
        self.id = id
        self.petID = petID
        self.kind = kind
        self.title = title
        self.instructions = instructions
        self.dueTime = dueTime
        self.createdAt = createdAt
        self.deletedAt = deletedAt
        self.amount = amount
        self.timeSensitive = timeSensitive
        self.photoPaths = photoPaths
        self.repeats = repeats
        self.weekday = weekday
        self.onceOn = onceOn
    }
}

public struct TaskOccurrence: Codable, Hashable, Sendable, Identifiable {
    public var taskID: TaskID
    public var day: LocalDate        // a day in the pet's time zone
    public var claimedBy: PersonID?
    public var claimedAt: Date?
    public var completedBy: PersonID?
    public var completedAt: Date?
    public var note: String
    public var answer: String        // a one-tap answer, such as "Ate it all"
    public var photoPaths: [String]  // up to three
    /// When the done-at time was last changed by hand, if it was.
    public var completedTimeEditedAt: Date?
    /// The timestamp when the task was first marked complete, before a manual time correction.
    public var actualCompletedAt: Date?

    /// The done-at time was changed by hand after completing. An edit from before an undo and a new
    /// completion doesn't count: completing sets `completedAt` to a later time than that edit.
    public var isTimeEdited: Bool {
        guard let edited = completedTimeEditedAt, let done = completedAt else { return false }
        return edited >= done
    }

    public init(taskID: TaskID, day: LocalDate, claimedBy: PersonID?, claimedAt: Date?,
                completedBy: PersonID?, completedAt: Date?, note: String,
                answer: String = "", photoPaths: [String] = [], completedTimeEditedAt: Date? = nil,
                actualCompletedAt: Date? = nil) {
        self.taskID = taskID
        self.day = day
        self.claimedBy = claimedBy
        self.claimedAt = claimedAt
        self.completedBy = completedBy
        self.completedAt = completedAt
        self.note = note
        self.answer = answer
        self.photoPaths = photoPaths
        self.completedTimeEditedAt = completedTimeEditedAt
        self.actualCompletedAt = actualCompletedAt
    }
}

/// How a caretaker gets in. Fewer people can read it than the pet itself.
public struct HomeAccess: Codable, Hashable, Sendable {
    public var petID: PetID
    public var address: String
    public var entry: String
    public var code: String
    public var wifiName: String
    public var wifiPassword: String
    public var notes: String

    public init(petID: PetID, address: String = "", entry: String = "", code: String = "",
                wifiName: String = "", wifiPassword: String = "", notes: String = "") {
        self.petID = petID
        self.address = address
        self.entry = entry
        self.code = code
        self.wifiName = wifiName
        self.wifiPassword = wifiPassword
        self.notes = notes
    }
}

/// What a caretaker shared about a pet, or that they arrived or left.
public struct PetUpdate: Codable, Hashable, Sendable, Identifiable {
    public var id: UpdateID
    public var petID: PetID
    public var postedBy: PersonID
    public var kind: UpdateKind
    public var text: String
    public var mood: String
    public var photoPaths: [String]
    public var createdAt: Date

    public init(id: UpdateID, petID: PetID, postedBy: PersonID, kind: UpdateKind, text: String,
                mood: String, photoPaths: [String], createdAt: Date) {
        self.id = id
        self.petID = petID
        self.postedBy = postedBy
        self.kind = kind
        self.text = text
        self.mood = mood
        self.photoPaths = photoPaths
        self.createdAt = createdAt
    }
}

// MARK: - Enums

/// An enum stored as text. Raw values are the database strings. A string this build does not
/// recognize decodes as `.unknown`, so a row written by a newer build still loads. `.unknown`
/// is never in the database and encoding it throws, so it can never overwrite a newer value.
public protocol DatabaseEnum: RawRepresentable<String>, Codable, Hashable, Sendable {
    static var unknown: Self { get }
}

extension DatabaseEnum {
    public init(from decoder: Decoder) throws {
        let text = try decoder.singleValueContainer().decode(String.self)
        self = Self(rawValue: text) ?? .unknown
    }

    public func encode(to encoder: Encoder) throws {
        guard self != .unknown else {
            throw EncodingError.invalidValue(self, .init(codingPath: encoder.codingPath,
                                                         debugDescription: "\(Self.self).unknown cannot be stored"))
        }
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}

public enum Species: String, DatabaseEnum, CaseIterable {
    case unknown, dog, cat, other
}

public enum PetSize: String, DatabaseEnum, CaseIterable {
    case unknown, small, medium, large
    case extraLarge = "extra_large"
}

public enum Role: String, DatabaseEnum, CaseIterable {
    case unknown, owner, sitter
}

public enum TaskKind: String, DatabaseEnum, CaseIterable {
    case unknown, food, water, medication, bathroom, walk, play, litter, treat, grooming, custom
}

/// How often a task happens: every day, one day a week (`weekday`), or once (`onceOn`).
public enum Repeats: String, DatabaseEnum, CaseIterable {
    case unknown, daily, weekly, once
}

public enum PetColor: String, DatabaseEnum, CaseIterable {
    case unknown, orange, pink, purple, blue, teal, green, red, yellow, indigo, brown
}

/// What a caretaker may do if the pet seems unwell.
public enum VetPermission: String, DatabaseEnum, CaseIterable {
    case unknown, anytime
    case callFirst = "call_first"
    case emergencyOnly = "emergency_only"
}

/// How often an owner would like photos from a sitter.
public enum PhotoFrequency: String, DatabaseEnum, CaseIterable {
    case unknown, none, daily
    case everyVisit = "every_visit"
    case lots
}

public enum UpdateKind: String, DatabaseEnum, CaseIterable {
    case unknown, post, arrived, left
}

// MARK: - JSON

extension JSONDecoder {
    /// Decodes rows as Postgres and PostgREST send them: snake_case keys, `timestamptz` with
    /// fractional seconds and a UTC offset.
    public static let database: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .custom { path in DatabaseKey(column: path.last!.stringValue) }
        decoder.dateDecodingStrategy = .custom { decoder in
            let container = try decoder.singleValueContainer()
            let text = try container.decode(String.self)
            guard let date = Timestamp.date(from: text) else {
                throw DecodingError.dataCorruptedError(in: container,
                                                       debugDescription: "Expected a timestamptz, got \(text)")
            }
            return date
        }
        return decoder
    }()
}

extension JSONEncoder {
    /// Encodes rows for Postgres: snake_case keys and `timestamptz` to the microsecond.
    public static let database: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase
        encoder.dateEncodingStrategy = .custom { date, encoder in
            var container = encoder.singleValueContainer()
            try container.encode(Timestamp.string(from: date))
        }
        return encoder
    }()
}

/// Maps a column name to its property name. Foundation's `.convertFromSnakeCase` turns `pet_id`
/// into `petId`; Swift style is `petID`, so an `id` word is uppercased.
private struct DatabaseKey: CodingKey {
    let stringValue: String
    var intValue: Int? { nil }

    init(column: String) {
        let words = column.split(separator: "_")
        stringValue = words.enumerated().map { index, word in
            if index == 0 { return String(word) }
            return word == "id" ? "ID" : word.prefix(1).uppercased() + word.dropFirst()
        }.joined()
    }

    init?(stringValue: String) { self.init(column: stringValue) }
    init?(intValue: Int) { nil }
}

/// `timestamptz` text such as "2026-11-30T17:03:12.345678+00:00". Foundation's `.iso8601`
/// strategy rejects fractional seconds, and its fractional format style keeps only milliseconds.
private enum Timestamp {
    static func date(from text: String) -> Date? {
        var whole = text
        var fraction = 0.0
        if let dot = text.firstIndex(of: "."), let timeStart = text.firstIndex(of: "T"), dot > timeStart {
            let digits = text[text.index(after: dot)...].prefix(while: \.isNumber)
            guard !digits.isEmpty, let value = Double("0." + digits) else { return nil }
            fraction = value
            whole.removeSubrange(dot..<digits.endIndex)
        }
        guard let date = try? Date(whole, strategy: .iso8601) else { return nil }
        return date.addingTimeInterval(fraction)
    }

    static func string(from date: Date) -> String {
        var seconds = date.timeIntervalSince1970.rounded(.down)
        var micros = Int(((date.timeIntervalSince1970 - seconds) * 1_000_000).rounded())
        if micros == 1_000_000 {
            seconds += 1
            micros = 0
        }
        let whole = Date(timeIntervalSince1970: seconds).formatted(.iso8601)   // "2026-11-30T17:03:12Z"
        return whole.dropLast() + String(format: ".%06d", micros) + "+00:00"
    }
}
