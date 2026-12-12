import AppIntents
import PetCareCore

/// Completes a task from the widget, as the signed-in person. Runs in the widget's own process,
/// with the session the app shares (see SessionStorage); the widget reloads when it returns.
struct CompleteTaskIntent: AppIntent {
    static let title: LocalizedStringResource = "Complete task"
    static let isDiscoverable = false
    static var supportedModes: IntentModes { .background }

    @Parameter(title: "Task")
    var taskID: String

    /// The day in the pet's zone, as "2026-12-11".
    @Parameter(title: "Day")
    var day: String

    init() {}

    init(_ task: UpcomingTask) {
        taskID = task.taskID.description
        day = task.day.description
    }

    func perform() async throws -> some IntentResult {
        guard let task = TaskID(uuidString: taskID), let day = LocalDate(iso: day) else { return .result() }
        let id = "\(task)-\(day)"
        do {
            try await Backend.shared.complete(OccurrenceID(taskID: task, day: day))
        } catch let error as BackendError where error.code == "already_completed" {
            // Someone beat you to it: it's done either way.
        }
        // Only once it's saved: the reload after this shows it checked, and the next one drops it.
        JustCompleted.record(id)
        return .result()
    }
}

private extension LocalDate {
    /// Reads "2026-12-11", the form `description` writes.
    init?(iso text: String) {
        let parts = text.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }
        self.init(year: parts[0], month: parts[1], day: parts[2])
    }
}
