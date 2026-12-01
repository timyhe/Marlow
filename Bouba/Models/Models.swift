import SwiftUI
import UIKit
// Every screen works with the domain types, so the app imports them once, here.
@_exported import PetCareDomain

// The domain types live in the PetCareDomain package and know nothing about UI.
// This file gives them their on-screen words, symbols and colors.

// MARK: - Pet basics

extension Species {
    var label: String { rawValue.capitalized }
    var symbol: String {
        switch self {
        case .dog: return "dog.fill"
        case .cat: return "cat.fill"
        }
    }
}

extension PetSize {
    var label: String {
        switch self {
        case .small: return "Small"
        case .medium: return "Medium"
        case .large: return "Large"
        case .extraLarge: return "XL"
        }
    }
    /// One- or two-letter size, as in "Size M".
    var short: String {
        switch self {
        case .small: return "S"
        case .medium: return "M"
        case .large: return "L"
        case .extraLarge: return "XL"
        }
    }
    var detail: String {
        switch self {
        case .small: return "Under 20 lb"
        case .medium: return "20–50 lb"
        case .large: return "50–90 lb"
        case .extraLarge: return "90+ lb"
        }
    }
}

extension PetProfile {
    /// Age in whole years, from the birth month. Setting it moves the birth month.
    var age: Int {
        get { birthMonth.age(on: Date(), in: timeZone) }
        set { birthMonth = BirthMonth(age: newValue, on: Date(), in: timeZone) }
    }

    var color: Color { avatarColor.color }
}

extension InstructionNote {
    var symbol: String {
        switch topic {
        case .general: return "info.circle.fill"
        case .personality: return "face.smiling.inverse"
        case .bedtime: return "moon.fill"
        case .walks: return "figure.walk"
        case .feeding: return "fork.knife"
        }
    }
}

extension VetPermission {
    var label: String {
        switch self {
        case .anytime: return "Take to the vet anytime"
        case .callFirst: return "Call me first"
        case .emergencyOnly: return "Emergencies only"
        }
    }
    var detail: String {
        switch self {
        case .anytime: return "You don't need to ask before taking them in."
        case .callFirst: return "Reach the owner before any vet visit."
        case .emergencyOnly: return "Only go without asking if it's urgent."
        }
    }
    var symbol: String {
        switch self {
        case .anytime: return "checkmark.shield.fill"
        case .callFirst: return "phone.badge.waveform.fill"
        case .emergencyOnly: return "light.beacon.max.fill"
        }
    }
}

// MARK: - Colors

extension AvatarColor {
    static let orange = AvatarColor(rawValue: "orange")
    static let pink = AvatarColor(rawValue: "pink")
    static let purple = AvatarColor(rawValue: "purple")
    static let teal = AvatarColor(rawValue: "teal")
    static let indigo = AvatarColor(rawValue: "indigo")
    static let mint = AvatarColor(rawValue: "mint")
    static let blue = AvatarColor(rawValue: "blue")
    // The brighter swatches offered for a new pet's avatar.
    static let petPink = AvatarColor(rawValue: "pet-pink")
    static let petPurple = AvatarColor(rawValue: "pet-purple")
    static let petBlue = AvatarColor(rawValue: "pet-blue")
    static let petTeal = AvatarColor(rawValue: "pet-teal")
    static let petGreen = AvatarColor(rawValue: "pet-green")

    /// Colors to pick from for a new pet; orange (index 0) is the default.
    static let petPalette: [AvatarColor] = [.orange, .petPink, .petPurple, .petBlue, .petTeal, .petGreen]
    /// Colors given at random to someone new on the care team.
    static let peoplePalette: [AvatarColor] = [.purple, .pink, .teal, .indigo, .mint, .blue]

