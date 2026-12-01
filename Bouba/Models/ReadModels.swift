import SwiftUI
import UIKit
import PetCareDomain

// Read models: the domain records the screens need, put together for one viewer.
// The store builds them from the repository's data; views read them and hand edits back.

/// One pet as the current user sees it: its profile, routine, care team and updates,
/// plus the user's own place on its team. Reads through to the profile's fields, so
/// `pet.name` and `$draft.vet.clinic` work as before.
@dynamicMemberLookup
struct Pet: Identifiable {
    var profile: PetProfile
    /// The routine, in the owner's order, without archived tasks.
    var tasks: [RoutineTask]
    /// Everyone on the care team, the viewer and pending invites included.
    var team: [CareTeamMember]
    var updates: [PetUpdate]
    /// The current user's membership: their role for this pet. Nil only for a placeholder.
    var viewer: CareTeamMember?
    /// The profile photo, loaded. Setting it (in an edit draft) replaces the photo on save.
    var photo: UIImage?
    /// UI-only fields the model deliberately doesn't have. See `PetUIPlaceholders`.
    var placeholders = PetUIPlaceholders()

    var id: PetID { profile.id }

    /// Home access as the screens show it: the profile's address and notes, plus the
    /// placeholder door code and Wi-Fi.
    var home: HomeDetails {
        get { HomeDetails(access: profile.home, placeholders: placeholders) }
        set {
            profile.home = newValue.access
            placeholders = newValue.placeholders
        }
    }

    /// The species as the screens offer it, "Other" included.
    var species: SpeciesChoice {
        get { placeholders.isOtherSpecies ? .other : SpeciesChoice(profile.species) }
        set {
            placeholders.isOtherSpecies = newValue == .other
            profile.species = newValue.domainSpecies
        }
    }

    var subtitle: String {
        [profile.breed.isEmpty ? species.label : profile.breed, "\(profile.age) yr\(profile.age == 1 ? "" : "s")", profile.size.label]
            .joined(separator: " · ")
    }

    /// Everyone on the team except the viewer.
    var caretakers: [CareTeamMember] { team.filter { $0.id != viewer?.id } }

    subscript<T>(dynamicMember keyPath: WritableKeyPath<PetProfile, T>) -> T {
        get { profile[keyPath: keyPath] }
        set { profile[keyPath: keyPath] = newValue }
    }

    subscript<T>(dynamicMember keyPath: KeyPath<PetProfile, T>) -> T {
        profile[keyPath: keyPath]
    }
}

// MARK: - UI placeholders

/// UI placeholder, not backed by the model: the door code, Wi-Fi and "Other" species that the
/// design still shows. The app deliberately never stores codes or passwords, and the domain only
/// knows cats and dogs, so these live in app memory only and are never sent to the repository.
/// They go when the design drops them.
struct PetUIPlaceholders: Hashable {
    var code = ""
    var wifiName = ""
    var wifiPassword = ""
    var isOtherSpecies = false
}

/// Home access for the screens: the model's address, entry and notes, plus the placeholder
/// door code and Wi-Fi (see `PetUIPlaceholders`).
struct HomeDetails: Hashable {
    var access: HomeAccess
    var placeholders: PetUIPlaceholders

    var address: String {
        get { access.address }
        set { access.address = newValue }
    }
    var entry: String {
        get { access.entry }
        set { access.entry = newValue }
    }
    var notes: String {
        get { access.notes }
        set { access.notes = newValue }
    }
    var code: String {
        get { placeholders.code }
        set { placeholders.code = newValue }
    }
    var wifiName: String {
        get { placeholders.wifiName }
        set { placeholders.wifiName = newValue }
    }
    var wifiPassword: String {
        get { placeholders.wifiPassword }
        set { placeholders.wifiPassword = newValue }
    }
}

/// The species the screens offer. "Other" is a UI placeholder (see `PetUIPlaceholders`):
/// the model only knows cats and dogs, so an "Other" pet is stored as a dog.
enum SpeciesChoice: String, CaseIterable, Identifiable {
    case dog, cat, other
    var id: String { rawValue }

