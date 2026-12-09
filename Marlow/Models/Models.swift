@_exported import PetCareCore
import SwiftUI

// The data types are PetCareCore's, which mirror the database tables. This file adds what the
// screens need to show them: labels, symbols and colors.

// MARK: - Pet basics

extension Species {
    /// The species to pick from. `.unknown` is only ever read, never offered.
    static let choices: [Species] = [.dog, .cat, .other]

    var label: String {
        switch self {
        case .dog: "Dog"
        case .cat: "Cat"
        case .other, .unknown: "Other"
        }
    }

    var symbol: String {
        switch self {
        case .dog: "dog"
        case .cat: "cat"
        case .other, .unknown: "paw"
        }
    }
}

extension PetSize {
    static let choices: [PetSize] = [.small, .medium, .large, .extraLarge]

    var label: String {
        switch self {
        case .small: "Small"
        case .medium, .unknown: "Medium"
        case .large: "Large"
        case .extraLarge: "XL"
        }
    }

    /// One- or two-letter size, as in "Size M".
    var short: String {
        switch self {
        case .small: "S"
        case .medium, .unknown: "M"
        case .large: "L"
        case .extraLarge: "XL"
        }
    }

    /// The weight range for this size, which depends on the species. Nil for other species,
    /// where one scale wouldn't fit a hamster and a horse.
    func weightRange(for species: Species, in unit: WeightUnit) -> String? {
        switch (species, unit) {
        case (.cat, .lb):
            switch self {
            case .small: "Under 8 lb"
            case .medium, .unknown: "8–10 lb"
            case .large: "10–12 lb"
            case .extraLarge: "Over 12 lb"
            }
        case (.cat, .kg):
            switch self {
            case .small: "Under 3.5 kg"
            case .medium, .unknown: "3.5–4.5 kg"
            case .large: "4.5–5.5 kg"
            case .extraLarge: "Over 5.5 kg"
            }
        case (.dog, .lb):
            switch self {
            case .small: "Under 20 lb"
            case .medium, .unknown: "20–50 lb"
            case .large: "50–90 lb"
            case .extraLarge: "Over 90 lb"
            }
        case (.dog, .kg):
            switch self {
            case .small: "Under 9 kg"
            case .medium, .unknown: "9–23 kg"
            case .large: "23–40 kg"
            case .extraLarge: "Over 40 kg"
            }
        default: nil
        }
    }
}

/// Pounds or kilograms for pet sizes. Starts on the phone's region (pounds in the US) and
/// can be switched on the size step.
enum WeightUnit: String, CaseIterable {
    case lb, kg

    /// The label on the size step's unit switch.
    var label: String {
        switch self {
        case .lb: "Imperial (lbs)"
        case .kg: "Metric (kg)"
        }
    }

    static var local: WeightUnit { Locale.current.measurementSystem == .us ? .lb : .kg }
}

extension Pet {
    /// Avatar colors, in the order of `PetColor.palette`. A pet without a picked color gets one from
    /// its id, so it's the same on every phone. `paletteOrder` sets the order they're offered in.
    static let palette: [Color] = PetColor.palette.map(\.swatch)

    static let paletteNames = PetColor.palette.map(\.name)

    /// The palette round the color wheel, for showing as swatches.
    static let paletteOrder = [6, 0, 7, 5, 4, 3, 8, 2, 1, 9]

    /// Where this pet's color sits in `palette`: the one picked for it, or one from its id.
    var paletteIndex: Int { Self.paletteIndex(color, id: id) }

    static func paletteIndex(_ color: PetColor?, id: PetID) -> Int {
        color.flatMap { PetColor.palette.firstIndex(of: $0) } ?? Int(id.rawValue.uuid.0) % palette.count
    }

    /// The color behind a pet without a photo.
    var avatarColor: Color { Self.palette[paletteIndex] }

    var ageYears: Int { age(on: Date()) }

