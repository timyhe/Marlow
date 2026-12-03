import SwiftUI
import Observation

/// In-memory app state. No backend yet — everything resets on relaunch.
@Observable
final class AppStore {
    /// Pick a day from the week strip. When the slide direction flips, the outgoing day needs one
    /// update with the new direction before it leaves, so the date changes on the next tick.
    func selectDate(_ day: Date) {
        guard canView(day), !Calendar.current.isDate(day, inSameDayAs: selectedDate) else { return }
        let edge: Edge = day > selectedDate ? .trailing : .leading
        if edge == dateSlideEdge {
            selectedDate = day
        } else {
            dateSlideEdge = edge
            Task { @MainActor in self.selectedDate = day }
        }
    }

    var hasOnboarded = false
    /// Light, dark or follow the system; set on the Me tab. Saved, so it survives relaunch.
    var appearance: AppAppearance = AppAppearance(rawValue: UserDefaults.standard.string(forKey: AppAppearance.storageKey) ?? "") ?? .system {
        didSet { UserDefaults.standard.set(appearance.rawValue, forKey: AppAppearance.storageKey) }
    }
    /// Grid or list for the Activity page's tasks; set on the Me tab. Saved, so it survives relaunch.
    var activityLayout: ActivityLayout = ActivityLayout(rawValue: UserDefaults.standard.string(forKey: ActivityLayout.storageKey) ?? "") ?? .grid {
        didSet { UserDefaults.standard.set(activityLayout.rawValue, forKey: ActivityLayout.storageKey) }
    }
    /// Meet the pet is shown from the root during onboarding, so finishing can swap
    /// to the app underneath and slide the modal down to reveal it.
    var showingMeet = false
    var role: Role = .owner
    var pets: [Pet]
    var selectedPetID: UUID
    var selectedDate: Date = Date().startOfDay
    /// Which edge the day's content slides in from: later days come from the right, earlier from the left.
    private(set) var dateSlideEdge: Edge = .trailing
    /// Every notification, for both sides; `notifications` is the current role's share.
    var allNotifications: [AppNotification]
    /// What the current user sees: what the other side did, never their own actions.
    var notifications: [AppNotification] { allNotifications.filter { $0.audience == role } }
    /// Lights the bell's dot whenever the current user has something they haven't seen.
    var hasUnreadNotifications: Bool { notifications.contains { !$0.isRead } }

    /// Called when the notifications sheet closes: everything that was shown is now seen.
    func markNotificationsRead() {
        for i in allNotifications.indices where allNotifications[i].audience == role {
            allNotifications[i].isRead = true
        }
    }
    var checkedInAt: Date? = nil
    /// The pet just created, so Activity can welcome it with a celebratory toast once.
    var newlyAddedPetID: UUID?

    // MARK: Debug

    /// Activity's glass header (avatar, date pill with calendar, bell) instead of the original one
    /// with the pet's name and the week strip. Flipped from the debug panel; kept across launches.
    var useNewActivityHeader = UserDefaults.standard.object(forKey: "debug.newActivityHeader") as? Bool ?? true {
        didSet { UserDefaults.standard.set(useNewActivityHeader, forKey: "debug.newActivityHeader") }
    }
    /// The orange action button beside the tab bar (post an update; for owners also add a task).
    var showTabActionButton = UserDefaults.standard.object(forKey: "debug.tabActionButton") as? Bool ?? true {
        didSet { UserDefaults.standard.set(showTabActionButton, forKey: "debug.tabActionButton") }
    }
    /// Open straight on Activity at launch instead of the welcome screen. Flipped from the debug panel; kept
    /// across launches. Shares its key with the `-debugSkipOnboarding YES` launch argument.
    var skipOnboardingAtLaunch = UserDefaults.standard.bool(forKey: "debugSkipOnboarding") {
        didSet { UserDefaults.standard.set(skipOnboardingAtLaunch, forKey: "debugSkipOnboarding") }
    }
    var showingDebugPanel = false
    /// The pets drawer, slid out from under the app on the left.
    var showingPetDrawer = false
    /// The main tab bar's selection: 0 Activity, 1 the pet's profile, 2 Me.
    var selectedTab = 0
    /// True while Activity's date pill is open as a calendar, so the tab bar can dim along with the page.
    var activityCalendarOpen = false

