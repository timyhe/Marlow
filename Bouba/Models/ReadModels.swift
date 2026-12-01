import SwiftUI
import UIKit
import PetCareDomain

// Read models: the domain records the screens need, put together for one viewer.
// The store builds them from the repository's data; views read them and hand edits back.

/// One pet as the current user sees it: its profile, notes and contacts, routine, care team and
/// updates, plus the user's own place on its team. Reads through to the profile's fields, so
/// `pet.name` and `$draft.vet.clinic` work as before.
@dynamicMemberLookup
struct Pet: Identifiable {
    var profile: PetProfile
    /// Instruction notes in order. Editing the array (in a draft) adds, changes and removes notes on save.
    var notes: [InstructionNote] = []
    var contacts: [EmergencyContact] = []
    /// The routine, in the owner's order, without archived tasks.
    var tasks: [RoutineTask]
    /// The care team's members, the viewer included.
    var team: [CareTeamMember]
    /// Members and open invites, as the care team list shows them.
    var teammates: [Teammate] = []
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

    /// Everyone on the team and invited to it, except the viewer.
    var caretakers: [Teammate] { teammates.filter { $0.id != viewer.map { .member($0.id) } } }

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

    /// The task's time of day. Today's editor sets one time per task, so this is the first
    /// schedule's time; setting it moves that schedule, keeping its id so today's slot stays put.
    var time: TimeOfDay {
        get { task.firstTime ?? TimeOfDay(hour: 9, minute: 0) }
        set {
            if task.schedules.isEmpty {
                task.schedules = [.weekly(at: newValue)]
            } else {
                task.schedules[0].time = newValue
            }
        }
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

    /// The task's slots on a day of the week strip, earliest first. The strip's day is a calendar
    /// date; the slots are that date at the pet, in the pet's timezone.
    func slots(on day: Date) -> [TaskOccurrence] {
        task.occurrences(on: LocalDate(device: day), in: timeZone, recorded: occurrences)
    }

    /// The slot a task card acts on: the first one not done yet, else the last one.
    func slot(on day: Date) -> TaskOccurrence? {
        let slots = slots(on: day)
        return slots.first { !$0.isDone } ?? slots.last
    }

    func completion(on day: Date) -> Completion? {
        slots(on: day).last { $0.isDone }.flatMap(Completion.init)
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
        guard let slot = slot(on: day), let window = task.window(for: slot) else { return false }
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
    var option: QuickAnswer?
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
        switch photo.source {
        case .bundled(let name): return UIImage(named: name)
        case .stored(let path): return images[path]
        case .sample: return nil
        }
    }

    /// Keeps `image` and returns a reference to it.
    func add(_ image: UIImage) -> PhotoRef {
        let path = "local/\(UUID().uuidString).jpg"
        images[path] = image
        return .stored(path)
    }
}

/// Someone on a pet's care team list: a member, or a person invited who hasn't joined yet.
/// Both carry the same `MembershipTerms`, so the invite form edits either.
struct Teammate: Identifiable, Hashable {
    enum ID: Hashable {
        case member(MemberID)
        case invitation(InvitationID)
    }

    enum Record: Hashable {
        case member(CareTeamMember)
        case invitation(Invitation)
    }

    var record: Record
    /// The person's own name once they've joined; the name the owner typed while invited.
    var name: String
    var avatarColor: AvatarColor
    var avatar: PhotoRef?
    var terms: MembershipTerms

    var id: ID {
        switch record {
        case .member(let m): .member(m.id)
        case .invitation(let i): .invitation(i.id)
        }
    }

    init(member: CareTeamMember, profile: UserProfile?) {
        record = .member(member)
        name = profile?.displayName ?? ""
        avatarColor = profile?.avatarColor ?? .purple
        avatar = profile?.avatar
        terms = member.terms
    }

    init(invitation: Invitation) {
        record = .invitation(invitation)
        name = invitation.name
        avatarColor = invitation.avatarColor
        terms = invitation.terms
    }

    /// Someone about to be invited: a pet sitter for the next few days, by default.
    static func newInvite(petID: PetID) -> Teammate {
        let today = LocalDate(device: Date())
        return Teammate(invitation: Invitation(
            petID: petID, code: makeInviteCode(), name: "",
            avatarColor: AvatarColor.peoplePalette.randomElement() ?? .purple,
            terms: .petSitter(.starting(today), notifications: .init(completionAlerts: true, photoFrequency: .daily))))
    }

    /// Invited, not joined yet.
    var isPending: Bool {
        if case .invitation = record { return true }
        return false
    }

    var inviteCode: String? {
        if case .invitation(let invite) = record { return invite.code }
        return nil
    }

    // MARK: For the screens

    var color: Color { avatarColor.color }
    /// Name of a bundled portrait; falls back to initials when nil or missing.
    var photo: String? { avatar?.assetName }

    var role: Role {
        get { terms.role }
        set {
            if newValue == .petSitter {
                terms.makePetSitter(terms.window ?? .starting(LocalDate(device: Date())))
            } else {
                terms.setRole(newValue)
            }
        }
    }

    /// A pet sitter's first day, as a date for date pickers.
    var start: Date {
        get { (terms.window?.start ?? LocalDate(device: Date())).deviceDate }
        set {
            guard let window = terms.window else { return }
            let day = LocalDate(device: newValue)
            terms.setWindow(AccessWindow(start: day, end: max(day, window.end), earlyAccessDays: window.earlyAccessDays))
        }
    }

    /// A pet sitter's last day, as a date for date pickers.
    var end: Date {
        get { (terms.window?.end ?? LocalDate(device: Date()).adding(days: 3)).deviceDate }
        set {
            guard let window = terms.window else { return }
            terms.setWindow(AccessWindow(start: window.start, end: LocalDate(device: newValue),
                                         earlyAccessDays: window.earlyAccessDays))
        }
    }

    var earlyAccessDays: Int {
        get { terms.window?.earlyAccessDays ?? 0 }
        set {
            guard let window = terms.window else { return }
            terms.setWindow(AccessWindow(start: window.start, end: window.end, earlyAccessDays: newValue))
        }
    }

    var notifyOnComplete: Bool {
        get { terms.notifications.completionAlerts }
        set { terms.notifications.completionAlerts = newValue }
    }

    var photoFrequency: PhotoFrequency {
        get { terms.notifications.photoFrequency }
        set { terms.notifications.photoFrequency = newValue }
    }

    var checkInOut: Bool {
        get { terms.notifications.checkInOut }
        set { terms.notifications.checkInOut = newValue }
    }

    var canEditTasks: Bool {
        get { terms.grants.contains(.editTasks) }
        set { if newValue { terms.grants.insert(.editTasks) } else { terms.grants.remove(.editTasks) } }
    }

    var showHomeAccess: Bool {
        get { terms.grants.contains(.seeHomeDetails) }
        set { if newValue { terms.grants.insert(.seeHomeDetails) } else { terms.grants.remove(.seeHomeDetails) } }
    }

    var inviteURL: URL { URL(string: "https://bouba.app/join/\(inviteCode ?? "")")! }

    var accessSummary: String {
        role == .petSitter ? "\(start.shortDay) – \(end.shortDay)" : "Always"
    }

    var status: AccessStatus {
        isPending ? .pending : terms.accessStatus(on: LocalDate(device: Date()))
    }
}