    var subtitle: String {
        [breed.isEmpty ? species.label : breed, "\(ageYears) yr\(ageYears == 1 ? "" : "s")", size.label]
            .joined(separator: " · ")
    }

    /// The first of the month `years` ago, which is how a birthday is stored.
    static func bornOn(yearsAgo years: Int, in zone: TimeZone = .current) -> LocalDate {
        let today = LocalDate(Date(), in: zone)
        return LocalDate(year: today.year - years, month: today.month, day: 1)
    }

    /// The pet's day that a date picked on this phone stands for: the same calendar day.
    static func day(for date: Date) -> LocalDate { LocalDate(date, in: .current) }

    var today: LocalDate { LocalDate(Date(), in: zone) }
}

extension PetColor {
    /// Every color, in the order a pet's color from its id is picked. New colors go on the end, so
    /// existing pets keep theirs.
    static let palette: [PetColor] = [.orange, .pink, .purple, .blue, .teal, .green, .red, .yellow, .indigo, .brown]

    var swatch: Color {
        switch self {
        case .orange, .unknown: .marlowOrange
        case .pink: MarlowPalette.pink
        case .purple: MarlowPalette.purple
        case .blue: MarlowPalette.blue
        case .teal: MarlowPalette.teal
        case .green: MarlowPalette.green
        case .red: MarlowPalette.red
        case .yellow: MarlowPalette.yellow
        case .indigo: MarlowPalette.indigo
        case .brown: MarlowPalette.brown
        }
    }

    var name: String {
        switch self {
        case .orange, .unknown: "Orange"
        case .pink: "Pink"
        case .purple: "Purple"
        case .blue: "Blue"
        case .teal: "Teal"
        case .green: "Green"
        case .red: "Red"
        case .yellow: "Yellow"
        case .indigo: "Indigo"
        case .brown: "Brown"
        }
    }
}

extension VetPermission {
    static let choices: [VetPermission] = [.anytime, .callFirst, .emergencyOnly]

    var label: String {
        switch self {
        case .anytime: "Take to the vet anytime"
        case .callFirst, .unknown: "Call me first"
        case .emergencyOnly: "Emergencies only"
        }
    }

    var detail: String {
        switch self {
        case .anytime: "You don't need to ask before taking them in."
        case .callFirst, .unknown: "Reach the owner before any vet visit."
        case .emergencyOnly: "Only go without asking if it's urgent."
        }
    }

    var symbol: String {
        switch self {
        case .anytime: "shield-check"
        case .callFirst, .unknown: "phone-ringing"
        case .emergencyOnly: "siren"
        }
    }
}

extension HomeAccess {
    static var fields: [WritableKeyPath<HomeAccess, String>] {
        [\.address, \.entry, \.code, \.wifiName, \.wifiPassword, \.notes]
    }

    var isEmpty: Bool { Self.fields.allSatisfy { self[keyPath: $0].isEmpty } }

    var trimmed: HomeAccess {
        var result = self
        for f in Self.fields { result[keyPath: f] = result[keyPath: f].trimmingCharacters(in: .whitespacesAndNewlines) }
        return result
    }
}

// MARK: - Tasks

extension TaskKind {
    static let choices: [TaskKind] = [.food, .water, .medication, .bathroom, .walk, .play, .litter, .treat, .grooming, .custom]

    var label: String {
        switch self {
        case .food: "Food"
        case .water: "Water"
        case .medication: "Meds"
        case .bathroom: "Potty"
        case .walk: "Walk"
        case .play: "Play"
        case .litter: "Litter"
        case .treat: "Treat"
        case .grooming: "Groom"
        case .custom, .unknown: "Other"
        }
    }

    var defaultTitle: String {
        switch self {
        case .food: "Feed"
        case .water: "Fresh water"
        case .medication: "Medication"
        case .bathroom: "Potty break"
        case .walk: "Walk"
        case .play: "Play time"
        case .litter: "Scoop litter"
        case .treat: "Treats"
        case .grooming: "Brushing"
        case .custom, .unknown: "Task"
        }
    }

