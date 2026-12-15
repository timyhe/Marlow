import SwiftUI
import Observation
import WidgetKit

/// App state, backed by Supabase. Everything shown is what the database returned on the last
/// load; a change anyone makes to a pet you can see reloads it. Your own changes show at once and
/// are put back if the database refuses them.
@MainActor
@Observable
final class AppStore {
    private let backend = Backend.shared

    // MARK: Session

    enum Phase {
        /// Finding out whether a session is stored, and loading it.
        case launching
        case signedOut
        case signedIn
    }

    private(set) var phase: Phase = .launching
    /// The signed-in account's number, E.164.
    private(set) var accountPhone: String?
    /// Set when the first load after signing in failed, so the app can offer to retry.
    private(set) var loadError: String?
    /// The load at launch failed for want of a connection. The app opens anyway, as a skeleton under the
    /// offline toast, and fills in once a retry gets through.
    private(set) var offlineAtLaunch = false

    // MARK: Data

    private(set) var pets: [Pet] = []
    private(set) var relations: [PetRelation] = []
    private(set) var people: [PersonID: Person] = [:]
    private(set) var tasks: [CareTask] = []
    private(set) var occurrences: [OccurrenceID: TaskOccurrence] = [:]
    private(set) var invites: [Invite] = []
    /// How to get in, for the pets whose details you may see.
    private(set) var homes: [PetID: HomeAccess] = [:]
    /// What caretakers shared about your pets lately, oldest first.
    private(set) var updates: [PetUpdate] = []
    private var myID: PersonID?
    private(set) var hasLoaded = false

    // MARK: Screens

    /// False while someone without a pet is still signing up. The app opens once it's set, so
    /// finishing onboarding can slide it away to reveal the app underneath.
    var finishedOnboarding = false
    /// A pet just joined, to meet from the root during onboarding.
    var meetPetID: PetID?
    /// The pet just created, so Activity can welcome it with a celebratory toast once.
    var newlyAddedPetID: PetID?
    /// A sentence to show when something didn't save.
    var alertMessage: String?
    /// Counts sign-ins and sign-outs this session, so the root shows the toast once each time. Zero hides it.
    var accountToast = 0
    /// What the toast says: "Signed in" or "Signed out".
    var accountToastKind: AccountToastKind = .signedIn
    /// Counts updates posted this session, so "Update sent" shows once each time. Zero hides it.
    var updateSentToast = 0

    /// Light, dark or follow the system; set on the Me tab. Saved, so it survives relaunch.
    var appearance: AppAppearance = AppAppearance(rawValue: UserDefaults.standard.string(forKey: AppAppearance.storageKey) ?? "") ?? .system {
        didSet { UserDefaults.standard.set(appearance.rawValue, forKey: AppAppearance.storageKey) }
    }
    /// Grid or list for the Activity page's tasks; set on the Me tab. Saved, so it survives relaunch.
    var activityLayout: ActivityLayout = ActivityLayout(rawValue: UserDefaults.standard.string(forKey: ActivityLayout.storageKey) ?? "") ?? .grid {
        didSet { UserDefaults.standard.set(activityLayout.rawValue, forKey: ActivityLayout.storageKey) }
    }
    /// The pets drawer, slid out from under the app on the left.
    var showingPetDrawer = false
    /// The main tab bar's selection: 0 Activity, 1 the pet's profile, 2 Me.
    var selectedTab = 0
    /// Bumped when the current tab is tapped again; that tab's page scrolls back to the top.
    var tabReselect: (tab: Int, count: Int) = (0, 0)
    /// True while Activity's date pill is open as a calendar, so the tab bar can dim along with the page.
    var activityCalendarOpen = false

    // MARK: Debug

    var showingDebugPanel = false
    /// Activity's glass header (avatar, date pill with calendar) instead of the original one with the
    /// pet's name and the week strip. Flipped from the debug panel; kept across launches.
    var useNewActivityHeader = UserDefaults.standard.object(forKey: "debug.newActivityHeader") as? Bool ?? true {
        didSet { UserDefaults.standard.set(useNewActivityHeader, forKey: "debug.newActivityHeader") }
    }
    /// The orange button beside the tab bar, for owners to add a task.
    var showTabActionButton = UserDefaults.standard.object(forKey: "debug.tabActionButton") as? Bool ?? true {
        didSet { UserDefaults.standard.set(showTabActionButton, forKey: "debug.tabActionButton") }
    }

    var selectedPetID: PetID? {
        didSet { UserDefaults.standard.set(selectedPetID?.description, forKey: Self.selectedPetKey) }
    }
    private static let selectedPetKey = "selectedPetID"

    var selectedDate: Date = Date().startOfDay
    /// Which edge the day's content slides in from: later days come from the right, earlier from the left.
    private(set) var dateSlideEdge: Edge = .trailing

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

    init() {
        selectedPetID = UserDefaults.standard.string(forKey: Self.selectedPetKey).flatMap(PetID.init(uuidString:))
        Task { await followAccount() }
        Task { await limitLaunchWait() }
    }