    private(set) var ownerName = "Brian"
    let ownerPhoto: String? = "avatar-brian"
    private(set) var sitterName = "Andrew"
    /// Photos picked on the Me tab, shown in place of the bundled portrait or the initial.
    /// The owner and the sitter are separate people, so each keeps their own.
    var ownerImage: UIImage?
    var sitterImage: UIImage?
    /// Each person's sign-in number as 10 digits (US, the +1 is implied). Changed from Edit profile,
    /// only after a code sent to the new number is entered.
    var ownerPhone = "9175550101"
    var sitterPhone = "9175550188"
    /// The number verified during onboarding, before it's known whether they're an owner or a sitter.
    /// Applied by `startAsOwner` or `joinAsCaretaker`.
    var pendingSignInPhone: String?
    /// The owner's Getting in details, shared by every pet. Edited on the Me tab; a pet's own
    /// `home` only holds the fields it changes.
    var sharedHome = HomeAccess(address: "27-14 Jackson Ave, Apt 5C\nLong Island City, NY",
                                entry: "Lockbox on the front gate",
                                code: "4821",
                                wifiName: "FelixFanClub",
                                wifiPassword: "goodboy2024")

    init() {
        let felix = AppStore.makeFelix()
        let mochi = AppStore.makeMochi()
        pets = [felix, mochi]
        selectedPetID = felix.id
        allNotifications = AppStore.makeNotifications()
        // Set from the debug panel, or launch with `-debugSkipOnboarding YES`, to open straight on Activity.
        if skipOnboardingAtLaunch { hasOnboarded = true }
    }

    // MARK: Derived

    var isOwner: Bool { role == .owner }
    var currentUserName: String { isOwner ? ownerName : sitterName }
    /// The bundled portrait for whoever is signed in, when there is one.
    var currentUserBundledPhoto: String? {
        isOwner ? ownerPhoto : currentCaretaker?.photo
    }

    var currentUserImage: UIImage? {
        get { isOwner ? ownerImage : sitterImage }
        set { if isOwner { ownerImage = newValue } else { sitterImage = newValue } }
    }

    /// Whoever is signed in's number, as 10 digits.
    var currentUserPhone: String {
        get { isOwner ? ownerPhone : sitterPhone }
        set { if isOwner { ownerPhone = newValue } else { sitterPhone = newValue } }
    }

    private func applyPendingSignInPhone() {
        if let phone = pendingSignInPhone { currentUserPhone = phone }
        pendingSignInPhone = nil
    }