    var symbol: String {
        switch self {
        case .food: "bowl"
        case .water: "drop"
        case .medication: "pill"
        case .bathroom: "tree"
        case .walk: "walk"
        case .play: "ball"
        case .litter: "litter"
        case .treat: "bone"
        case .grooming: "comb"
        case .custom, .unknown: "star"
        }
    }

    var color: Color {
        switch self {
        case .food: .foodBrown
        case .water: MarlowPalette.blue
        case .medication: MarlowPalette.rose
        case .bathroom: MarlowPalette.mustard
        case .walk: MarlowPalette.green
        case .play: MarlowPalette.purple
        case .litter: MarlowPalette.teal
        case .treat: MarlowPalette.pink
        case .grooming: MarlowPalette.periwinkle
        case .custom, .unknown: Color(.systemGray)
        }
    }
}

extension TaskKind {
    /// One-tap answers a caretaker can attach when completing.
    var quickOptions: [String] {
        switch self {
        case .food: return ["Ate it all", "Ate some", "Didn't eat"]
        case .water: return ["Refilled", "Cleaned bowl"]
        case .medication: return ["Given", "Hidden in food", "Refused"]
        case .bathroom: return ["Pee", "Poop", "Both", "Nothing"]
        case .walk: return ["15 min", "30 min", "45 min", "1 hr"]
        case .play: return ["10 min", "20 min", "30 min"]
        case .litter: return ["Scooped", "Full change"]
        case .treat: return ["1 treat", "2 treats"]
        case .grooming: return ["Brushed", "Nails", "Bath"]
        case .custom, .unknown: return []
        }
    }
}

extension TimeOfDay {
    /// "8:15 AM", in this phone's format.
    var timeString: String { date.timeString }

    /// Today at this time on this phone, for time pickers.
    var date: Date { Date().at(hour: hour, minute: minute) }

    init(_ date: Date) {
        let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
        self.init(hour: parts.hour ?? 0, minute: parts.minute ?? 0)
    }
}

extension CareTask {
    var timeString: String { dueTime.timeString }

    /// When it happens, as a heading: "Daily at 8:15 AM", "Every Wednesday at 8:15 AM", "Dec 10 at 8:15 AM".
    var scheduleString: String {
        switch repeats {
        case .daily, .unknown: "Daily at \(timeString)"
        case .weekly: "Every \(weekday.map(Repeats.weekdayName) ?? "week") at \(timeString)"
        case .once: "\(onceOn.map { $0.date.relativeDay } ?? "Once") at \(timeString)"
        }
    }
}

extension Repeats {
    static let choices: [Repeats] = [.daily, .weekly, .once]

    var label: String {
        switch self {
        case .daily, .unknown: "Daily"
        case .weekly: "Weekly"
        case .once: "One time"
        }
    }

    /// ISO weekdays (1 is Monday) in this phone's week order, so the week starts where the calendar does.
    static var weekdaysInOrder: [Int] {
        let first = Calendar.current.firstWeekday   // 1 is Sunday
        return (0..<7).map { (first + $0 + 5) % 7 + 1 }
    }

    /// "Wednesday" for ISO weekday 3.
    static func weekdayName(_ isoWeekday: Int) -> String {
        Calendar.current.standaloneWeekdaySymbols[isoWeekday % 7]
    }

    /// "W" for ISO weekday 3.
    static func weekdayLetter(_ isoWeekday: Int) -> String {
        Calendar.current.veryShortStandaloneWeekdaySymbols[isoWeekday % 7]
    }
}

extension LocalDate {
    /// This day at midnight on this phone, for the week strip and other dates on screen.
    var date: Date { start(in: .current) }

    func adding(days: Int) -> LocalDate {
        LocalDate(date.adding(days: days), in: .current)
    }
}

// MARK: - People

extension Role {
    static let choices: [Role] = [.owner, .sitter]

    var label: String {
        switch self {
        case .owner: "Owner"
        case .sitter, .unknown: "Sitter"
        }
    }

