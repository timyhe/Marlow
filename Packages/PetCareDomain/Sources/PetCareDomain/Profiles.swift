import Foundation

/// A person with an account. One person has one account; what they may do with a pet comes from
/// their `CareTeamMember` row for that pet, never from here. Their name and avatar live only here,
/// so a rename shows up on every team they're on.
public struct UserProfile: Identifiable, Hashable, Codable, Sendable, Revisioned {
    public var id: UserID
    public var displayName: String
    public var phone: String
    public var avatar: PhotoRef?
    public var avatarColor: AvatarColor
    public var revision: Int
    public var updatedAt: Date?

    public init(id: UserID = UserID(), displayName: String, phone: String = "",
                avatar: PhotoRef? = nil, avatarColor: AvatarColor = .init(rawValue: "orange"),
                revision: Int = 0, updatedAt: Date? = nil) {
        self.id = id
        self.displayName = displayName
        self.phone = phone
        self.avatar = avatar
        self.avatarColor = avatarColor
        self.revision = revision
        self.updatedAt = updatedAt
    }
}

/// A photo and where its bytes come from.
public struct PhotoRef: Identifiable, Hashable, Codable, Sendable {
    public enum Source: Hashable, Codable, Sendable {
        /// Uploaded to storage at this path.
        case stored(path: String)
        /// An image that ships with the app, by asset name.
        case bundled(name: String)
        /// A drawn placeholder used by sample data, by index.
        case sample(Int)
    }

    public var id: PhotoID
    public var source: Source

    public init(id: PhotoID = PhotoID(), source: Source) {
        self.id = id
        self.source = source
    }

    public static func stored(_ path: String) -> PhotoRef { PhotoRef(source: .stored(path: path)) }
    public static func bundled(_ name: String) -> PhotoRef { PhotoRef(source: .bundled(name: name)) }
    public static func sample(_ index: Int) -> PhotoRef { PhotoRef(source: .sample(index)) }
}

/// A named avatar color. The app decides what each name looks like, so the domain stays
/// free of UI types and the designer can add colors without a model change.
public struct AvatarColor: RawRepresentable, Hashable, Codable, Sendable {
    public var rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
}

// MARK: - Pet

public enum Species: String, CaseIterable, Codable, Sendable {
    case dog, cat
}

public enum PetSize: String, CaseIterable, Codable, Sendable {
    case small, medium, large, extraLarge
}

public enum VetPermission: String, CaseIterable, Codable, Sendable {
    case anytime, callFirst, emergencyOnly
}

public struct VetInfo: Hashable, Codable, Sendable {
    public var clinic: String
    public var phone: String
    public var address: String
    /// What a caretaker may do without asking when the pet seems unwell.
    public var permission: VetPermission

    public init(clinic: String = "", phone: String = "", address: String = "",
                permission: VetPermission = .callFirst) {
        self.clinic = clinic
        self.phone = phone
        self.address = address
        self.permission = permission
    }
}

/// How to reach and get into the pet's home. Door codes and Wi-Fi passwords are deliberately
/// not stored anywhere in the app.
public struct HomeAccess: Hashable, Codable, Sendable {
    public var address: String
    /// How to get in, e.g. "Key is in the lockbox on the front gate".
    public var entry: String
    public var notes: String

    public init(address: String = "", entry: String = "", notes: String = "") {
        self.address = address
        self.entry = entry
        self.notes = notes
    }

    public var isEmpty: Bool { address.isEmpty && entry.isEmpty && notes.isEmpty }
}

public struct PetProfile: Identifiable, Hashable, Codable, Sendable, Revisioned {
    public var id: PetID
    public var name: String
    public var species: Species
    public var breed: String
    public var birthMonth: BirthMonth
    public var size: PetSize
    /// IANA identifier, e.g. "America/New_York". Schedules and late rules run in this zone.
    public var timeZoneID: String
    public var photo: PhotoRef?
    public var avatarColor: AvatarColor
    public var mustNotEat: [String]
    public var medical: String
    public var vet: VetInfo
    public var home: HomeAccess
    public var revision: Int
    public var updatedAt: Date?

    public init(id: PetID = PetID(), name: String, species: Species, breed: String = "",
                birthMonth: BirthMonth, size: PetSize = .medium, timeZoneID: String,
                photo: PhotoRef? = nil, avatarColor: AvatarColor = .init(rawValue: "orange"),
                mustNotEat: [String] = [], medical: String = "",
                vet: VetInfo = VetInfo(), home: HomeAccess = HomeAccess(),
                revision: Int = 0, updatedAt: Date? = nil) {
        self.id = id
        self.name = name
        self.species = species
        self.breed = breed
        self.birthMonth = birthMonth
        self.size = size
        self.timeZoneID = timeZoneID
        self.photo = photo
        self.avatarColor = avatarColor
        self.mustNotEat = mustNotEat
        self.medical = medical
        self.vet = vet
        self.home = home
        self.revision = revision
        self.updatedAt = updatedAt
    }

    /// The pet's timezone; falls back to GMT for an unknown identifier rather than crashing.
    public var timeZone: TimeZone { TimeZone(identifier: timeZoneID) ?? .gmt }
}

// MARK: - Notes and contacts
// Separate records rather than arrays on the profile, so two people editing different notes
// (or a note and the vet) don't overwrite each other.

/// A short piece of know-how about the pet, such as its personality or bedtime.
public struct InstructionNote: Identifiable, Hashable, Codable, Sendable, Revisioned {
    public enum Topic: String, CaseIterable, Codable, Sendable {
        case general, personality, bedtime, walks, feeding
    }

    public var id: NoteID
    public var petID: PetID
    public var topic: Topic
    public var title: String
    public var body: String
    public var sortOrder: Int
    public var revision: Int
    public var updatedAt: Date?

    public init(id: NoteID = NoteID(), petID: PetID, topic: Topic = .general, title: String, body: String,
                sortOrder: Int = 0, revision: Int = 0, updatedAt: Date? = nil) {
        self.id = id
        self.petID = petID
        self.topic = topic
        self.title = title
        self.body = body
        self.sortOrder = sortOrder
        self.revision = revision
        self.updatedAt = updatedAt
    }
}

public struct EmergencyContact: Identifiable, Hashable, Codable, Sendable, Revisioned {
    public var id: ContactID
    public var petID: PetID
    public var name: String
    public var relation: String
    public var phone: String
    public var sortOrder: Int
    public var revision: Int
    public var updatedAt: Date?

    public init(id: ContactID = ContactID(), petID: PetID, name: String, relation: String, phone: String,
                sortOrder: Int = 0, revision: Int = 0, updatedAt: Date? = nil) {
        self.id = id
        self.petID = petID
        self.name = name
        self.relation = relation
        self.phone = phone
        self.sortOrder = sortOrder
        self.revision = revision
        self.updatedAt = updatedAt
    }
}