    // MARK: Derived

    var isSignedIn: Bool { phase == .signedIn }

    /// You. Nil only before the first load, or if your row couldn't be read.
    var me: Person? { person(myID) }

    var myName: String { me?.name ?? "" }

    /// The selected pet. The app is only shown while there's at least one.
    var pet: Pet {
        pets.first { $0.id == selectedPetID } ?? pets.first ?? Self.placeholderPet
    }

    /// Stands in for a pet during the moment a removed pet's screen is going away.
    private static let placeholderPet = Pet(
        id: PetID(), name: "", species: .other, breed: "", bornOn: LocalDate(year: 2020, month: 1, day: 1),
        size: .medium, timeZone: TimeZone.current.identifier, photoPath: nil, mustNotEat: [], medical: "",
        notes: [], vetClinic: "", vetPhone: "", vetAddress: "", createdAt: Date())

    /// The selected day, as a day for the selected pet.
    var day: LocalDate { Pet.day(for: selectedDate) }

    func relation(_ person: PersonID?, on pet: PetID) -> PetRelation? {
        guard let person else { return nil }
        return relations.first { $0.petID == pet && $0.personID == person }
    }

    func isOwner(of pet: PetID) -> Bool {
        guard let rel = relation(me?.id, on: pet) else { return false }
        return rel.role == .owner && rel.isJoined
    }

    /// Whether you can change a pet's routine: owners, and sitters they let.
    func canEditTasks(of pet: PetID) -> Bool {
        isOwner(of: pet) || relation(me?.id, on: pet)?.canEditTasks == true
    }

    /// True when you looked after a pet for certain dates and they're over.
    var hasEndedStay: Bool {
        let today = LocalDate(Date(), in: .current)
        return relations.contains { r in
            r.personID == myID && r.isJoined && r.hasEnded(on: today) && !pets.contains { $0.id == r.petID }
        }
    }

    /// Whether you own the selected pet.
    var isOwner: Bool { isOwner(of: pet.id) }

    func person(_ id: PersonID?) -> Person? { id.flatMap { people[$0] } }

    /// Who's on the pet's team: owners, then sitters, then invites, oldest first in each.
    func team(of pet: PetID) -> [Member] {
        relations
            .filter { $0.petID == pet }
            .compactMap { rel in people[rel.personID].map { Member(relation: rel, person: $0) } }
            .sorted { a, b in
                func rank(_ m: Member) -> Int { !m.isJoined ? 2 : (m.role == .owner ? 0 : 1) }
                return (rank(a), a.relation.createdAt) < (rank(b), b.relation.createdAt)
            }
    }

    /// The pet's first owner, for "Brian's Goldendoodle".
    func ownerName(of pet: PetID) -> String? {
        team(of: pet).first { $0.role == .owner && $0.isJoined }?.person.displayName
    }

    /// The pet's routine on a day, by due time.
    func routine(of pet: Pet, on day: LocalDate) -> [CareTask] {
        tasks.filter { $0.petID == pet.id }.routine(on: day, in: pet.zone)
    }

    func task(_ id: TaskID) -> CareTask? { tasks.first { $0.id == id } }

    func occurrence(_ task: TaskID, on day: LocalDate) -> TaskOccurrence? {
        occurrences[OccurrenceID(taskID: task, day: day)]
    }

    /// The task's completions, newest first.
    func completions(of task: TaskID) -> [TaskOccurrence] {
        occurrences.values.filter { $0.taskID == task && $0.completedBy != nil }.sorted { $0.day > $1.day }
    }

    /// Whether you can undo a completion: the person who did it, or an owner.
    func canUndo(_ occurrence: TaskOccurrence, petID: PetID) -> Bool {
        occurrence.completedBy == me?.id || isOwner(of: petID)
    }

    /// The task is late: more than 30 minutes past due and not done.
    func isLate(_ task: CareTask, on day: LocalDate, of pet: Pet) -> Bool {
        guard occurrence(task.id, on: day)?.completedBy == nil else { return false }
        return task.due(on: day, in: pet.zone).adding(minutes: 30) < Date()
    }

    func isFuture(_ day: LocalDate, for pet: Pet) -> Bool { day > pet.today }

    // MARK: Signing in

    private var changesTask: Task<Void, Never>?

    private func followAccount() async {
        #if DEBUG
        // UI tests (MarlowUITests) start some runs signed out, for the welcome and sign-in screens.
        if ProcessInfo.processInfo.arguments.contains("-uiTestSignedOut") { await backend.signOut() }
        #endif
        for await phone in backend.accountChanges() {
            if let phone {
                guard phone != accountPhone else { continue }   // a token refresh
                accountPhone = phone
                startFollowingChanges()
                let launching = phase == .launching
                await reload()
                if launching {
                    // A stored session: open where they left off. Offline, there's nothing to know that
                    // from yet, so the first load that gets through decides.
                    if hasLoaded {
                        finishedOnboarding = canSkipOnboarding
                    } else if loadError != nil, lastLoadWasOffline {
                        openOffline()
                    }
                }
                phase = .signedIn
            } else {
                signedOut()
            }
        }
    }

