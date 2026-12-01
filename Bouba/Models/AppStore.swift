import SwiftUI
import Observation
import PetCareDomain
import PetCareData

/// App state for the screens, backed by a repository. Reads come from the last loaded snapshot;
/// writes update the screen at once, then go to the repository in order. Each save of a
/// revisioned record is the next revision of what was loaded, so if someone else saved first the
/// repository rejects it, and the store reloads to show what's really stored.
@Observable
@MainActor
final class AppStore {
    /// Pick a day from the week strip. When the slide direction flips, the outgoing day needs one
    /// update with the new direction before it leaves, so the date changes on the next tick.
    func selectDate(_ day: Date) {
        guard !Calendar.current.isDate(day, inSameDayAs: selectedDate) else { return }
        let edge: Edge = day > selectedDate ? .trailing : .leading
        if edge == dateSlideEdge {
            selectedDate = day
        } else {
            dateSlideEdge = edge
            Task { @MainActor in self.selectedDate = day }
        }
    }

    // MARK: UI state

    var hasOnboarded = false
    /// Meet the pet is shown from the root during onboarding, so finishing can swap
    /// to the app underneath and slide the modal down to reveal it.
    var showingMeet = false
    var selectedPetID: PetID
    var selectedDate: Date = Date().startOfDay
    /// Which edge the day's content slides in from: later days come from the right, earlier from the left.
    private(set) var dateSlideEdge: Edge = .trailing
    var notifications: [AppNotification]
    var hasUnreadNotifications = true
    var checkedInAt: Date? = nil
    /// The pet just created, so Activity can welcome it with a celebratory toast once.
    var newlyAddedPetID: PetID?
    /// The code from the invite being joined, so Meet the pet shows the right pet.
    var pendingInviteCode: String?

    /// The signed-in person. There's no sign-in yet, so it's a sample user; the Me screen's
    /// debug control switches between them.
    private(set) var currentUserID: UserID {
        didSet { rebuild() }
    }

    /// The pets the current user can see, owned and sat alike, built once per change.
    private(set) var pets: [Pet] = []

    // MARK: Stored data

    private let repository: any CareRepository
    /// The last loaded snapshot plus this device's writes. Views read `pets`, rebuilt on change.
    @ObservationIgnored private var data = CareSnapshot() {
        didSet { rebuild() }
    }
    /// UI placeholders by pet (door code, Wi-Fi, "Other" species). Kept in app memory only,
    /// never in the repository; see `PetUIPlaceholders`.
    @ObservationIgnored private var placeholders: [PetID: PetUIPlaceholders] = [
        SampleData.felix: PetUIPlaceholders(code: "4821", wifiName: "FelixFanClub", wifiPassword: "goodboy2024"),
        SampleData.mochi: PetUIPlaceholders(code: "4821"),
    ]
    /// Loaded pet photos by pet, so views don't decode on every read.
    @ObservationIgnored private var petPhotos: [PetID: UIImage] = [:]
    /// The tail of the write queue; each write waits for the one before it.
    @ObservationIgnored private var lastWrite: Task<Void, Never>?

    init(repository: any CareRepository = InMemoryRepository(SampleData.snapshot()),
         user: UserID = SampleData.brian) {
        self.repository = repository
        currentUserID = user
        selectedPetID = SampleData.felix
        notifications = AppStore.makeNotifications()
    }

    /// Loads everything the current user can see.
    func load() async {
        let now = Date()
        let today = LocalDate(device: now)
        do {
            // Enough history for the week strip and the task details' recent list.
            let snapshot = try await repository.snapshot(for: currentUserID, at: now,
                                                         occurrencesFrom: today.adding(days: -60),
                                                         to: today.adding(days: 30))
            petPhotos = Dictionary(uniqueKeysWithValues: snapshot.pets.compactMap { profile in
                profile.photo.flatMap { PhotoLibrary.shared.image(for: $0) }.map { (profile.id, $0) }
            })
            data = snapshot
            if !pets.contains(where: { $0.id == selectedPetID }), let first = pets.first {
                selectedPetID = first.id
            }
        } catch {
            print("⚠️ Couldn't load: \(error)")
        }
    }

    /// Runs writes one after another, in the order they were made. A rejected write reloads.
    private func write(_ operation: @escaping @Sendable (any CareRepository) async throws -> Void) {
        let previous = lastWrite
        let repository = self.repository
        lastWrite = Task {
            await previous?.value
            do {
                try await operation(repository)
            } catch {
                print("⚠️ Write failed, reloading: \(error)")
                await self.load()
            }
        }
    }

