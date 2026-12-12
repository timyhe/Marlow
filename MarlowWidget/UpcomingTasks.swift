import WidgetKit
import PetCareCore

/// One task still to do today, as the widget shows it, or one just ticked off in the widget.
struct UpcomingTask: Hashable, Codable, Identifiable {
    var taskID: TaskID
    /// The day in the pet's zone, which is the day the completion is for.
    var day: LocalDate
    var title: String
    var kind: TaskKind
    var petName: String
    var due: Date
    /// When it was ticked off in the widget, for the one refresh it stays on, checked.
    var doneAt: Date?

    var id: String { "\(taskID)-\(day)" }

    /// More than 30 minutes past due, as Activity counts it.
    func isLate(at date: Date) -> Bool { due.addingTimeInterval(30 * 60) < date }
}

/// What the widget knows: who's signed in, their pets and what's left today.
struct UpcomingTasks: Codable, Hashable {
    enum State: String, Codable { case signedOut, noPets, ready }

    var state: State
    var tasks: [UpcomingTask] = []
    /// The pets' names, to say who's all set.
    var petNames: [String] = []
    /// Today's routine across every pet, and how much of it is done, for the header's "12/32".
    var doneCount = 0
    var totalCount = 0

    var showsPetNames: Bool { petNames.count > 1 }

    static let signedOut = UpcomingTasks(state: .signedOut)

    /// Today's routine of every pet, not done yet, by when it's due. Tasks in `justDone` stay, checked.
    init(pets: [Pet], tasks: [CareTask], occurrences: [TaskOccurrence], justDone: [String: Date] = [:]) {
        let done = Set(occurrences.filter { $0.completedBy != nil }.map(\.id))
        state = pets.isEmpty ? .noPets : .ready
        petNames = pets.map(\.name)
        let routines = pets.map { pet in
            let today = LocalDate(Date(), in: pet.zone)
            return (pet, today, tasks.filter { $0.petID == pet.id }.routine(on: today, in: pet.zone))
        }
        totalCount = routines.reduce(0) { $0 + $1.2.count }
        doneCount = routines.reduce(0) { sum, r in
            sum + r.2.filter { done.contains(OccurrenceID(taskID: $0.id, day: r.1)) }.count
        }
        self.tasks = routines.flatMap { pet, today, routine in
            routine
                .map { UpcomingTask(taskID: $0.id, day: today, title: $0.title, kind: $0.kind,
                                    petName: pet.name, due: $0.due(on: today, in: pet.zone)) }
                .compactMap { task in
                    if let at = justDone[task.id] { return with(task) { $0.doneAt = at } }
                    return done.contains(OccurrenceID(taskID: task.taskID, day: task.day)) ? nil : task
                }
        }
        .sorted { $0.due < $1.due }
    }

    init(state: State, tasks: [UpcomingTask] = [], petNames: [String] = []) {
        self.state = state
        self.tasks = tasks
        self.petNames = petNames
    }

    /// Drops what belongs to a day that's over or was done, for a cached copy shown offline.
    func current(at date: Date, justDone: [String: Date]) -> UpcomingTasks {
        var copy = self
        copy.tasks = tasks
            .filter { $0.doneAt == nil && (Calendar.current.isDate($0.due, inSameDayAs: date) || $0.due > date) }
            .map { task in with(task) { $0.doneAt = justDone[task.id] } }
        return copy
    }
}

private func with<T>(_ value: T, _ change: (inout T) -> Void) -> T {
    var copy = value
    change(&copy)
    return copy
}

/// Tasks ticked off in the widget a moment ago. The reload WidgetKit runs right after the tap shows
/// them checked; any later refresh has dropped them, so they leave the list then.
enum JustCompleted {
    private static let key = "widget.justCompleted"
    /// Long enough to cover every placed widget reloading after one tap.
    private static let window: TimeInterval = 15

    static func record(_ id: String) {
        var all = UserDefaults.standard.dictionary(forKey: key) as? [String: Double] ?? [:]
        all[id] = Date.now.timeIntervalSince1970
        UserDefaults.standard.set(all, forKey: key)
    }