    func sendCode(to phone: PhoneNumber) async throws {
        try await self.backend.sendCode(to: phone)
    }

    /// Signs in. Returns once your pets and invites are loaded.
    func verify(_ phone: PhoneNumber, code: String) async throws {
        try await self.backend.verify(phone, code: code)
        // The session arrives on the account stream; wait for its first load.
        while !(isSignedIn && (hasLoaded || loadError != nil)) {
            try await Task.sleep(for: .milliseconds(50))
        }
        if !hasLoaded { throw BackendError(code: "offline") }
    }

    /// Texts a code to a new number, to confirm with `confirmPhoneChange`.
    func requestPhoneChange(to phone: PhoneNumber) async throws {
        try await backend.requestPhoneChange(to: phone)
    }

    func confirmPhoneChange(to phone: PhoneNumber, code: String) async throws {
        try await backend.confirmPhoneChange(to: phone, code: code)
        await reload()
    }

    /// Someone signing back in with a name and pets can skip onboarding and go straight to their pets.
    var canSkipOnboarding: Bool { !pets.isEmpty && !myName.isEmpty }

    /// `announce` shows "Signed out" on the sign-in screen, for signing out on purpose; changing the number
    /// mid-onboarding or deleting the account don't.
    func signOut(announce: Bool = false) async {
        await backend.signOut()
        signedOut()
        if announce {
            accountToastKind = .signedOut
            accountToast += 1
        } else {
            // A sign-in toast that never finished (Activity left mid-toast) would otherwise show again here.
            accountToast = 0
        }
    }

    /// Shows "Signed in", for someone returning straight to their pets.
    func announceSignIn() {
        accountToastKind = .signedIn
        accountToast += 1
    }

    private func signedOut() {
        changesTask?.cancel()
        changesTask = nil
        accountPhone = nil
        pets = []; relations = []; people = [:]; tasks = []; occurrences = [:]; invites = []
        homes = [:]; updates = []; myID = nil
        refreshWidget()
        hasLoaded = false
        loadError = nil
        offlineAtLaunch = false
        backoffTask?.cancel()
        backoffTask = nil
        finishedOnboarding = false
        meetPetID = nil
        newlyAddedPetID = nil
        selectedDate = Date().startOfDay
        selectedTab = 0
        showingPetDrawer = false
        activityCalendarOpen = false
        phase = .signedOut
    }

    // MARK: Loading

    private var isReloading = false
    private var reloadAgain = false
    /// Writes waiting on the database. A load that finishes meanwhile is set aside, since it may
    /// not include them yet; the last write to finish loads again.
    private var pendingWrites = 0
    /// The longest launch waits on the network before opening to the skeleton. The load keeps going
    /// behind it and fills the app in if it gets through.
    private static let launchBudget: Duration = .seconds(2)
    /// Tries behind the skeleton back off: 2s, 4s, 8s, 16s, then every 30s, each give or take a fifth so
    /// many phones coming back at once don't all hit the server together.
    private static let retryFirstDelay = 2.0
    private static let retryMaxDelay = 30.0
    private var backoffTask: Task<Void, Never>?

    /// Whether the last load failed, and whether for want of a connection.
    private var lastLoadFailed = false
    private var lastLoadWasOffline = false

    private func startFollowingChanges() {
        changesTask?.cancel()
        changesTask = Task { [weak self] in
            guard let stream = self?.backend.changes() else { return }
            for await _ in stream {
                // A burst of changes (one write touches several rows) loads once.
                try? await Task.sleep(for: .milliseconds(250))
                await self?.reload()
            }
        }
    }

    /// Loads everything again. Calls made while a load is running fold into one more load.
    func reload() async {
        guard accountPhone != nil else { return }
        reloadAgain = true
        guard !isReloading else { return }
        isReloading = true
        defer { isReloading = false }
        while reloadAgain {
            reloadAgain = false
            do {
                let since = LocalDate(Date().adding(days: -60), in: .current)
                #if DEBUG
                // UI tests (and checking the offline launch by hand) fake a phone with no connection.
                if ProcessInfo.processInfo.arguments.contains("-uiTestOffline") { throw BackendError(code: "offline") }
                #endif
                let snapshot = try await self.backend.snapshot(occurrencesSince: since)
                guard accountPhone != nil else { return }
                if pendingWrites == 0 { apply(snapshot) }
                loadError = nil
                lastLoadFailed = false
                if offlineAtLaunch, hasLoaded {
                    finishedOnboarding = canSkipOnboarding
                    offlineAtLaunch = false
                }
            } catch {
                lastLoadFailed = true
                lastLoadWasOffline = (error as? BackendError)?.code == "offline"
                if !hasLoaded, !offlineAtLaunch { loadError = error.localizedDescription }
            }
        }
    }

