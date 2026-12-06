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
    /// Avatar colors. A pet's is picked from its id, so it's the same on every phone. New colors go on the end,
    /// since a picked color is kept as its index; `paletteOrder` sets the order they're offered in.
    static let palette: [Color] = [
        .boubaOrange,
        BoubaPalette.pink,
        BoubaPalette.purple,
        BoubaPalette.blue,
        BoubaPalette.teal,
        BoubaPalette.green,
        BoubaPalette.red,
        BoubaPalette.yellow,
        BoubaPalette.indigo,
        BoubaPalette.brown,
    ]

    static let paletteNames = ["Orange", "Pink", "Purple", "Blue", "Teal", "Green", "Red", "Yellow", "Indigo", "Brown"]

    /// The palette round the color wheel, for showing as swatches.
    static let paletteOrder = [6, 0, 7, 5, 4, 3, 8, 2, 1, 9]

    /// Where this pet's color sits in `palette`.
    var paletteIndex: Int {
        // MOCK DATA: a color picked on this phone (see MockPetColors).
        if let picked = MockPetColors.picked[id], Self.palette.indices.contains(picked) {
            return picked
        }
        return Int(id.rawValue.uuid.0) % Self.palette.count
    }

    var color: Color { Self.palette[paletteIndex] }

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
        case .water: BoubaPalette.blue
        case .medication: BoubaPalette.rose
        case .bathroom: BoubaPalette.mustard
        case .walk: BoubaPalette.green
        case .play: BoubaPalette.purple
        case .litter: BoubaPalette.teal
        case .treat: BoubaPalette.pink
        case .grooming: BoubaPalette.periwinkle
        case .custom, .unknown: Color(.systemGray)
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
        let colors: [Color] = [.purple, .pink, .teal, .indigo, .mint, .blue, .boubaOrange]
        return colors[Int(id.rawValue.uuid.0) % colors.count]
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