    // MARK: Derived

    var currentUser: UserProfile? { data.users.first { $0.id == currentUserID } }
    var currentUserName: String { currentUser?.displayName ?? "" }
    var isCheckedIn: Bool { checkedInAt != nil }

    private func rebuild() {
        let occurrencesByTask = Dictionary(grouping: data.occurrences, by: \.taskID)
        pets = data.pets.compactMap { profile in
            let viewer = data.team.first { $0.petID == profile.id && $0.userID == currentUserID }
            guard let viewer, viewer.terms.canView(on: LocalDate(Date(), in: profile.timeZone)) else { return nil }
            return makePet(profile, viewer: viewer, occurrencesByTask: occurrencesByTask)
        }
    }

    private func makePet(_ profile: PetProfile, viewer: CareTeamMember,
                         occurrencesByTask: [TaskID: [TaskOccurrence]]) -> Pet {
        let routine = data.tasks
            .filter { $0.petID == profile.id && !$0.isArchived }
            .sorted { $0.routineOrder < $1.routineOrder }
            .map { RoutineTask(task: $0, occurrences: occurrencesByTask[$0.id] ?? [], timeZone: profile.timeZone) }
        let team = data.team.filter { $0.petID == profile.id }
        let teammates = team.map { member in Teammate(member: member, profile: data.users.first { $0.id == member.userID }) }
            + data.invitations.filter { $0.petID == profile.id && $0.isOpen }.map(Teammate.init(invitation:))
        return Pet(profile: profile,
                   notes: data.notes.filter { $0.petID == profile.id }.sorted { $0.sortOrder < $1.sortOrder },
                   contacts: data.contacts.filter { $0.petID == profile.id }.sorted { $0.sortOrder < $1.sortOrder },
                   tasks: routine, team: team, teammates: teammates,
                   updates: data.updates.filter { $0.petID == profile.id }, viewer: viewer,
                   photo: petPhotos[profile.id], placeholders: placeholders[profile.id] ?? PetUIPlaceholders())
    }

    /// The selected pet. Writing it saves the profile, photo and notes.
    var pet: Pet {
        get { pets.first { $0.id == selectedPetID } ?? pets.first ?? Self.placeholder }
        set { savePet(newValue) }
    }

    /// The current user's role for the selected pet decides what the screens offer.
    var role: Role? { pet.viewer?.role }
    /// Owner (admin or co-owner) of the selected pet: sees the owner's screens.
    var isOwner: Bool { role?.isOwner ?? false }
    /// Owns at least one pet.
    var ownsAnyPet: Bool { pets.contains { $0.viewer?.role.isOwner == true } }

    func pet(_ id: PetID) -> Pet? { pets.first { $0.id == id } }

    func task(_ id: TaskID) -> RoutineTask? {
        pet.tasks.first { $0.id == id }
    }

    /// The profile of whoever a team member is.
    private func person(_ id: MemberID) -> UserProfile? {
        guard let member = data.team.first(where: { $0.id == id }) else { return nil }
        return data.users.first { $0.id == member.userID }
    }

    func memberName(_ id: MemberID) -> String { person(id)?.displayName ?? "Someone" }
    func memberColor(_ id: MemberID) -> Color { person(id)?.avatarColor.color ?? .purple }
    func memberPhoto(_ id: MemberID) -> String? { person(id)?.avatar?.assetName }

    /// The pet Meet the pet shows while joining: the pending invite's pet, else the demo pet.
    var invitedPet: Pet? {
        let invitePet = data.invitations.first { $0.code == pendingInviteCode?.uppercased() }?.petID
        return pets.first { $0.id == (invitePet ?? SampleData.felix) }
    }

    private static let placeholder = Pet(
        profile: PetProfile(name: "", species: .dog, birthMonth: BirthMonth(year: 2020, month: 1),
                            timeZoneID: TimeZone.current.identifier),
        tasks: [], team: [], updates: [], viewer: nil)

    // MARK: Saving

    /// Stores `record` locally as the next revision of what's held for it, and returns that
    /// revision to send to the repository.
    private func revise<T: Identifiable & Revisioned>(_ record: T, in list: inout [T]) -> T {
        var base = record
        if let stored = list.first(where: { $0.id == record.id }) { base.revision = stored.revision }
        let next = base.revised(at: Date())
        if let i = list.firstIndex(where: { $0.id == next.id }) { list[i] = next } else { list.append(next) }
        return next
    }