    /// Launch never holds the launch screen long for the network. With no network at all it opens to the
    /// skeleton at once, since waiting can't help; on a connection that's there but not working, it gives
    /// the first load `launchBudget`. Only for a stored session: signed out, there's nothing to load.
    private func limitLaunchWait() async {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-uiTestSignedOut") { return }
        #endif
        let clock = ContinuousClock()
        let start = clock.now
        // The first path arrives within a moment of starting.
        while !Connectivity.shared.hasPath, clock.now - start < .milliseconds(300) {
            try? await Task.sleep(for: .milliseconds(20))
        }
        if Connectivity.shared.hasPath, !Connectivity.shared.isOnline {
            openOffline()
            return
        }
        try? await Task.sleep(until: start + Self.launchBudget)
        openOffline()
    }

    /// Opens to the skeleton under the offline toast, if still launching with a stored session, and keeps
    /// trying behind it.
    private func openOffline() {
        guard phase == .launching || offlineAtLaunch, backend.isSignedIn else { return }
        offlineAtLaunch = true
        loadError = nil
        phase = .signedIn
        startBackoff()
    }

    /// Tries again and again while the app is open offline, further apart each time. With no network at all
    /// it skips the try: the offline toast tries the moment the network comes back.
    private func startBackoff() {
        guard backoffTask == nil else { return }
        backoffTask = Task { [weak self] in
            var delay = Self.retryFirstDelay
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(delay * Double.random(in: 0.8...1.2)))
                guard let self, !Task.isCancelled, self.offlineAtLaunch else { break }
                if Connectivity.shared.isOnline { await self.reload() }
                delay = min(delay * 2, Self.retryMaxDelay)
            }
            self?.backoffTask = nil
        }
    }

    /// Back in front: catch up on anything missed, and listen again if the connection dropped.
    func becameActive() {
        guard isSignedIn else { return }
        startFollowingChanges()
        Task { await reload() }
    }

    func retryLoad() {
        loadError = nil
        Task { await reload() }
    }

    /// The offline toast's Retry: listen again and load. Returns once the load is done; true if it got through.
    func retryConnection() async -> Bool {
        guard isSignedIn else { return false }
        loadError = nil
        startFollowingChanges()
        await reload()
        return hasLoaded && loadError == nil && !offlineAtLaunch && !lastLoadFailed
    }

    private func apply(_ s: Backend.Snapshot) {
        pets = s.pets
        relations = s.relations
        people = Dictionary(s.people.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
        tasks = s.tasks
        occurrences = Dictionary(s.occurrences.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
        invites = s.invites
        homes = Dictionary(s.homes.map { ($0.petID, $0) }, uniquingKeysWith: { a, _ in a })
        updates = s.updates
        // Kept when no number matches, which happens for a moment while yours is changing.
        myID = s.people.first { $0.phone?.e164 == accountPhone }?.id ?? myID
        hasLoaded = true
        if !pets.contains(where: { $0.id == selectedPetID }) { selectedPetID = pets.first?.id }
        if pets.isEmpty { finishedOnboarding = false }
        refreshWidget(tasks: s.tasks, occurrences: s.occurrences)
    }

    /// What the widget last showed, so it reloads only when tasks or completions changed.
    private var widgetFingerprint: Int?

    /// Asks the widget to show what's new. Free while the app is in front.
    private func refreshWidget(tasks: [CareTask]? = nil, occurrences: [TaskOccurrence]? = nil) {
        var hasher = Hasher()
        hasher.combine(tasks)
        hasher.combine(occurrences.map(Set.init))
        let fingerprint = hasher.finalize()
        guard fingerprint != widgetFingerprint else { return }
        widgetFingerprint = fingerprint
        WidgetCenter.shared.reloadAllTimelines()
    }

    // MARK: Writing

    /// Runs one write: shows its result at once, asks the database, then loads what the
    /// database has. If the database refuses, the load puts things back and the reason is shown.
    @discardableResult
    private func write(_ show: () -> Void = {}, _ request: @escaping () async throws -> Void) async -> Bool {
        pendingWrites += 1
        show()
        var succeeded = true
        do {
            try await inOrder(request)
        } catch {
            succeeded = false
            if (error as? BackendError)?.code != "cancelled" {
                alertMessage = error.localizedDescription
            }
        }
        pendingWrites -= 1
        await reload()
        return succeeded
    }

    /// Like `write`, for screens that need to know why it failed (to keep a form open).
    private func attempt(_ request: @escaping () async throws -> Void) async throws {
        pendingWrites += 1
        do {
            try await inOrder(request)
        } catch {
            pendingWrites -= 1
            await reload()
            throw error
        }
        pendingWrites -= 1
        await reload()
    }

    /// The last write sent. Each write waits for the one before, so they reach the database in
    /// the order they were made (a note never arrives before the completion it's on).
    private var lastWrite: Task<Void, Never>?

    private func inOrder(_ request: @escaping () async throws -> Void) async throws {
        let previous = lastWrite
        let current = Task {
            await previous?.value
            try await request()
        }
        lastWrite = Task { _ = await current.result }
        try await current.value
    }

    // MARK: A task on a day

    private func setOccurrence(_ id: OccurrenceID, _ change: (inout TaskOccurrence) -> Void) {
        var occurrence = occurrences[id] ?? TaskOccurrence(taskID: id.taskID, day: id.day, claimedBy: nil,
                                                           claimedAt: nil, completedBy: nil, completedAt: nil, note: "")
        change(&occurrence)
        occurrences[id] = occurrence.claimedBy == nil && occurrence.completedBy == nil ? nil : occurrence
    }

    func complete(_ task: TaskID, on day: LocalDate) async {
        let id = OccurrenceID(taskID: task, day: day)
        await write {
            setOccurrence(id) { $0.completedBy = me?.id; $0.completedAt = Date() }
        } _: {
            try await self.backend.complete(id)
        }
    }

    /// Changes when a task you completed was done, for when it was ticked off late. Marked as edited,
    /// so the team can see the time was set by hand.
    @discardableResult
    func setCompletionTime(_ time: Date, task: TaskID, on day: LocalDate) async -> Bool {
        let id = OccurrenceID(taskID: task, day: day)
        return await write {
            setOccurrence(id) {
                if $0.actualCompletedAt == nil { $0.actualCompletedAt = $0.completedAt }
                $0.completedAt = time
                $0.completedTimeEditedAt = Date()
            }
        } _: {
            try await self.backend.setCompletionTime(time, on: id)
        }
    }

    func resetCompletionTime(_ task: TaskID, on day: LocalDate) async {
        let id = OccurrenceID(taskID: task, day: day)
        await write {
            setOccurrence(id) {
                if let actual = $0.actualCompletedAt { $0.completedAt = actual }
                $0.completedTimeEditedAt = nil
                $0.actualCompletedAt = nil
            }
        } _: {
            try await self.backend.resetCompletionTime(on: id)
        }
    }

    func undoCompletion(_ task: TaskID, on day: LocalDate) async {
        let id = OccurrenceID(taskID: task, day: day)
        let photos = occurrences[id]?.photoPaths ?? []
        let undone = await write {
            setOccurrence(id) {
                $0.completedBy = nil; $0.completedAt = nil; $0.note = ""; $0.answer = ""; $0.photoPaths = []
                $0.completedTimeEditedAt = nil; $0.actualCompletedAt = nil
            }
        } _: {
            try await self.backend.undoCompletion(id)
        }
        if undone { await backend.removePhotos(photos) }
    }

    func claim(_ task: TaskID, on day: LocalDate) async {
        let id = OccurrenceID(taskID: task, day: day)
        await write {
            setOccurrence(id) { $0.claimedBy = me?.id; $0.claimedAt = Date() }
        } _: {
            try await self.backend.claim(id)
        }
    }

    func release(_ task: TaskID, on day: LocalDate) async {
        let id = OccurrenceID(taskID: task, day: day)
        await write {
            setOccurrence(id) { $0.claimedBy = nil; $0.claimedAt = nil }
        } _: {
            try await self.backend.release(id)
        }
    }

    /// Saves how a task you completed went: a note, a one-tap answer and up to three photos.
    @discardableResult
    func setDetails(note: String, answer: String, photos: [Photo], on task: CareTask, day: LocalDate) async -> Bool {
        let id = OccurrenceID(taskID: task.id, day: day)
        let note = note.trimmingCharacters(in: .whitespacesAndNewlines)
        let oldPaths = occurrences[id]?.photoPaths ?? []
        let staged = stage(Array(photos.prefix(3)), for: task.petID)
        let saved = await write {
            setOccurrence(id) { $0.note = note; $0.answer = answer; $0.photoPaths = staged.paths }
        } _: {
            try await self.upload(staged)
            try await self.backend.setDetails(note: note, answer: answer, photoPaths: staged.paths, on: id)
        }
        if saved { await backend.removePhotos(oldPaths.filter { !staged.paths.contains($0) }) }
        return saved
    }

    // MARK: Routine

    /// Returns the new task's id once the database has it (nil if it was refused).
    @discardableResult
    func addTask(to pet: PetID, _ task: Backend.NewTask, photos: [Photo] = []) async -> TaskID? {
        let before = Set(tasks.map(\.id))
        let staged = stage(photos, for: pet)
        var task = task
        task.photoPaths = staged.paths
        let new = task
        let added = await write {
            withAnimation(.marlowInsert) {
                tasks.append(CareTask(id: TaskID(), petID: pet, kind: new.kind, title: new.title,
                                      instructions: new.instructions, dueTime: new.dueTime,
                                      createdAt: Date(), deletedAt: nil, amount: new.amount,
                                      timeSensitive: new.timeSensitive, photoPaths: new.photoPaths,
                                      repeats: new.repeats, weekday: new.repeats == .weekly ? new.weekday : nil,
                                      onceOn: new.repeats == .once ? new.onceOn : nil))
            }
        } _: {
            try await self.upload(staged)
            try await self.backend.createTask(on: pet, new)
        }
        guard added else { return nil }
        return tasks.last { $0.petID == pet && !before.contains($0.id) && $0.kind == task.kind && $0.title == task.title }?.id
    }

    func updateTask(_ old: CareTask, _ task: Backend.NewTask, photos: [Photo]) async {
        let staged = stage(photos, for: old.petID)
        var task = task
        task.photoPaths = staged.paths
        let new = task
        let saved = await write {
            if let i = tasks.firstIndex(where: { $0.id == old.id }) {
                tasks[i].kind = new.kind
                tasks[i].title = new.title
                tasks[i].instructions = new.instructions
                tasks[i].dueTime = new.dueTime
                tasks[i].amount = new.amount
                tasks[i].timeSensitive = new.timeSensitive
                tasks[i].photoPaths = new.photoPaths
                tasks[i].repeats = new.repeats
                tasks[i].weekday = new.repeats == .weekly ? new.weekday : nil
                tasks[i].onceOn = new.repeats == .once ? new.onceOn : nil
            }
        } _: {
            try await self.upload(staged)
            try await self.backend.updateTask(old.id, new)
        }
        if saved { await backend.removePhotos(old.photoPaths.filter { !new.photoPaths.contains($0) }) }
    }

    func deleteTask(_ id: TaskID) async {
        let photos = task(id)?.photoPaths ?? []
        let deleted = await write {
            withAnimation(.marlowInsert) {
                tasks.removeAll { $0.id == id }
            }
        } _: {
            try await self.backend.deleteTask(id)
        }
        if deleted { await backend.removePhotos(photos) }
    }

    // MARK: Pets

    /// Creates a pet with you as its owner, then adds its photo and the Getting in details your
    /// pets share. Throws if the pet wasn't created.
    func createPet(_ pet: Pet, routine: [Backend.NewTask], photo: UIImage?) async throws -> PetID {
        var home = sharedHome
        var id: PetID?
        try await attempt { id = try await self.backend.createPet(pet, routine: routine) }
        guard let id else { throw BackendError(code: "unknown") }
        if !home.isEmpty {
            home.petID = id
            await saveHome(home)
        }
        if let photo, var created = pets.first(where: { $0.id == id }) {
            // The pet is saved either way; a photo that fails can be added from its profile.
            if let path = await uploadPhoto(photo, in: .pets, of: id.rawValue) {
                created.photoPath = path
                await write { try await self.backend.updatePet(created) }
            }
        }
        return id
    }

    /// Saves a pet's details, and a new photo if there is one. The old photo is deleted once the
    /// new one is saved.
    @discardableResult
    func updatePet(_ pet: Pet, photo: UIImage?) async -> Bool {
        var pet = pet
        let oldPath = pets.first { $0.id == pet.id }?.photoPath
        if let photo {
            guard let path = await uploadPhoto(photo, in: .pets, of: pet.id.rawValue) else { return false }
            pet.photoPath = path
        }
        let saved = await write {
            if let i = pets.firstIndex(where: { $0.id == pet.id }) { pets[i] = pet }
        } _: {
            try await self.backend.updatePet(pet)
        }
        if saved, let oldPath, oldPath != pet.photoPath { await backend.removePhotos([oldPath]) }
        return saved
    }

    func deletePet(_ id: PetID) async {
        await write {
            pets.removeAll { $0.id == id }
            if selectedPetID == id { selectedPetID = pets.first?.id }
            if pets.isEmpty { finishedOnboarding = false }
        } _: {
            await self.removePetPhotos(id)
            try await self.backend.deletePet(id)
        }
    }

    private func removePetPhotos(_ id: PetID) async {
        await backend.removeAllPhotos(in: .pets, of: id.rawValue)
        await backend.removeAllPhotos(in: .care, of: id.rawValue)
    }

    // MARK: Getting in

    /// The Getting in details your pets have in common, for the Me tab. A field your pets don't
    /// agree on is blank.
    var sharedHome: HomeAccess {
        let filled = pets.filter { isOwner(of: $0.id) }.compactMap { homes[$0.id] }.filter { !$0.isEmpty }
        var shared = HomeAccess(petID: PetID())
        for field in HomeAccess.fields {
            let values = Set(filled.map { $0[keyPath: field] })
            if values.count == 1, let value = values.first { shared[keyPath: field] = value }
        }
        return shared
    }

    /// Saves what changed in the shared details to every pet you own, leaving alone the fields that
    /// weren't touched.
    func saveSharedHome(_ draft: HomeAccess) async {
        let before = sharedHome
        for pet in pets where isOwner(of: pet.id) {
            var home = homes[pet.id] ?? HomeAccess(petID: pet.id)
            // A changed field reaches the pets that followed the shared value or had none; a pet
            // with its own value, set on its profile, keeps it.
            for field in HomeAccess.fields where draft[keyPath: field] != before[keyPath: field] {
                let current = home[keyPath: field]
                if current == before[keyPath: field] || current.isEmpty { home[keyPath: field] = draft[keyPath: field] }
            }
            await saveHome(home)
        }
    }

    func saveHome(_ home: HomeAccess) async {
        guard home != homes[home.petID] ?? HomeAccess(petID: home.petID) else { return }
        await write {
            homes[home.petID] = home
        } _: {
            try await self.backend.setHome(home)
        }
    }

    // MARK: Updates and notifications

    /// Shares photos, a mood or a note with the rest of the pet's team. Throws so the form can stay open.
    func postUpdate(on pet: PetID, text: String, mood: String, photos: [Photo]) async throws {
        guard let me else { throw BackendError(code: "not_signed_in") }
        let staged = stage(photos, for: pet)
        let update = PetUpdate(id: UpdateID(), petID: pet, postedBy: me.id, kind: .post,
                               text: text.trimmingCharacters(in: .whitespacesAndNewlines), mood: mood,
                               photoPaths: staged.paths, createdAt: Date())
        try await attempt {
            try await self.upload(staged)
            try await self.backend.postUpdate(update)
        }
    }

    /// Whether you've arrived to look after the pet and haven't left yet.
    func isCheckedIn(on pet: PetID) -> Bool {
        updates.last { $0.petID == pet && $0.postedBy == myID && $0.kind != .post }?.kind == .arrived
    }

    func toggleCheckIn(on pet: PetID) async {
        guard let me else { return }
        let update = PetUpdate(id: UpdateID(), petID: pet, postedBy: me.id, kind: isCheckedIn(on: pet) ? .left : .arrived,
                               text: "", mood: "", photoPaths: [], createdAt: Date())
        await write {
            updates.append(update)
        } _: {
            try await self.backend.postUpdate(update)
        }
    }

    /// Takes back an update you posted, or any on a pet you own.
    func deleteUpdate(_ update: PetUpdate) async {
        let deleted = await write {
            updates.removeAll { $0.id == update.id }
        } _: {
            try await self.backend.deleteUpdate(update.id)
        }
        if deleted { await backend.removePhotos(update.photoPaths) }
    }

    func notificationsSeenAt(on pet: PetID) -> Date {
        relation(myID, on: pet)?.notificationsSeenAt ?? Date()
    }

    /// What's happened with the selected pet, newest first: tasks other people completed, and
    /// everyone's updates.
    var notifications: [AppNotification] {
        let petID = pet.id
        let done: [AppNotification] = tasks.filter { $0.petID == petID }.flatMap { task in
            completions(of: task.id).compactMap { o in
                guard let at = o.completedAt, let by = o.completedBy, by != myID,
                      relation(by, on: petID)?.notifyOnComplete ?? true else { return nil }
                return AppNotification(completionOf: task, o, at: at, by: person(by))
            }
        }
        let posted = updates.filter { $0.petID == petID }.map {
            AppNotification($0, by: person($0.postedBy), isMine: $0.postedBy == myID)
        }
        return (done + posted).sorted { $0.date > $1.date }
    }

    var hasUnreadNotifications: Bool {
        let seen = notificationsSeenAt(on: pet.id)
        return notifications.contains { !$0.isMine && $0.date > seen }
    }

    func markNotificationsSeen(on pet: PetID) async {
        await write {
            if let i = relations.firstIndex(where: { $0.petID == pet && $0.personID == myID }) {
                relations[i].notificationsSeenAt = Date()
            }
        } _: {
            try await self.backend.markNotificationsSeen(on: pet)
        }
    }

    // MARK: Care team

    /// Invites a number to a pet. Throws so the invite form can stay open and say why.
    func invite(to pet: PetID, phone: PhoneNumber, name: String, role: Role,
                terms: SitterTerms = SitterTerms(photoFrequency: .none)) async throws {
        try await attempt {
            try await self.backend.invite(to: pet, phone: phone, name: name.trimmingCharacters(in: .whitespaces),
                                          role: role, terms: terms)
        }
    }

    /// Joins a pet you were invited to. Returns false if it didn't work (the reason is shown).
    func accept(_ invite: Invite) async -> Bool {
        let joined = await write {
            invites.removeAll { $0.id == invite.id }
        } _: {
            try await self.backend.acceptInvite(to: invite.petID)
        }
        if joined { selectedPetID = invite.petID }
        return joined
    }

    func decline(_ invite: Invite) async {
        guard let me = me?.id else { return }
        await write {
            invites.removeAll { $0.id == invite.id }
        } _: {
            try await self.backend.removeMember(me, from: invite.petID)
        }
    }

    func setRole(_ role: Role, of person: PersonID, on pet: PetID) async {
        await write {
            if let i = relations.firstIndex(where: { $0.petID == pet && $0.personID == person }) {
                relations[i].role = role
            }
        } _: {
            try await self.backend.setRole(role, of: person, on: pet)
        }
    }

    /// Saves a sitter's dates, what they're asked to do and what they may see.
    func setTerms(_ terms: SitterTerms, of person: PersonID, on pet: PetID) async {
        await write {
            if let i = relations.firstIndex(where: { $0.petID == pet && $0.personID == person }) {
                relations[i].apply(terms)
            }
        } _: {
            try await self.backend.setTerms(terms, of: person, on: pet)
        }
    }

    /// Takes someone off a pet's team, or withdraws their invite. Removing yourself leaves the pet.
    @discardableResult
    func remove(_ person: PersonID, from pet: PetID) async -> Bool {
        await write {
            relations.removeAll { $0.petID == pet && $0.personID == person }
            if person == me?.id {
                pets.removeAll { $0.id == pet }
                if selectedPetID == pet { selectedPetID = pets.first?.id }
                if pets.isEmpty { finishedOnboarding = false }
            }
        } _: {
            try await self.backend.removeMember(person, from: pet)
        }
    }

    // MARK: You

    /// Saves your name, and a new photo if there is one. Throws so the form can stay open.
    func updateProfile(name: String, photo: UIImage?) async throws {
        guard let me else { throw BackendError(code: "not_signed_in") }
        var path = me.photoPath
        if let photo {
            guard let uploaded = await uploadPhoto(photo, in: .people, of: me.id.rawValue) else {
                throw BackendError(code: "offline")
            }
            path = uploaded
        }
        try await attempt { try await self.backend.updateProfile(name: name.trimmingCharacters(in: .whitespaces), photoPath: path) }
        if let old = me.photoPath, old != path { await backend.removePhotos([old]) }
    }

    /// Deletes your account: pets only you own go with it, and you leave the rest.
    func deleteAccount() async {
        guard let me else { return }
        // Photos aren't deleted with the rows, and afterwards there's no permission left to.
        let soleOwned = pets.filter { pet in
            isOwner(of: pet.id) && !team(of: pet.id).contains { $0.id != me.id && $0.role == .owner && $0.isJoined }
        }
        for pet in soleOwned { await removePetPhotos(pet.id) }
        await backend.removeAllPhotos(in: .people, of: me.id.rawValue)
        do {
            try await self.backend.deleteAccount()
            await signOut()
        } catch {
            alertMessage = error.localizedDescription
        }
    }

    // MARK: Photos

    /// Photos about to be saved: every photo's path, and the new ones still to upload.
    private struct StagedPhotos {
        var paths: [String] = []
        var uploads: [(path: String, jpeg: Data)] = []
    }

    /// Gives new photos their paths and caches them, so they show at once while they upload.
    private func stage(_ photos: [Photo], for pet: PetID) -> StagedPhotos {
        var staged = StagedPhotos()
        for photo in photos {
            if let path = photo.path {
                staged.paths.append(path)
            } else if let image = photo.image?.resized(maxSide: 1200), let jpeg = image.jpegData(compressionQuality: 0.8) {
                let path = Backend.photoPath(in: .care, of: pet.rawValue)
                PhotoCache.shared.store(image, for: path)
                staged.paths.append(path)
                staged.uploads.append((path, jpeg))
            }
        }
        return staged
    }

    private func upload(_ staged: StagedPhotos) async throws {
        for photo in staged.uploads { try await backend.upload(photo.jpeg, to: photo.path) }
    }

    /// Shrinks and uploads a photo, and caches it so it shows without downloading. Nil (with the
    /// reason shown) if it didn't upload.
    private func uploadPhoto(_ image: UIImage, in folder: Backend.PhotoFolder, of owner: UUID) async -> String? {
        let resized = image.resized(maxSide: 1200)
        guard let jpeg = resized.jpegData(compressionQuality: 0.8) else { return nil }
        let path = Backend.photoPath(in: folder, of: owner)
        do {
            try await self.backend.upload(jpeg, to: path)
            PhotoCache.shared.store(resized, for: path)
            return path
        } catch {
            alertMessage = error.localizedDescription
            return nil
        }
    }
}

// MARK: - Photo cache

/// Photos downloaded this session, by storage path. A path is never reused for another photo,
/// so a cached image never goes stale.
@MainActor
@Observable
final class PhotoCache {
    static let shared = PhotoCache()

    private(set) var images: [String: UIImage] = [:]
    @ObservationIgnored private var loading: Set<String> = []

    func store(_ image: UIImage, for path: String) { images[path] = image }

    func load(_ path: String) async {
        guard images[path] == nil, !loading.contains(path) else { return }
        loading.insert(path)
        defer { loading.remove(path) }
        if let data = try? await Backend.shared.download(path), let image = UIImage(data: data) {
            images[path] = image
        }
    }
}

extension UIImage {
    /// The image scaled down so its longer side is at most `maxSide` points, upright.
    func resized(maxSide: CGFloat) -> UIImage {
        let scale = min(1, maxSide / max(size.width, size.height))
        let target = CGSize(width: (size.width * scale).rounded(), height: (size.height * scale).rounded())
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: target, format: format).image { _ in
            draw(in: CGRect(origin: .zero, size: target))
        }
    }
}

/// What the account toast says after signing in or out.
enum AccountToastKind {
    case signedIn, signedOut

    var label: String {
        switch self {
        case .signedIn: "Signed in"
        case .signedOut: "Signed out"
        }
    }
}