    func setOwnerName(_ newName: String) {
        let name = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }
        ownerName = name
    }

    /// Renames the sitter, along with their entries on each pet so `currentCaretaker` still finds them.
    func setSitterName(_ newName: String) {
        let name = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }
        let old = sitterName
        for i in pets.indices {
            for j in pets[i].caretakers.indices where pets[i].caretakers[j].name == old {
                pets[i].caretakers[j].name = name
            }
        }
        sitterName = name
    }

    /// Renames whoever is signed in, owner or sitter, and leaves the other alone.
    func setCurrentUserName(_ name: String) {
        if isOwner { setOwnerName(name) } else { setSitterName(name) }
    }

    /// The signed-in sitter's own entry on the current pet, when using the app as a caretaker.
    var currentCaretaker: Caretaker? {
        guard role == .caretaker else { return nil }
        return pet.caretakers.first { $0.name == sitterName }
    }

    /// The days the current user can look at, or nil for any day. A pet sitter only sees the dates
    /// they're assigned; owners, co-owners and regular sitters are always on.
    var viewableDays: ClosedRange<Date>? {
        guard let me = currentCaretaker, me.role == .temporary else { return nil }
        return me.start.startOfDay...me.end.startOfDay
    }

    func canView(_ day: Date) -> Bool {
        viewableDays?.contains(day.startOfDay) ?? true
    }

    /// The nearest day the current user can look at: `day` itself, or the closer end of their stay.
    func nearestViewableDay(to day: Date) -> Date {
        guard let range = viewableDays else { return day.startOfDay }
        return min(max(day.startOfDay, range.lowerBound), range.upperBound)
    }
    var isCheckedIn: Bool { checkedInAt != nil }

    /// What a caretaker sees under Getting in for `pet`: its own fields over the shared ones.
    func home(for pet: Pet) -> HomeAccess { pet.home.filled(from: sharedHome) }

    var pet: Pet {
        get { pets.first { $0.id == selectedPetID } ?? pets[0] }
        set {
            if let i = pets.firstIndex(where: { $0.id == newValue.id }) { pets[i] = newValue }
        }
    }

    func task(_ id: UUID) -> CareTask? {
        pet.tasks.first { $0.id == id }
    }

    // MARK: Mutations

    func modifyPet(_ change: (inout Pet) -> Void) {
        guard let i = pets.firstIndex(where: { $0.id == selectedPetID }) else { return }
        change(&pets[i])
    }

    func modifyTask(_ id: UUID, _ change: (inout CareTask) -> Void) {
        modifyPet { pet in
            guard let t = pet.tasks.firstIndex(where: { $0.id == id }) else { return }
            change(&pet.tasks[t])
        }
    }

    /// Marks a task done for the selected day. Returns the new completion's id.
    @discardableResult
    func complete(_ taskID: UUID) -> UUID? {
        guard let task = task(taskID) else { return nil }
        let isToday = Calendar.current.isDateInToday(selectedDate)
        let date = isToday ? Date() : selectedDate.at(hour: task.hour, minute: task.minute)
        let completion = Completion(date: date, by: currentUserName)
        modifyTask(taskID) { $0.completions.append(completion) }
        // Done within 30 minutes of the scheduled time counts as on time.
        let due = date.at(hour: task.hour, minute: task.minute)
        notify(AppNotification(date: Date(), symbol: task.kind.symbol, color: task.kind.color,
                               title: "\(currentUserName) completed \(task.title)",
                               body: "\(pet.name)'s \(task.title.lowercased()) is done.",
                               actor: currentUserName,
                               actorColor: isOwner ? .boubaOrange : .purple,
                               onTime: task.isTimeSensitive ? date <= due.adding(minutes: 30) : nil))
        return completion.id
    }

    /// Sends a notification about the current user's action to the other side only.
    /// The current user never sees their own actions, so it never marks their bell unread.
    private func notify(_ notification: AppNotification) {
        var notification = notification
        notification.audience = isOwner ? .caretaker : .owner
        allNotifications.insert(notification, at: 0)
    }

    func modifyCompletion(taskID: UUID, completionID: UUID, _ change: (inout Completion) -> Void) {
        modifyTask(taskID) { task in
            guard let c = task.completions.firstIndex(where: { $0.id == completionID }) else { return }
            change(&task.completions[c])
        }
    }

    func undoCompletion(taskID: UUID, on day: Date) {
        modifyTask(taskID) { task in
            task.completions.removeAll { Calendar.current.isDate($0.date, inSameDayAs: day) }
        }
    }

    func saveTask(_ task: CareTask) {
        modifyPet { pet in
            if let i = pet.tasks.firstIndex(where: { $0.id == task.id }) {
                pet.tasks[i] = task
            } else {
                // New tasks slot in by time; after that the owner's drag order wins.
                let i = pet.tasks.firstIndex { $0.minutesOfDay > task.minutesOfDay } ?? pet.tasks.endIndex
                pet.tasks.insert(task, at: i)
            }
        }
    }

    func deleteTask(_ id: UUID) {
        modifyPet { $0.tasks.removeAll { $0.id == id } }
    }

    func post(_ update: PetUpdate) {
        modifyPet { $0.updates.append(update) }
        let count = update.photos.count
        let name = currentUserName
        let title: String = switch update.kind {
        case .arrived: "\(name) arrived"
        case .left: "\(name) left"
        case .post: count > 0 ? "\(name) shared \(count) photo\(count == 1 ? "" : "s")" : "\(name) shared an update"
        }
        notify(AppNotification(date: Date(), symbol: update.kind == .post ? "paper-plane" : "house", color: .pink,
                               title: title,
                               body: update.text,
                               actor: name,
                               actorColor: isOwner ? .boubaOrange : .purple,
                               mood: update.mood,
                               photos: update.photos))
    }

    func toggleCheckIn() {
        let now = Date()
        if checkedInAt == nil {
            checkedInAt = now
            post(PetUpdate(date: now, by: currentUserName, kind: .arrived))
        } else {
            checkedInAt = nil
            post(PetUpdate(date: now, by: currentUserName, kind: .left))
        }
    }

    func saveCaretaker(_ caretaker: Caretaker) {
        modifyPet { pet in
            if let i = pet.caretakers.firstIndex(where: { $0.id == caretaker.id }) {
                pet.caretakers[i] = caretaker
            } else {
                pet.caretakers.append(caretaker)
            }
        }
    }

    func removeCaretaker(_ id: UUID) {
        modifyPet { $0.caretakers.removeAll { $0.id == id } }
    }

    func addPet(_ pet: Pet) {
        var pet = pet
        // Start in time order; the owner can drag tasks around from there.
        pet.tasks = pet.tasks.byTime
        pets.append(pet)
        selectedPetID = pet.id
        selectedDate = Date().startOfDay
        newlyAddedPetID = pet.id
    }

    /// Removes a pet; the one after it (or before, at the end) becomes the selected pet. The last pet stays.
    func deletePet(_ id: UUID) {
        guard pets.count > 1, let i = pets.firstIndex(where: { $0.id == id }) else { return }
        pets.remove(at: i)
        if selectedPetID == id { selectedPetID = pets[min(i, pets.count - 1)].id }
    }

    /// Takes the signed-in caretaker off `id`'s care team. A caretaker looks after one pet here,
    /// so leaving it signs them out; their entry is kept so joining again puts them back.
    func leavePet(_ id: UUID) {
        guard !isOwner, let i = pets.firstIndex(where: { $0.id == id }) else { return }
        if let me = pets[i].caretakers.first(where: { $0.name == sitterName }) { leftCaretaker = me }
        pets[i].caretakers.removeAll { $0.name == sitterName }
        selectedTab = 0
        role = .owner
        hasOnboarded = false
    }
    /// The caretaker entry removed by `leavePet`, restored on the next join.
    private var leftCaretaker: Caretaker?

    func joinAsCaretaker() {
        selectedTab = 0
        if !pets[0].caretakers.contains(where: { $0.name == sitterName }) {
            pets[0].caretakers.append(leftCaretaker ?? Caretaker(name: sitterName, role: .regular))
            leftCaretaker = nil
        }
        role = .caretaker
        selectedPetID = pets[0].id
        // Open on today, or the nearest day of the stay when it hasn't started or has ended.
        selectedDate = nearestViewableDay(to: Date())
        applyPendingSignInPhone()
        hasOnboarded = true
    }

    func startAsOwner() {
        selectedTab = 0
        role = .owner
        selectedDate = Date().startOfDay
        applyPendingSignInPhone()
        hasOnboarded = true
    }

    /// Deletes the signed-in account and signs out. A sitter comes off every care team for good (unlike
    /// `leavePet`, nothing is kept for rejoining). An owner's pets go with them; with no backend yet,
    /// the sample pets are put back so the next sign-in has something to show.
    func deleteAccount() {
        if isOwner {
            ownerImage = nil
            let felix = AppStore.makeFelix()
            pets = [felix, AppStore.makeMochi()]
            selectedPetID = felix.id
        } else {
            for i in pets.indices { pets[i].caretakers.removeAll { $0.name == sitterName } }
            leftCaretaker = nil
            sitterImage = nil
        }
        selectedTab = 0
        role = .owner
        hasOnboarded = false
    }
}