    init(_ species: Species) {
        switch species {
        case .dog: self = .dog
        case .cat: self = .cat
        }
    }

    var domainSpecies: Species { self == .cat ? .cat : .dog }

    var label: String { rawValue.capitalized }
    var symbol: String {
        switch self {
        case .dog: return "dog.fill"
        case .cat: return "cat.fill"
        case .other: return "pawprint.fill"
        }
    }
}

/// A task with what's been recorded against its slots. Reads through to the task's fields.
@dynamicMemberLookup
struct RoutineTask: Identifiable, Hashable {
    var task: CareTask
    /// Recorded occurrences of this task (untouched slots aren't stored).
    var occurrences: [TaskOccurrence]
    var timeZone: TimeZone

    var id: TaskID { task.id }

    subscript<T>(dynamicMember keyPath: WritableKeyPath<CareTask, T>) -> T {
        get { task[keyPath: keyPath] }
        set { task[keyPath: keyPath] = newValue }
    }

    // MARK: Time

    /// The task's time of day. Today's editor sets one time per task; schedules with several
    /// times show their first here.
    var time: TimeOfDay {
        get { task.schedule.times.first ?? TimeOfDay(hour: 9, minute: 0) }
        set { task.schedule = .daily(at: newValue, window: task.schedule.window ?? .minutes(30)) }
    }

    var hour: Int {
        get { time.hour }
        set { time = TimeOfDay(hour: newValue, minute: time.minute) }
    }

    var minute: Int {
        get { time.minute }
        set { time = TimeOfDay(hour: time.hour, minute: newValue) }
    }

    var minutesOfDay: Int { time.minutesSinceMidnight }
    var timeString: String { Date().at(hour: hour, minute: minute).timeString }

    var amount: String {
        get { task.amount.description }
        set { task.amount = TaskAmount(parsing: newValue) }
    }

    var isTimeSensitive: Bool {
        get { task.isStrict }
        set { task.isStrict = newValue }
    }

    // MARK: Slots

    /// The task's slot on a device-calendar day: its first due time that day, with anything
    /// recorded for it.
    func slot(on day: Date) -> TaskOccurrence? {
        task.occurrences(on: LocalDate(device: day), in: timeZone, recorded: occurrences).first
    }

    func completion(on day: Date) -> Completion? {
        slot(on: day).flatMap(Completion.init)
    }

    /// Every completion, oldest first.
    var completions: [Completion] {
        occurrences.compactMap(Completion.init).sorted { $0.date < $1.date }
    }

    var lastCompletion: Completion? {
        completions.last { $0.date <= Date() }
    }

    /// Late per the PRD rules, in the pet's timezone, and not done.
    func isLate(on day: Date) -> Bool {
        guard let slot = slot(on: day), let window = task.schedule.window else { return false }
        return slot.isLate(window: window, at: Date(), in: timeZone)
    }
}

/// A logged completion, flattened for display.
struct Completion: Identifiable, Hashable {
    /// The occurrence it completes.
    let id: OccurrenceID
    var date: Date
    /// The team member credited.
    var by: MemberID
    var option: String?
    var note: String
    var photo: PhotoRef?

    init?(_ occurrence: TaskOccurrence) {
        guard let done = occurrence.completion else { return nil }
        id = occurrence.id
        date = done.at
        by = done.by
        option = done.quickAnswer
        note = done.note
        photo = done.photo
    }
}

/// Loads photos by reference. Photos taken in the app are kept in memory until there's storage.
@MainActor
final class PhotoLibrary {
    static let shared = PhotoLibrary()
    private var images: [String: UIImage] = [:]

    func image(for photo: PhotoRef) -> UIImage? {
        if let name = photo.assetName { return UIImage(named: name) }
        return images[photo.path]
    }

    /// Keeps `image` and returns a reference to it.
    func add(_ image: UIImage) -> PhotoRef {
        let photo = PhotoRef(path: "local/\(UUID().uuidString).jpg")
        images[photo.path] = image
        return photo
    }
}