    /// Whether two revisions of a record hold the same content.
    private func sameContent<T: Revisioned & Equatable>(_ a: T, _ b: T) -> Bool {
        var a = a, b = b
        a.revision = 0; b.revision = 0
        a.updatedAt = nil; b.updatedAt = nil
        return a == b
    }

    // MARK: Tasks

    /// A new task for the selected pet, not saved yet.
    func newTask(kind: TaskKind, title: String, hour: Int, minute: Int) -> RoutineTask {
        let pet = self.pet
        return RoutineTask(task: CareTask(petID: pet.id, kind: kind, title: title,
                                          schedules: [.weekly(at: TimeOfDay(hour: hour, minute: minute))]),
                           occurrences: [], timeZone: pet.profile.timeZone)
    }

    /// Marks a task done for the selected day. Returns the completed occurrence's id.
    @discardableResult
    func complete(_ taskID: TaskID) -> OccurrenceID? {
        guard let task = task(taskID), let slot = task.slot(on: selectedDate), !slot.isDone,
              let me = pet.viewer else { return nil }
        let isToday = Calendar.current.isDateInToday(selectedDate)
        let completion = TaskOccurrence.Completion(by: me.id, at: isToday ? Date() : slot.due)
        var done = slot
        done.completion = completion
        record(done)
        write { try await $0.complete(slot.id, with: completion) }

        if !me.role.isOwner {
            notifications.insert(
                AppNotification(date: Date(), symbol: task.kind.symbol, color: task.kind.color,
                                title: "\(currentUserName) completed \(task.title)",
                                body: "\(pet.name)'s \(task.title.lowercased()) is done.",
                                actor: currentUserName, actorColor: currentUser?.avatarColor.color ?? .purple),
                at: 0)
            hasUnreadNotifications = true
        }
        return slot.id
    }

    /// Adds the quick answer, note and photo to a completion.
    func updateCompletion(_ id: OccurrenceID, option: QuickAnswer?, note: String, image: UIImage?, keepPhoto: PhotoRef?) {
        guard var occurrence = data.occurrences.first(where: { $0.id == id }), occurrence.completion != nil else { return }
        let library = PhotoLibrary.shared
        let isNewImage = image != nil && image !== keepPhoto.flatMap { library.image(for: $0) }
        let photo = isNewImage ? image.map { library.add($0) } : keepPhoto
        occurrence.completion?.quickAnswer = option
        occurrence.completion?.note = note
        occurrence.completion?.photo = photo
        record(occurrence)
        write { try await $0.updateCompletionDetails(id, quickAnswer: option, note: note, photo: photo) }
    }

    func undoCompletion(taskID: TaskID, on day: Date) {
        guard let done = task(taskID)?.slots(on: day).last(where: \.isDone) else { return }
        var undone = done
        undone.completion = nil
        record(undone)
        write { try await $0.undoCompletion(done.id) }
    }

    private func record(_ occurrence: TaskOccurrence) {
        data.occurrences.removeAll { $0.id == occurrence.id }
        if !occurrence.isEmpty { data.occurrences.append(occurrence) }
    }

    func saveTask(_ routineTask: RoutineTask) {
        let task = routineTask.task
        var routine = data.tasks.filter { $0.petID == task.petID && !$0.isArchived }
            .sorted { $0.routineOrder < $1.routineOrder }
        if let i = routine.firstIndex(where: { $0.id == task.id }) {
            routine[i] = task
        } else {
            // New tasks slot in by time; after that the owner's order wins.
            let minutes = routineTask.minutesOfDay
            let i = routine.firstIndex { ($0.firstTime?.minutesSinceMidnight ?? 0) > minutes } ?? routine.endIndex
            routine.insert(task, at: i)
        }
        // Renumber, saving the edited task and any that moved.
        var changed: [CareTask] = []
        for (order, var t) in routine.enumerated() where t.routineOrder != order || t.id == task.id {
            t.routineOrder = order
            changed.append(revise(t, in: &data.tasks))
        }
        write { [changed] repo in for t in changed { try await repo.saveTask(t) } }
    }