// MARK: - Sample data

extension AppStore {
    static func makeFelix() -> Pet {
        let today = Date().startOfDay
        var tasks: [CareTask] = [
            CareTask(kind: .medication, title: "Joint supplement", hour: 8, minute: 15, amount: "1 chew",
                     instructions: "Give with breakfast. He'll take it right from your hand — chews are in the jar next to the coffee maker.",
                     isTimeSensitive: true),
            CareTask(kind: .food, title: "Breakfast", hour: 8, minute: 15, amount: "1 cup kibble",
                     instructions: "Kibble is in the bin under the sink, scoop inside. Once a day only — he will beg. Stay strong!",
                     isTimeSensitive: true),
            CareTask(kind: .water, title: "Last water", hour: 19, minute: 45, amount: "Fill bowl",
                     instructions: "Top up his bowl, then pick it up at 8 PM. No water after 8 so he sleeps through the night.",
                     isTimeSensitive: true),
            CareTask(kind: .bathroom, title: "Morning potty", hour: 8, minute: 0,
                     instructions: "Quick trip out front. He likes the tree by the hydrant."),
            CareTask(kind: .walk, title: "Walk", hour: 12, minute: 0, amount: "30 min",
                     instructions: "Harness + leash are on the hook by the door. Pulls a little at first, then settles. Friendly with people, a bit shy with big dogs."),
            CareTask(kind: .play, title: "Park & social time", hour: 15, minute: 30, amount: "30 min",
                     instructions: "The dog run at Gantry Plaza is his favorite. Recall is good — say \"Felix, come!\" and show a treat."),
            CareTask(kind: .bathroom, title: "Afternoon potty", hour: 17, minute: 0),
            CareTask(kind: .treat, title: "Treats", hour: 18, minute: 0, amount: "1–2 biscuits",
                     instructions: "A couple of treats a day are fine. Biscuits are in the top kitchen drawer."),
            CareTask(kind: .bathroom, title: "Bedtime potty", hour: 20, minute: 0),
        ]

        let now = Date()
        for i in tasks.indices {
            let task = tasks[i]
            for daysAgo in 1...3 {
                let date = today.adding(days: -daysAgo).at(hour: task.hour, minute: task.minute).adding(minutes: Int.random(in: 0...14))
                var completion = Completion(date: date, by: daysAgo == 3 ? "Brian" : "Andrew", option: task.kind.quickOptions.first)
                if task.kind == .play && daysAgo == 1 {
                    completion.photo = Photo(sample: 1)
                    completion.note = "Played fetch for ages, then napped in the sun."
                }
                tasks[i].completions.append(completion)
            }
            let due = today.at(hour: task.hour, minute: task.minute)
            if due.adding(minutes: 20) < now {
                tasks[i].completions.append(
                    Completion(date: due.adding(minutes: Int.random(in: 0...10)), by: "Andrew", option: task.kind.quickOptions.first))
            }
        }

        let kayla = Caretaker(name: "Kayla", role: .coOwner, color: .teal, photo: "avatar-kayla", notifyOnComplete: true,
                              photoFrequency: .none, canEditTasks: true)
        let andrew = Caretaker(name: "Andrew", role: .temporary, color: .purple, photo: "avatar-andrew",
                               start: today.adding(days: -1), end: today.adding(days: 3), earlyAccessDays: 3,
                               notifyOnComplete: true, photoFrequency: .daily, checkInOut: false,
                               inviteCode: "FX7K2Q")
        let maya = Caretaker(name: "Maya", role: .regular, color: .pink, photoFrequency: .everyVisit, isPending: true)

        let updates: [PetUpdate] = [
            PetUpdate(date: today.adding(days: -1).at(hour: 16, minute: 10), by: "Andrew",
                      text: "Felix made a new best friend at the dog run!", mood: "Playful",
                      photos: [Photo(sample: 0), Photo(sample: 1)]),
            PetUpdate(date: today.adding(days: -1).at(hour: 21, minute: 30), by: "Andrew",
                      text: "Out like a light.", mood: "Sleepy", photos: [Photo(sample: 2)]),
            PetUpdate(date: today.adding(days: -2).at(hour: 9, minute: 5), by: "Andrew",
                      text: "Settled in great! Ate all his breakfast.", mood: "Happy", photos: [Photo(sample: 3)]),
        ]

        return Pet(
            name: "Felix", species: .dog, breed: "Goldendoodle", age: 8, size: .medium,
            photo: UIImage(named: "pet-felix"),
            color: .boubaOrange,
            tasks: tasks.byTime,
            notes: [
                InstructionNote(title: "Personality", body: "Easy-going and loves everyone. A little shy around big dogs at first.", symbol: "smiley"),
                InstructionNote(title: "Bedtime", body: "Sleeps in his bed in the living room. Lights out around 10 PM.", symbol: "moon"),
                InstructionNote(title: "Leash & walks", body: "Harness on the hook by the door. Keep him leashed except in the dog run.", symbol: "walk"),
            ],
            mustNotEat: ["Chocolate", "Grapes & raisins", "Cooked bones", "Onions & garlic"],
            medical: "Mild arthritis in his back legs — joint supplement every morning. No allergies.",
            // Everything else comes from the shared Getting in details.
            home: HomeAccess(notes: "Spare key with the doorman — ask for Luis."),
            vet: VetInfo(clinic: "LIC Animal Hospital", phone: "(718) 555-0142",
                         address: "10-40 Jackson Ave, Long Island City", permission: .anytime),
            contacts: [
                Contact(name: "Brian", relation: "Owner", phone: "(917) 555-0101"),
                Contact(name: "Kayla", relation: "Co-owner", phone: "(917) 555-0123"),
            ],
            caretakers: [kayla, andrew, maya],
            updates: updates
        )
    }

