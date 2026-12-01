import Foundation

public enum TaskKind: String, CaseIterable, Codable, Sendable {
    case food, water, medication, bathroom, walk, play, litter, treat, grooming, custom

    /// One-tap answers someone can attach when completing; the chosen one is stored on the
    /// completion as `quickAnswer`.
    public var quickOptions: [String] {
        switch self {
        case .food: ["Ate it all", "Ate some", "Didn't eat"]
        case .water: ["Refilled", "Cleaned bowl"]
        case .medication: ["Given", "Hidden in food", "Refused"]
        case .bathroom: ["Pee", "Poop", "Both", "Nothing"]
        case .walk: ["15 min", "30 min", "45 min", "1 hr"]
        case .play: ["10 min", "20 min", "30 min"]
        case .litter: ["Scooped", "Full change"]
        case .treat: ["1 treat", "2 treats"]
        case .grooming: ["Brushed", "Nails", "Bath"]
        case .custom: []
        }
    }
}

/// How much to give or do, e.g. "1" + "cup kibble", "30" + "min", or just "Fill bowl".
/// `quantity` is text so ranges and fractions ("1–2", "½") survive as written.
public struct TaskAmount: Hashable, Codable, Sendable, CustomStringConvertible {
    public var quantity: String
    public var unit: String

    public init(quantity: String = "", unit: String = "") {
        self.quantity = quantity
        self.unit = unit
    }

    /// Splits typed text into a leading quantity and the rest: "1–2 biscuits" is "1–2" and
    /// "biscuits"; "Fill bowl" has no quantity.
    public init(parsing text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let first = trimmed.prefix { !$0.isWhitespace }
        let quantityChars = CharacterSet(charactersIn: "0123456789.,/–-½⅓⅔¼¾⅛")
        let isQuantity = !first.isEmpty && first.unicodeScalars.allSatisfy(quantityChars.contains)
            && first.unicodeScalars.contains { CharacterSet(charactersIn: "0123456789½⅓⅔¼¾⅛").contains($0) }
        if isQuantity {
            self.init(quantity: String(first),
                      unit: trimmed.dropFirst(first.count).trimmingCharacters(in: .whitespaces))
        } else {
            self.init(quantity: "", unit: trimmed)
        }
    }

    public var isEmpty: Bool { quantity.isEmpty && unit.isEmpty }

    /// "1 cup kibble", "30 min", "Fill bowl".
    public var description: String {
        [quantity, unit].filter { !$0.isEmpty }.joined(separator: " ")
    }
}

/// A recurring piece of care: a template with a schedule. Its slots on a given day are
/// `TaskOccurrence`s. Tasks are archived, never deleted, so History keeps their names.
public struct CareTask: Identifiable, Hashable, Codable, Sendable {
    public var id: TaskID
    public var petID: PetID
    public var kind: TaskKind
    public var title: String
    public var amount: TaskAmount
    public var instructions: String
    public var schedule: TaskSchedule
    /// Strict timing (like medication): when late, everyone on the team hears about it at once.
    public var isStrict: Bool
    /// Position in the owner-ranked Must do list, 1 first; nil when not a Must do.
    public var mustDoRank: Int?
    /// Position in the routine, which the owner can reorder.
    public var routineOrder: Int
    public var archivedAt: Date?

    public init(id: TaskID = TaskID(), petID: PetID, kind: TaskKind, title: String,
                amount: TaskAmount = TaskAmount(), instructions: String = "",
                schedule: TaskSchedule, isStrict: Bool = false, mustDoRank: Int? = nil,
                routineOrder: Int = 0, archivedAt: Date? = nil) {
        self.id = id
        self.petID = petID
        self.kind = kind
        self.title = title
        self.amount = amount
        self.instructions = instructions
        self.schedule = schedule
        self.isStrict = isStrict
        self.mustDoRank = mustDoRank
        self.routineOrder = routineOrder
        self.archivedAt = archivedAt
    }

    public var isArchived: Bool { archivedAt != nil }
}
