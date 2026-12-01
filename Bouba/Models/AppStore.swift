import SwiftUI
import Observation
import PetCareDomain
import PetCareData

/// App state for the screens, backed by a repository. Reads come from the last loaded snapshot;
/// writes update the screen at once and then go to the repository in order. If the repository
/// rejects one, the store reloads so the screen shows what's really stored.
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
    private(set) var currentUserID: UserID

    // MARK: Stored data (the last loaded snapshot, plus optimistic writes)

    private let repository: any CareRepository
    private(set) var users: [UserProfile] = []
    private var profiles: [PetProfile] = []
    private var team: [CareTeamMember] = []
    private var tasks: [CareTask] = []
    private var occurrences: [TaskOccurrence] = []
    private var updates: [PetUpdate] = []
    /// UI placeholders by pet (door code, Wi-Fi, "Other" species). Kept in app memory only,
    /// never in the repository; see `PetUIPlaceholders`.
    private var placeholders: [PetID: PetUIPlaceholders] = [
        SampleData.felix: PetUIPlaceholders(code: "4821", wifiName: "FelixFanClub", wifiPassword: "goodboy2024"),
        SampleData.mochi: PetUIPlaceholders(code: "4821"),
    ]
    /// Loaded pet photos by pet, so views don't decode on every read.
    private var petPhotos: [PetID: UIImage] = [:]
    /// The tail of the write queue; each write waits for the one before it.
    private var lastWrite: Task<Void, Never>?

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
        do {
            // Enough history for the week strip and the task details' recent list.
            let snapshot = try await repository.snapshot(for: currentUserID, at: now,
                                                         occurrencesFrom: now.addingTimeInterval(-60 * 86_400),
                                                         to: now.addingTimeInterval(30 * 86_400))
            apply(snapshot)
        } catch {
            print("⚠️ Couldn't load: \(error)")
        }
    }

    private func apply(_ snapshot: CareSnapshot) {
        users = snapshot.users
        profiles = snapshot.pets
        team = snapshot.team
        tasks = snapshot.tasks
        occurrences = snapshot.occurrences
        updates = snapshot.updates
        petPhotos = Dictionary(uniqueKeysWithValues: profiles.compactMap { profile in
            profile.photo.flatMap { PhotoLibrary.shared.image(for: $0) }.map { (profile.id, $0) }
        })
        if !pets.contains(where: { $0.id == selectedPetID }), let first = pets.first {
            selectedPetID = first.id
        }
    }

    /// Runs writes one after another, in the order they were made.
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

    var currentUser: UserProfile? { users.first { $0.id == currentUserID } }
    var currentUserName: String { currentUser?.displayName ?? "" }
    var isCheckedIn: Bool { checkedInAt != nil }

    /// The pets the current user can see, owned and sat alike.
    var pets: [Pet] {
        profiles.compactMap { profile in
            let viewer = team.first { $0.petID == profile.id && $0.userID == currentUserID }
            guard let viewer, viewer.canView(on: LocalDate(Date(), in: profile.timeZone)) else { return nil }
            return makePet(profile, viewer: viewer)
        }
    }

    private func makePet(_ profile: PetProfile, viewer: CareTeamMember?) -> Pet {
        let routine = tasks
            .filter { $0.petID == profile.id && !$0.isArchived }
            .sorted { $0.routineOrder < $1.routineOrder }
            .map { task in
                RoutineTask(task: task, occurrences: occurrences.filter { $0.taskID == task.id },
                            timeZone: profile.timeZone)
            }
        return Pet(profile: profile, tasks: routine, team: team.filter { $0.petID == profile.id },
                   updates: updates.filter { $0.petID == profile.id }, viewer: viewer,
                   photo: petPhotos[profile.id], placeholders: placeholders[profile.id] ?? PetUIPlaceholders())
    }

    /// The selected pet. Writing it saves the profile and photo.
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

    func member(_ id: MemberID) -> CareTeamMember? { team.first { $0.id == id } }
    func memberName(_ id: MemberID) -> String { member(id)?.name ?? "Someone" }

    /// The pet an invite code points to. Any code joins the sample pet in the prototype.
    var invitedPet: Pet? {
        let member = invitedMember
        return profiles.first { $0.id == member?.petID }.map { makePet($0, viewer: member) }
    }

    private var invitedMember: CareTeamMember? {
        team.first { $0.inviteCode == pendingInviteCode }
            ?? team.first { $0.inviteCode == SampleData.demoInviteCode }
    }

    private static let placeholder = Pet(
        profile: PetProfile(name: "", species: .dog, birthMonth: BirthMonth(year: 2020, month: 1),
                            timeZoneID: TimeZone.current.identifier),
        tasks: [], team: [], updates: [], viewer: nil)

    // MARK: Tasks

    /// A new task for the selected pet, not saved yet.
    func newTask(kind: TaskKind, title: String, hour: Int, minute: Int) -> RoutineTask {
        let pet = self.pet
        return RoutineTask(task: CareTask(petID: pet.id, kind: kind, title: title,
                                          schedule: .daily(at: TimeOfDay(hour: hour, minute: minute))),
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
                                title: "\(me.name) completed \(task.title)",
                                body: "\(pet.name)'s \(task.title.lowercased()) is done.",
                                actor: me.name, actorColor: me.color),
                at: 0)
            hasUnreadNotifications = true
        }
        return slot.id
    }

    /// Adds the quick answer, note and photo to a completion.
    func updateCompletion(_ id: OccurrenceID, option: String?, note: String, image: UIImage?, keepPhoto: PhotoRef?) {
        guard var occurrence = occurrences.first(where: { $0.id == id }), occurrence.completion != nil else { return }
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
        guard let slot = task(taskID)?.slot(on: day), slot.isDone else { return }
        var undone = slot
        undone.completion = nil
        record(undone)
        write { try await $0.undoCompletion(slot.id) }
    }

    private func record(_ occurrence: TaskOccurrence) {
        occurrences.removeAll { $0.id == occurrence.id }
        if !occurrence.isEmpty { occurrences.append(occurrence) }
    }

    func saveTask(_ routineTask: RoutineTask) {
        let task = routineTask.task
        var routine = tasks.filter { $0.petID == task.petID && !$0.isArchived }
            .sorted { $0.routineOrder < $1.routineOrder }
        if let i = routine.firstIndex(where: { $0.id == task.id }) {
            routine[i] = task
        } else {
            // New tasks slot in by time; after that the owner's order wins.
            let minutes = routineTask.minutesOfDay
            let i = routine.firstIndex { ($0.schedule.times.first?.minutesSinceMidnight ?? 0) > minutes } ?? routine.endIndex
            routine.insert(task, at: i)
        }
        // Renumber, saving the edited task and any that moved.
        var changed: [CareTask] = []
        for (order, var t) in routine.enumerated() where t.routineOrder != order || t.id == task.id {
            t.routineOrder = order
            changed.append(t)
        }
        for t in changed {
            tasks.removeAll { $0.id == t.id }
            tasks.append(t)
        }
        write { [changed] repo in for t in changed { try await repo.saveTask(t) } }
    }

    /// Archives the task: it leaves the routine but stays in the record.
    func deleteTask(_ id: TaskID) {
        guard let i = tasks.firstIndex(where: { $0.id == id }) else { return }
        let now = Date()
        tasks[i].archivedAt = now
        write { try await $0.archiveTask(id, at: now) }
    }

    // MARK: Updates

    func postUpdate(text: String, mood: Mood?, images: [UIImage]) {
        post(kind: .post, text: text, mood: mood, photos: images.map { PhotoLibrary.shared.add($0) })
    }

    private func post(kind: PetUpdate.Kind, text: String = "", mood: Mood? = nil, photos: [PhotoRef] = []) {
        guard let me = pet.viewer else { return }
        let update = PetUpdate(petID: pet.id, at: Date(), by: me.id, kind: kind, text: text, mood: mood, photos: photos)
        updates.append(update)
        write { try await $0.post(update) }
        if !me.role.isOwner {
            let count = photos.count
            notifications.insert(
                AppNotification(date: Date(), symbol: "paperplane.fill", color: .pink,
                                title: count > 0 ? "\(me.name) shared \(count) photo\(count == 1 ? "" : "s")" : "\(me.name) shared an update",
                                body: text,
                                actor: me.name,
                                actorColor: me.color,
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

    func savePet(_ pet: Pet) {
        placeholders[pet.id] = pet.placeholders
        var profile = pet.profile
        if let image = pet.photo, image !== petPhotos[pet.id] {
            profile.photo = PhotoLibrary.shared.add(image)
            petPhotos[pet.id] = image
        }
        if let i = profiles.firstIndex(where: { $0.id == profile.id }) {
            profiles[i] = profile
        } else {
            profiles.append(profile)
        }
        write { [profile] in try await $0.savePet(profile) }
    }

    func saveCaretaker(_ caretaker: CareTeamMember) {
        var member = caretaker
        member.name = member.name.trimmingCharacters(in: .whitespaces)
        if member.role == .petSitter {
            // Pet sitters need dates; take the ones the form showed.
            member.accessStart = LocalDate(device: member.start)
            member.accessEnd = LocalDate(device: member.end)
        }
        if let i = team.firstIndex(where: { $0.id == member.id }) {
            team[i] = member
        } else {
            team.append(member)
        }
        write { [member] in try await $0.saveMember(member) }
    }

    func removeCaretaker(_ id: MemberID) {
        team.removeAll { $0.id == id }
        write { try await $0.removeMember(id) }
    }

    /// Creates a pet with the current user as its admin, its starter routine, and anyone invited.
    func addPet(_ profile: PetProfile, photo: UIImage?, routine: [CareTask], invite: CareTeamMember?,
                placeholders: PetUIPlaceholders = PetUIPlaceholders()) {
        guard let user = currentUser else { return }
        self.placeholders[profile.id] = placeholders
        let admin = CareTeamMember(petID: profile.id, userID: user.id, name: user.displayName,
                                   avatar: user.avatar, avatarColor: user.avatarColor, role: .admin)
        // Start in time order; the owner can reorder from there.
        let ordered = routine.enumerated()
            .sorted { ($0.element.schedule.times.first ?? TimeOfDay(hour: 0, minute: 0), $0.offset)
                    < ($1.element.schedule.times.first ?? TimeOfDay(hour: 0, minute: 0), $1.offset) }
            .enumerated()
            .map { order, pair in
                var task = pair.element
                task.petID = profile.id
                task.routineOrder = order
                return task
            }
        var newTeam = [admin]
        if var invite {
            invite.petID = profile.id
            newTeam.append(invite)
        }

        profiles.append(profile)
        team += newTeam
        tasks += ordered
        if let photo {
            savePet(Pet(profile: profile, tasks: [], team: [], updates: [], viewer: admin, photo: photo))
        } else {
            write { try await $0.savePet(profile) }
        }
        write { [newTeam] repo in
            for member in newTeam { try await repo.saveMember(member) }
            for task in ordered { try await repo.saveTask(task) }
        }

        selectedPetID = profile.id
        selectedDate = Date().startOfDay
        newlyAddedPetID = profile.id
    }

    /// Accepts the pending invite. With no accounts yet, joining makes you the person the
    /// invite was for, so you see their pet with their role.
    func joinInvite() {
        if let member = invitedMember, let user = member.userID {
            switchUser(to: user, selecting: member.petID)
        }
        pendingInviteCode = nil
        selectedDate = Date().startOfDay
        hasOnboarded = true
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