    static func makeMochi() -> Pet {
        let today = Date().startOfDay
        var tasks: [CareTask] = [
            CareTask(kind: .litter, title: "Scoop litter", hour: 9, minute: 0,
                     instructions: "Litter box is in the bathroom. Bags and scoop are on the shelf above.", isTimeSensitive: true),
            CareTask(kind: .water, title: "Clean water bowl", hour: 9, minute: 0, amount: "Rinse & refill",
                     instructions: "Rinse the fountain bowl and refill with filtered water from the fridge."),
            CareTask(kind: .play, title: "Play time", hour: 19, minute: 0, amount: "15 min",
                     instructions: "She loves the feather wand (in the basket by the couch). The automatic feeder handles meals."),
        ]
        for i in tasks.indices {
            tasks[i].completions.append(
                Completion(date: today.adding(days: -1).at(hour: tasks[i].hour, minute: tasks[i].minute), by: "Brian"))
        }
        return Pet(
            name: "Mochi", species: .cat, breed: "Tabby", age: 4, size: .small,
            color: .teal,
            tasks: tasks.byTime,
            notes: [InstructionNote(title: "Feeding", body: "Automatic feeder dispenses at 7 AM and 6 PM. Just make sure it isn't jammed.", symbol: "bowl")],
            mustNotEat: ["Lilies (toxic!)", "Milk"],
            vet: VetInfo(clinic: "LIC Animal Hospital", phone: "(718) 555-0142", permission: .callFirst),
            contacts: [Contact(name: "Brian", relation: "Owner", phone: "(917) 555-0101")],
            caretakers: [Caretaker(name: "Kayla", role: .coOwner, color: .teal, photo: "avatar-kayla", canEditTasks: true)]
        )
    }

