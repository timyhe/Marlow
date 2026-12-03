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

    var detail: String {
        switch self {
        case .small: "Under 20 lb"
        case .medium, .unknown: "20–50 lb"
        case .large: "50–90 lb"
        case .extraLarge: "90+ lb"
        }
    }
}

extension Pet {
    /// The color behind a pet without a photo: the one picked for it, or one from its id, so it's
    /// the same on every phone.
    static func avatarColor(_ color: PetColor?, id: PetID) -> Color {
        (color ?? PetColor.choices[Int(id.rawValue.uuid.0) % PetColor.choices.count]).swatch
    }

    var avatarColor: Color { Self.avatarColor(color, id: id) }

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
    static let choices: [PetColor] = [.orange, .pink, .purple, .blue, .teal, .green]

    var swatch: Color {
        switch self {
        case .orange, .unknown: .boubaOrange
        case .pink: Color(red: 1.0, green: 0.42, blue: 0.68)
        case .purple: Color(red: 0.56, green: 0.40, blue: 0.95)
        case .blue: Color(red: 0.20, green: 0.58, blue: 1.0)
        case .teal: Color(red: 0.10, green: 0.68, blue: 0.70)
        case .green: Color(red: 0.20, green: 0.72, blue: 0.45)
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
        case .litter: "sparkles"
        case .treat: "bone"
        case .grooming: "comb"
        case .custom, .unknown: "star"
        }
    }

    var color: Color {
        switch self {
        case .food: .petOrange
        case .water: Color(red: 0.20, green: 0.58, blue: 1.0)
        case .medication: Color(red: 0.95, green: 0.30, blue: 0.40)
        case .bathroom: Color(red: 0.90, green: 0.66, blue: 0.10)
        case .walk: Color(red: 0.20, green: 0.72, blue: 0.45)
        case .play: Color(red: 0.56, green: 0.40, blue: 0.95)
        case .litter: Color(red: 0.10, green: 0.68, blue: 0.70)
        case .treat: Color(red: 1.0, green: 0.42, blue: 0.68)
        case .grooming: Color(red: 0.36, green: 0.42, blue: 0.90)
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

    var detail: String {
        switch self {
        case .owner: "Shares care and can change everything, including the team."
        case .sitter, .unknown: "Sees everything and checks off tasks. Can't change the routine."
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
