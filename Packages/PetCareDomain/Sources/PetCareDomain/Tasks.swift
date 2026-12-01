import Foundation

public enum TaskKind: String, CaseIterable, Codable, Sendable {
    case food, water, medication, bathroom, walk, play, litter, treat, grooming, custom

    /// One-tap answers someone can attach when completing.
    public var quickAnswers: [QuickAnswer] {
        switch self {
        case .food: [.ateAll, .ateSome, .didntEat]
        case .water: [.refilled, .cleanedBowl]
        case .medication: [.given, .hiddenInFood, .refused]
        case .bathroom: [.pee, .poop, .both, .nothing]
        case .walk: [.minutes15, .minutes30, .minutes45, .hour1]
        case .play: [.minutes10, .minutes20, .minutes30]
        case .litter: [.scooped, .fullChange]
        case .treat: [.oneTreat, .twoTreats]
        case .grooming: [.brushed, .nails, .bath]
        case .custom: []
        }
    }
}

/// A one-tap answer attached to a completion, stored as a stable key ("ate_all"), never as display
/// text, so it can be translated, counted and alerted on ("didn't eat" twice in a row).
/// A key this build doesn't know still round-trips.
public struct QuickAnswer: RawRepresentable, Hashable, Codable, Sendable {
    public var rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }

    public static let ateAll = QuickAnswer(rawValue: "ate_all")
    public static let ateSome = QuickAnswer(rawValue: "ate_some")
    public static let didntEat = QuickAnswer(rawValue: "didnt_eat")
    public static let refilled = QuickAnswer(rawValue: "refilled")
    public static let cleanedBowl = QuickAnswer(rawValue: "cleaned_bowl")
    public static let given = QuickAnswer(rawValue: "given")
    public static let hiddenInFood = QuickAnswer(rawValue: "hidden_in_food")
    public static let refused = QuickAnswer(rawValue: "refused")
    public static let pee = QuickAnswer(rawValue: "pee")
    public static let poop = QuickAnswer(rawValue: "poop")
    public static let both = QuickAnswer(rawValue: "both")
    public static let nothing = QuickAnswer(rawValue: "nothing")
    public static let minutes10 = QuickAnswer(rawValue: "min_10")
    public static let minutes15 = QuickAnswer(rawValue: "min_15")
    public static let minutes20 = QuickAnswer(rawValue: "min_20")
    public static let minutes30 = QuickAnswer(rawValue: "min_30")
    public static let minutes45 = QuickAnswer(rawValue: "min_45")
    public static let hour1 = QuickAnswer(rawValue: "hour_1")
    public static let scooped = QuickAnswer(rawValue: "scooped")
    public static let fullChange = QuickAnswer(rawValue: "full_change")
    public static let oneTreat = QuickAnswer(rawValue: "treat_1")
    public static let twoTreats = QuickAnswer(rawValue: "treat_2")
    public static let brushed = QuickAnswer(rawValue: "brushed")
    public static let nails = QuickAnswer(rawValue: "nails")
    public static let bath = QuickAnswer(rawValue: "bath")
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

/// A recurring piece of care: a template with one or more schedules. Its slots on a given day are
/// `TaskOccurrence`s. Tasks are archived, never deleted, so History keeps their names.
public struct CareTask: Identifiable, Hashable, Codable, Sendable, Revisioned {
    public var id: TaskID
    public var petID: PetID
    public var kind: TaskKind
    public var title: String
    public var amount: TaskAmount
    public var instructions: String
    /// When it's due. Each schedule gives at most one slot a day, so a task done twice a day
    /// ("breakfast and dinner") has two schedules.
    public var schedules: [TaskSchedule]
    /// Strict timing (like medication): when late, everyone on the team hears about it at once.
    public var isStrict: Bool
    /// Position in the owner-ranked Must do list, 1 first; nil when not a Must do.
    public var mustDoRank: Int?
    /// Position in the routine, which the owner can reorder.
    public var routineOrder: Int
    public var archivedAt: Date?
    public var revision: Int
    public var updatedAt: Date?

    public init(id: TaskID = TaskID(), petID: PetID, kind: TaskKind, title: String,
                amount: TaskAmount = TaskAmount(), instructions: String = "",
                schedules: [TaskSchedule], isStrict: Bool = false, mustDoRank: Int? = nil,
                routineOrder: Int = 0, archivedAt: Date? = nil, revision: Int = 0, updatedAt: Date? = nil) {
        self.id = id
        self.petID = petID
        self.kind = kind
        self.title = title
        self.amount = amount
        self.instructions = instructions
        self.schedules = schedules
        self.isStrict = isStrict
        self.mustDoRank = mustDoRank
        self.routineOrder = routineOrder
        self.archivedAt = archivedAt
        self.revision = revision
        self.updatedAt = updatedAt
    }

    public var isArchived: Bool { archivedAt != nil }

    /// The earliest scheduled time of day, for ordering the routine.
    public var firstTime: TimeOfDay? { schedules.compactMap(\.time).min() }
}