    static func makeNotifications() -> [AppNotification] {
        let now = Date()
        return [
            AppNotification(date: now.adding(minutes: -35), symbol: "bowl", color: .petOrange,
                            title: "Andrew completed Breakfast", body: "Felix ate it all.", actor: "Andrew", actorColor: .purple,
                            onTime: true),
            AppNotification(date: now.adding(minutes: -60 * 18), symbol: "paper-plane", color: .pink,
                            title: "Andrew shared 2 photos", body: "Felix made a new best friend at the dog run!", actor: "Andrew", actorColor: .purple,
                            mood: "Playful", photos: [Photo(sample: 0), Photo(sample: 1)], isRead: true),
            AppNotification(date: now.adding(minutes: -60 * 26), symbol: "person-plus", color: .blue,
                            title: "Andrew joined Felix's care team", body: "Access through \(Date().adding(days: 3).shortDay).", actor: "Andrew", actorColor: .purple, isRead: true),
            // What the caretaker sees: things the owner did.
            AppNotification(date: now.adding(minutes: -60 * 3), symbol: "pencil", color: .blue,
                            title: "Brian updated Walk", body: "Harness is on the hook by the door now.", actor: "Brian",
                            audience: .caretaker),
            AppNotification(date: now.adding(minutes: -60 * 20), symbol: "paper-plane", color: .pink,
                            title: "Brian shared an update", body: "Thanks for taking such good care of Felix!", actor: "Brian",
                            audience: .caretaker, isRead: true),
        ]
    }
}

extension Array where Element == CareTask {
    /// Earliest first. Tasks at the same time keep their order.
    var byTime: [CareTask] {
        enumerated()
            .sorted { ($0.element.minutesOfDay, $0.offset) < ($1.element.minutesOfDay, $1.offset) }
            .map(\.element)
    }
}