    var color: Color {
        switch rawValue {
        case "pink": return .pink
        case "purple": return .purple
        case "teal": return .teal
        case "indigo": return .indigo
        case "mint": return .mint
        case "blue": return .blue
        case "pet-pink": return Color(red: 1.0, green: 0.42, blue: 0.68)
        case "pet-purple": return Color(red: 0.56, green: 0.40, blue: 0.95)
        case "pet-blue": return Color(red: 0.20, green: 0.58, blue: 1.0)
        case "pet-teal": return Color(red: 0.10, green: 0.68, blue: 0.70)
        case "pet-green": return Color(red: 0.20, green: 0.72, blue: 0.45)
        default: return .boubaOrange
        }
    }
}

// MARK: - Tasks

extension TaskKind {
    var label: String {
        switch self {
        case .food: return "Food"
        case .water: return "Water"
        case .medication: return "Meds"
        case .bathroom: return "Potty"
        case .walk: return "Walk"
        case .play: return "Play"
        case .litter: return "Litter"
        case .treat: return "Treat"
        case .grooming: return "Groom"
        case .custom: return "Other"
        }
    }

    var defaultTitle: String {
        switch self {
        case .food: return "Feed"
        case .water: return "Fresh water"
        case .medication: return "Medication"
        case .bathroom: return "Potty break"
        case .walk: return "Walk"
        case .play: return "Play time"
        case .litter: return "Scoop litter"
        case .treat: return "Treats"
        case .grooming: return "Brushing"
        case .custom: return "Task"
        }
    }

    var symbol: String {
        switch self {
        case .food: return "fork.knife"
        case .water: return "drop.fill"
        case .medication: return "pills.fill"
        case .bathroom: return "tree.fill"
        case .walk: return "figure.walk"
        case .play: return "tennisball.fill"
        case .litter: return "sparkles"
        case .treat: return "heart.fill"
        case .grooming: return "scissors"
        case .custom: return "star.fill"
        }
    }

    var color: Color {
        switch self {
        case .food: return .petOrange
        case .water: return Color(red: 0.20, green: 0.58, blue: 1.0)
        case .medication: return Color(red: 0.95, green: 0.30, blue: 0.40)
        case .bathroom: return Color(red: 0.90, green: 0.66, blue: 0.10)
        case .walk: return Color(red: 0.20, green: 0.72, blue: 0.45)
        case .play: return Color(red: 0.56, green: 0.40, blue: 0.95)
        case .litter: return Color(red: 0.10, green: 0.68, blue: 0.70)
        case .treat: return Color(red: 1.0, green: 0.42, blue: 0.68)
        case .grooming: return Color(red: 0.36, green: 0.42, blue: 0.90)
        case .custom: return Color(.systemGray)
        }
    }
}

// MARK: - Updates

extension Mood {
    var label: String {
        switch self {
        case .happy: return "Happy"
        case .sleepy: return "Sleepy"
        case .ateWell: return "Ate well"
        case .playful: return "Playful"
        case .missingYou: return "Missing you"
        case .seemsOff: return "Seems off"
        }
    }

    var symbol: String {
        switch self {
        case .happy: return "face.smiling"
        case .sleepy: return "moon.zzz.fill"
        case .ateWell: return "fork.knife"
        case .playful: return "tennisball.fill"
        case .missingYou: return "heart.fill"
        case .seemsOff: return "thermometer.medium"
        }
    }
}

extension PetUpdate {
    var date: Date { at }
}

// MARK: - Care team

extension Role {
    var label: String {
        switch self {
        case .admin: return "Owner"
        case .coOwner: return "Co-owner"
        case .petSitter: return "Pet sitter"
        case .regularSitter: return "Regular sitter"
        }
    }
    var detail: String {
        switch self {
        case .admin: return "Owns the pet and manages the care team."
        case .coOwner: return "Shares care day to day. Always has access."
        case .petSitter: return "Access for specific dates, like a trip."
        case .regularSitter: return "Ongoing access for trusted friends who help often."
        }
    }
    var symbol: String {
        switch self {
        case .admin: return "house.fill"
        case .coOwner: return "person.2.fill"
        case .petSitter: return "calendar.badge.clock"
        case .regularSitter: return "heart.circle.fill"
        }
    }
}