    /// The ones still within the window; older ones are cleared.
    static func current() -> [String: Date] {
        let cutoff = Date.now.addingTimeInterval(-window).timeIntervalSince1970
        let all = (UserDefaults.standard.dictionary(forKey: key) as? [String: Double] ?? [:]).filter { $0.value > cutoff }
        UserDefaults.standard.set(all, forKey: key)
        return all.mapValues { Date(timeIntervalSince1970: $0) }
    }
}

// MARK: - Loading

enum UpcomingTasksLoader {
    /// The last good load, for when the network isn't there.
    private static var cacheURL: URL {
        FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0].appending(path: "upcoming-tasks-v2.json")
    }

    static func load() async -> UpcomingTasks {
        let backend = Backend.shared
        guard backend.isSignedIn else { return .signedOut }
        let justDone = JustCompleted.current()
        do {
            // Yesterday covers pets in zones behind this phone's.
            let since = LocalDate(Date().addingTimeInterval(-86_400), in: .current)
            let s = try await backend.widgetSnapshot(occurrencesSince: since)
            let result = UpcomingTasks(pets: s.pets, tasks: s.tasks, occurrences: s.occurrences, justDone: justDone)
            if let data = try? JSONEncoder().encode(result) { try? data.write(to: cacheURL, options: .atomic) }
            return result
        } catch let error as BackendError where error.code == "not_signed_in" {
            return .signedOut
        } catch {
            guard let data = try? Data(contentsOf: cacheURL),
                  let cached = try? JSONDecoder().decode(UpcomingTasks.self, from: data) else { return .signedOut }
            return cached.current(at: Date(), justDone: justDone)
        }
    }
}

// MARK: - Timeline

struct UpcomingTasksEntry: TimelineEntry {
    var date: Date
    var tasks: UpcomingTasks
}

struct UpcomingTasksProvider: TimelineProvider {
    func placeholder(in context: Context) -> UpcomingTasksEntry {
        UpcomingTasksEntry(date: .now, tasks: .preview)
    }

    func getSnapshot(in context: Context, completion: @escaping (UpcomingTasksEntry) -> Void) {
        if context.isPreview {
            completion(placeholder(in: context))
            return
        }
        Task { completion(UpcomingTasksEntry(date: .now, tasks: await UpcomingTasksLoader.load())) }
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<UpcomingTasksEntry>) -> Void) {
        Task {
            let tasks = await UpcomingTasksLoader.load()
            let now = Date.now
            // A new entry each time a task turns late, so it reddens on time without a reload.
            let lateAt = tasks.tasks.map { $0.due.addingTimeInterval(30 * 60) }.filter { $0 > now }
            let entries = ([now] + lateAt.prefix(10)).map { UpcomingTasksEntry(date: $0, tasks: tasks) }
            // Others complete tasks too: check back every 30 minutes, and right after midnight.
            let midnight = Calendar.current.startOfDay(for: now).addingTimeInterval(86_400 + 60)
            let next = min(now.addingTimeInterval(30 * 60), midnight)
            completion(Timeline(entries: entries, policy: .after(next)))
        }
    }
}

extension UpcomingTasks {
    /// Sample tasks for the widget gallery and previews.
    static var preview: UpcomingTasks {
        let today = LocalDate(Date(), in: .current)
        // Spread over the coming hours, so none shows as late whenever the gallery is opened.
        func at(_ hours: Double) -> Date { Date.now.addingTimeInterval(hours * 3600) }
        let samples: [(String, TaskKind, Date)] = [
            ("Breakfast", .food, at(0.5)),
            ("Morning walk", .walk, at(1.5)),
            ("Allergy pill", .medication, at(3)),
            ("Fresh water", .water, at(5)),
            ("Dinner", .food, at(8)),
            ("Brushing", .grooming, at(10)),
        ]
        var preview = UpcomingTasks(
            state: .ready,
            tasks: samples.map { UpcomingTask(taskID: TaskID(), day: today, title: $0.0, kind: $0.1, petName: "Luna", due: $0.2) },
            petNames: ["Luna"]
        )
        preview.doneCount = 2
        preview.totalCount = 8
        return preview
    }
}
