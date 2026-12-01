import Foundation

/// A person with a Bouba account. One person has one account; what they may do with a pet
/// comes from their `CareTeamMember` row for that pet, never from here.
public struct UserProfile: Identifiable, Hashable, Codable, Sendable {
    public var id: UserID
    public var displayName: String
    public var phone: String
    public var avatar: PhotoRef?
    public var avatarColor: AvatarColor

    public init(id: UserID = UserID(), displayName: String, phone: String = "",
                avatar: PhotoRef? = nil, avatarColor: AvatarColor = .init(rawValue: "orange")) {
        self.id = id
        self.displayName = displayName
        self.phone = phone
        self.avatar = avatar
        self.avatarColor = avatarColor
    }
}

/// A stored photo. `path` is where the bytes live (a storage path once there is a backend).
/// Paths starting with `asset/` name an image bundled with the app; `sample/` paths are
/// placeholder photos used by sample data.
public struct PhotoRef: Identifiable, Hashable, Codable, Sendable {
    public var id: PhotoID
    public var path: String

    public init(id: PhotoID = PhotoID(), path: String) {
        self.id = id
        self.path = path
    }

    public static func asset(_ name: String) -> PhotoRef { PhotoRef(path: "asset/\(name)") }
    public static func sample(_ index: Int) -> PhotoRef { PhotoRef(path: "sample/\(index)") }

    /// The bundled image name for an `asset/` path.
    public var assetName: String? { suffix(after: "asset/") }
    /// The placeholder index for a `sample/` path.
    public var sampleIndex: Int? { suffix(after: "sample/").flatMap(Int.init) }

    private func suffix(after prefix: String) -> String? {
        path.hasPrefix(prefix) ? String(path.dropFirst(prefix.count)) : nil
    }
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
/// not stored anywhere in Bouba.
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

public struct EmergencyContact: Identifiable, Hashable, Codable, Sendable {
    public var id: ContactID
    public var name: String
    public var relation: String
    public var phone: String

    public init(id: ContactID = ContactID(), name: String, relation: String, phone: String) {
        self.id = id
        self.name = name
        self.relation = relation
        self.phone = phone
    }
}

/// A short piece of know-how about the pet, such as its personality or bedtime.
public struct InstructionNote: Identifiable, Hashable, Codable, Sendable {
    public enum Topic: String, CaseIterable, Codable, Sendable {
        case general, personality, bedtime, walks, feeding
    }

    public var id: NoteID
    public var topic: Topic
    public var title: String
    public var body: String

    public init(id: NoteID = NoteID(), topic: Topic = .general, title: String, body: String) {
        self.id = id
        self.topic = topic
        self.title = title
        self.body = body
    }
}

public struct PetProfile: Identifiable, Hashable, Codable, Sendable {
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
    public var notes: [InstructionNote]
    public var contacts: [EmergencyContact]
    public var vet: VetInfo
    public var home: HomeAccess

    public init(id: PetID = PetID(), name: String, species: Species, breed: String = "",
                birthMonth: BirthMonth, size: PetSize = .medium, timeZoneID: String,
                photo: PhotoRef? = nil, avatarColor: AvatarColor = .init(rawValue: "orange"),
                mustNotEat: [String] = [], medical: String = "", notes: [InstructionNote] = [],
                contacts: [EmergencyContact] = [], vet: VetInfo = VetInfo(), home: HomeAccess = HomeAccess()) {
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
        self.notes = notes
        self.contacts = contacts
        self.vet = vet
        self.home = home
    }

    /// The pet's timezone; falls back to GMT for an unknown identifier rather than crashing.
    public var timeZone: TimeZone { TimeZone(identifier: timeZoneID) ?? .gmt }
}