extension PhotoFrequency {
    var label: String {
        switch self {
        case .none: return "Not needed"
        case .daily: return "Once a day"
        case .everyVisit: return "Every visit"
        case .lots: return "As many as possible!"
        }
    }
}

extension AccessStatus {
    var label: String {
        switch self {
        case .pending: return "Invite sent"
        case .upcoming: return "Upcoming"
        case .active: return "Active"
        case .ended: return "Ended"
        }
    }
    var color: Color {
        switch self {
        case .pending: return .boubaOrange
        case .upcoming: return .blue
        case .active: return .boubaGreen
        case .ended: return .gray
        }
    }
}

func makeInviteCode() -> String {
    let chars = Array("ABCDEFGHJKLMNPQRSTUVWXYZ23456789")
    return String((0..<6).map { _ in chars.randomElement()! })
}

extension LocalDate {
    /// The device's calendar day for `date`; the week strip and date pickers work in these.
    init(device date: Date) { self.init(date, in: .current) }
    /// Midnight of this day on the device's calendar.
    var deviceDate: Date { start(in: .current) }
}

extension CareTeamMember {
    /// Someone about to be invited: a pet sitter for the next few days, by default.
    static func newInvite(petID: PetID) -> CareTeamMember {
        let today = LocalDate(device: Date())
        return CareTeamMember(petID: petID, name: "",
                              avatarColor: AvatarColor.peoplePalette.randomElement() ?? .purple,
                              role: .petSitter, status: .invited,
                              accessStart: today, accessEnd: today.adding(days: 3), earlyAccessDays: 3,
                              notifications: .init(completionAlerts: true, photoFrequency: .daily),
                              inviteCode: makeInviteCode())
    }

    var color: Color { avatarColor.color }
    /// Name of a bundled portrait; falls back to initials when nil or missing.
    var photo: String? { avatar?.assetName }

    /// First day of a pet sitter's access, as a date for date pickers.
    var start: Date {
        get { (accessStart ?? LocalDate(device: Date())).deviceDate }
        set { accessStart = LocalDate(device: newValue) }
    }

    /// Last day of a pet sitter's access, as a date for date pickers.
    var end: Date {
        get { (accessEnd ?? LocalDate(device: Date()).adding(days: 3)).deviceDate }
        set { accessEnd = LocalDate(device: newValue) }
    }

    var notifyOnComplete: Bool {
        get { notifications.completionAlerts }
        set { notifications.completionAlerts = newValue }
    }

    var photoFrequency: PhotoFrequency {
        get { notifications.photoFrequency }
        set { notifications.photoFrequency = newValue }
    }

    var checkInOut: Bool {
        get { notifications.checkInOut }
        set { notifications.checkInOut = newValue }
    }

    var showHomeAccess: Bool {
        get { canSeeHomeDetails }
        set { canSeeHomeDetails = newValue }
    }

    var inviteURL: URL { URL(string: "https://bouba.app/join/\(inviteCode ?? "")")! }

    var accessSummary: String {
        role == .petSitter ? "\(start.shortDay) – \(end.shortDay)" : "Always"
    }

    func isActive(on day: Date) -> Bool { isActive(on: LocalDate(device: day)) }

    var status: AccessStatus { accessStatus(on: LocalDate(device: Date())) }
}

// MARK: - Notifications

struct AppNotification: Identifiable {
    let id = UUID()
    var date: Date
    var symbol: String
    var color: Color
    var title: String
    var body: String
    /// Who it's about, shown as their photo or initial beside the action icon.
    var actor: String? = nil
    var actorColor: Color = .boubaOrange
    /// For a shared update: the answer to "How's <pet> doing?", and any photos.
    var mood: Mood? = nil
    var photos: [PhotoRef] = []
}