    /// How the role reads when inviting someone to it.
    var inviteLabel: String {
        switch self {
        case .owner: "Co-owner"
        case .sitter, .unknown: "Pet sitter"
        }
    }

    /// What the role can do, as shown when inviting someone to a pet.
    func inviteDetail(petName: String) -> String {
        switch self {
        case .owner: "Same access as you. Can edit \(petName)'s profile, routine and care team."
        case .sitter, .unknown: "Can see everything and check off tasks, but can't change the routine or \(petName)'s info."
        }
    }

    var symbol: String {
        switch self {
        case .owner: "people"
        case .sitter, .unknown: "heart"
        }
    }
}

extension Person {
    /// Their name, or a stand-in while they haven't given one.
    var displayName: String { name.isEmpty ? "Someone" : name }

    /// An avatar color picked from their id, so it's the same everywhere.
    var color: Color {
        let colors: [Color] = [.purple, .pink, .teal, .indigo, .mint, .blue, .marlowOrange]
        return colors[Int(id.rawValue.uuid.0) % colors.count]
    }
}

// MARK: - Sitters

/// The days a sitter looks after a pet, first and last included.
struct Stay: Hashable {
    var start: LocalDate
    var end: LocalDate

    static var `default`: Stay {
        Stay(start: Pet.day(for: Date()), end: Pet.day(for: Date().adding(days: 3)))
    }

    func contains(_ day: Date) -> Bool { start <= Pet.day(for: day) && Pet.day(for: day) <= end }

    var summary: String { start == end ? start.date.shortDay : "\(start.date.shortDay) – \(end.date.shortDay)" }
}

/// A sitter's dates, what they're asked to do, and what they may see and change.
struct SitterTerms: Equatable {
    /// Nil when they help with no end date.
    var stay: Stay?
    var notifyOnComplete = true
    var photoFrequency: PhotoFrequency = .daily
    var checkInOut = false
    var canEditTasks = false
    var seesHome = true
}

extension PetRelation {
    var stay: Stay? {
        guard let startsOn, let endsOn else { return nil }
        return Stay(start: startsOn, end: endsOn)
    }

    var terms: SitterTerms {
        SitterTerms(stay: stay, notifyOnComplete: notifyOnComplete, photoFrequency: photoFrequency,
                    checkInOut: checkInOut, canEditTasks: canEditTasks, seesHome: seesHome)
    }

    mutating func apply(_ terms: SitterTerms) {
        startsOn = terms.stay?.start
        endsOn = terms.stay?.end
        notifyOnComplete = terms.notifyOnComplete
        photoFrequency = terms.photoFrequency
        checkInOut = terms.checkInOut
        canEditTasks = terms.canEditTasks
        seesHome = terms.seesHome
    }
}

extension PhotoFrequency {
    static let choices: [PhotoFrequency] = [.none, .daily, .everyVisit, .lots]

    var label: String {
        switch self {
        case .none, .unknown: "Not needed"
        case .daily: "Once a day"
        case .everyVisit: "Every visit"
        case .lots: "As many as possible!"
        }
    }

    /// What a sitter is told, after "would like photos". Nil when none are asked for.
    var request: String? {
        switch self {
        case .none, .unknown: nil
        case .daily: "once a day"
        case .everyVisit: "every visit"
        case .lots: "as often as you can"
        }
    }
}

/// Someone on a pet's care team, or invited to it.
struct Member: Identifiable, Hashable {
    var relation: PetRelation
    var person: Person

    var id: PersonID { person.id }
    var isJoined: Bool { relation.isJoined }
    var role: Role { relation.role }
}

extension PhoneNumber {
    /// "(917) 555-0101" for US numbers, otherwise the number as stored.
    var formatted: String {
        let digits = e164.dropFirst()
        guard digits.count == 11, digits.first == "1" else { return e164 }
        return "+1 " + PhoneEntryView.format(String(digits.dropFirst()))
    }
}
