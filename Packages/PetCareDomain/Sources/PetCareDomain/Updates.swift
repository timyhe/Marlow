import Foundation

public enum Mood: String, CaseIterable, Codable, Sendable {
    case happy, sleepy, ateWell, playful, missingYou, seemsOff
}

/// Something shared about the pet: a photo post with a note and mood, or a visit check-in/out.
/// Append-only, so it has no revision.
public struct PetUpdate: Identifiable, Hashable, Codable, Sendable {
    public enum Kind: String, Codable, Sendable {
        case post, arrived, left
    }

    public var id: UpdateID
    public var petID: PetID
    public var at: Date
    /// Credited to the team member, not the account.
    public var by: MemberID
    public var kind: Kind
    public var text: String
    public var mood: Mood?
    public var photos: [PhotoRef]

    public init(id: UpdateID = UpdateID(), petID: PetID, at: Date, by: MemberID, kind: Kind = .post,
                text: String = "", mood: Mood? = nil, photos: [PhotoRef] = []) {
        self.id = id
        self.petID = petID
        self.at = at
        self.by = by
        self.kind = kind
        self.text = text
        self.mood = mood
        self.photos = photos
    }
}