    /// Archives the task: it leaves the routine but stays in the record.
    func deleteTask(_ id: TaskID) {
        guard let i = data.tasks.firstIndex(where: { $0.id == id }) else { return }
        let now = Date()
        var archived = data.tasks[i].revised(at: now)
        archived.archivedAt = now
        data.tasks[i] = archived
        write { try await $0.archiveTask(id, at: now) }
    }

    // MARK: Updates

    func postUpdate(text: String, mood: Mood?, images: [UIImage]) {
        post(kind: .post, text: text, mood: mood, photos: images.map { PhotoLibrary.shared.add($0) })
    }

    private func post(kind: PetUpdate.Kind, text: String = "", mood: Mood? = nil, photos: [PhotoRef] = []) {
        guard let me = pet.viewer else { return }
        let update = PetUpdate(petID: pet.id, at: Date(), by: me.id, kind: kind, text: text, mood: mood, photos: photos)
        data.updates.insert(update, at: 0)
        write { try await $0.post(update) }
        if !me.role.isOwner {
            let count = photos.count
            notifications.insert(
                AppNotification(date: Date(), symbol: "paperplane.fill", color: .pink,
                                title: count > 0 ? "\(currentUserName) shared \(count) photo\(count == 1 ? "" : "s")" : "\(currentUserName) shared an update",
                                body: text,
                                actor: currentUserName,
                                actorColor: currentUser?.avatarColor.color ?? .purple,
                                mood: mood,
                                photos: photos),
                at: 0)
            hasUnreadNotifications = true
        }
    }

    func toggleCheckIn() {
        if checkedInAt == nil {
            checkedInAt = Date()
            post(kind: .arrived)
        } else {
            checkedInAt = nil
            post(kind: .left)
        }
    }

    // MARK: Pets and team

    /// Saves what changed in an edited pet: the profile (and photo) if it changed, and each
    /// added, changed or removed note on its own.
    func savePet(_ pet: Pet) {
        placeholders[pet.id] = pet.placeholders
        var profile = pet.profile
        if let image = pet.photo, image !== petPhotos[pet.id] {
            profile.photo = PhotoLibrary.shared.add(image)
            petPhotos[pet.id] = image
        }
        if let stored = data.pets.first(where: { $0.id == profile.id }), !sameContent(stored, profile) {
            let next = revise(profile, in: &data.pets)
            write { try await $0.savePet(next) }
        }

        let storedNotes = data.notes.filter { $0.petID == pet.id }
        for (order, var note) in pet.notes.enumerated() {
            note.sortOrder = order
            if let old = storedNotes.first(where: { $0.id == note.id }), sameContent(old, note) { continue }
            let next = revise(note, in: &data.notes)
            write { try await $0.saveNote(next) }
        }
        for removed in storedNotes where !pet.notes.contains(where: { $0.id == removed.id }) {
            data.notes.removeAll { $0.id == removed.id }
            write { try await $0.deleteNote(removed.id) }
        }
        // Placeholder edits show even when nothing stored changed.
        rebuild()
    }

    /// Saves a member's terms, or an invitation's name and terms.
    func saveCaretaker(_ caretaker: Teammate) {
        switch caretaker.record {
        case .member(var member):
            member.terms = caretaker.terms
            let next = revise(member, in: &data.team)
            write { try await $0.saveMember(next) }
        case .invitation(var invite):
            invite.name = caretaker.name.trimmingCharacters(in: .whitespaces)
            invite.avatarColor = caretaker.avatarColor
            invite.terms = caretaker.terms
            invite.invitedBy = invite.invitedBy ?? pet(invite.petID)?.viewer?.id
            let next = revise(invite, in: &data.invitations)
            write { try await $0.saveInvitation(next) }
        }
    }

    /// Removes a member, or revokes an invitation.
    func removeCaretaker(_ id: Teammate.ID) {
        switch id {
        case .member(let memberID):
            data.team.removeAll { $0.id == memberID }
            write { try await $0.removeMember(memberID) }
        case .invitation(let inviteID):
            guard var invite = data.invitations.first(where: { $0.id == inviteID }) else { return }
            invite.revokedAt = Date()
            let next = revise(invite, in: &data.invitations)
            write { try await $0.saveInvitation(next) }
        }
    }

    /// Creates a pet with the current user as its admin, its starter routine, an owner contact,
    /// and anyone invited.
    func addPet(_ profile: PetProfile, photo: UIImage?, routine: [CareTask], invite: Teammate?,
                placeholders: PetUIPlaceholders = PetUIPlaceholders()) {
        guard let user = currentUser else { return }
        self.placeholders[profile.id] = placeholders
        var profile = profile
        if let photo {
            profile.photo = PhotoLibrary.shared.add(photo)
            petPhotos[profile.id] = photo
        }
        let now = Date()
        let pet = profile.revised(at: now)
        let admin = CareTeamMember(petID: profile.id, userID: user.id, terms: MembershipTerms(role: .admin), joinedAt: now)
            .revised(at: now)
        let contact = EmergencyContact(petID: profile.id, name: user.displayName, relation: "Owner", phone: user.phone)
            .revised(at: now)
        // Start in time order; the owner can reorder from there.
        let midnight = TimeOfDay(hour: 0, minute: 0)
        let tasks = routine.enumerated()
            .sorted { ($0.element.firstTime ?? midnight, $0.offset) < ($1.element.firstTime ?? midnight, $1.offset) }
            .enumerated()
            .map { order, pair in
                var task = pair.element
                task.petID = profile.id
                task.routineOrder = order
                return task.revised(at: now)
            }
        var invitation: Invitation?
        if let invite, case .invitation(var record) = invite.record {
            record.petID = profile.id
            record.name = invite.name.trimmingCharacters(in: .whitespaces)
            record.terms = invite.terms
            record.invitedBy = admin.id
            invitation = record.revised(at: now)
        }

        var snapshot = data
        snapshot.pets.append(pet)
        snapshot.team.append(admin)
        snapshot.contacts.append(contact)
        snapshot.tasks += tasks
        if let invitation { snapshot.invitations.append(invitation) }
        data = snapshot
        write { [invitation] repo in
            try await repo.savePet(pet)
            try await repo.saveMember(admin)
            try await repo.saveContact(contact)
            for task in tasks { try await repo.saveTask(task) }
            if let invitation { try await repo.saveInvitation(invitation) }
        }

        selectedPetID = profile.id
        selectedDate = Date().startOfDay
        newlyAddedPetID = profile.id
    }

    /// Accepts the pending invite. In the demo, the demo code (already used by Andrew) and any
    /// unknown code sign in as Andrew; an open invite's code joins the current user to its pet.
    func joinInvite() {
        let code = pendingInviteCode?.uppercased()
        pendingInviteCode = nil
        selectedDate = Date().startOfDay
        hasOnboarded = true
        guard let code, let invite = data.invitations.first(where: { $0.code == code && $0.isOpen }) else {
            switchUser(to: SampleData.andrew, selecting: SampleData.felix)
            return
        }
        let user = currentUserID
        selectedPetID = invite.petID
        write { _ = try await $0.acceptInvitation(code: code, by: user, at: Date()) }
        Task {
            await lastWrite?.value
            await load()
        }
    }

    func startAsOwner() {
        switchUser(to: SampleData.brian)
        selectedDate = Date().startOfDay
        hasOnboarded = true
    }

    func signOut() {
        switchUser(to: SampleData.brian)
        hasOnboarded = false
    }

    /// Debug: become another sample user. Their pets and roles load from the repository.
    func switchUser(to user: UserID, selecting petID: PetID? = nil) {
        guard user != currentUserID || petID != nil else { return }
        currentUserID = user
        if let petID { selectedPetID = petID }
        if !pets.contains(where: { $0.id == selectedPetID }), let first = pets.first {
            selectedPetID = first.id
        }
        Task {
            await lastWrite?.value
            await load()
        }
    }
}

// MARK: - Sample notifications

extension AppStore {
    static func makeNotifications() -> [AppNotification] {
        let now = Date()
        return [
            AppNotification(date: now.adding(minutes: -35), symbol: "fork.knife", color: .petOrange,
                            title: "Andrew completed Breakfast", body: "Felix ate it all.", actor: "Andrew", actorColor: .purple),
            AppNotification(date: now.adding(minutes: -60 * 18), symbol: "paperplane.fill", color: .pink,
                            title: "Andrew shared 2 photos", body: "Felix made a new best friend at the dog run!", actor: "Andrew", actorColor: .purple,
                            mood: .playful, photos: [.sample(0), .sample(1)]),
            AppNotification(date: now.adding(minutes: -60 * 26), symbol: "person.badge.plus", color: .blue,
                            title: "Andrew joined Felix's care team", body: "Access through \(Date().adding(days: 3).shortDay).", actor: "Andrew", actorColor: .purple),
        ]
    }
}
