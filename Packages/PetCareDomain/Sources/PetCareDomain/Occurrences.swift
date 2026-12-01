import Foundation

/// Identifies one scheduled slot of a task: the task plus the instant it is due.
/// Never a date alone, so a task due twice a day has two distinct occurrences.
public struct OccurrenceID: Hashable, Codable, Sendable {
    public var taskID: TaskID
    public var due: Date

    public init(taskID: TaskID, due: Date) {
        self.taskID = taskID
        self.due = due
    }
}

/// One scheduled slot of a task and what happened to it. Occurrences are created lazily: a slot
/// that nobody has touched has no stored occurrence, so its value is the empty one from
/// `TaskOccurrence(taskID:due:)`.
public struct TaskOccurrence: Identifiable, Hashable, Codable, Sendable {
    public struct Claim: Hashable, Codable, Sendable {
        public var by: MemberID
        public var at: Date

        public init(by: MemberID, at: Date) {
            self.by = by
            self.at = at
        }
    }

    public struct Completion: Hashable, Codable, Sendable {
        public var by: MemberID
        /// When it was actually done; may be earlier than when it was logged ("already did it").
        public var at: Date
        /// A one-tap answer such as "Ate it all".
        public var quickAnswer: String?
        public var note: String
        public var photo: PhotoRef?

        public init(by: MemberID, at: Date, quickAnswer: String? = nil, note: String = "", photo: PhotoRef? = nil) {
            self.by = by
            self.at = at
            self.quickAnswer = quickAnswer
            self.note = note
            self.photo = photo
        }
    }

    public enum ActionError: Error, Equatable {
        case alreadyClaimed(by: MemberID)
        case alreadyCompleted
        case notClaimedBy(MemberID)
        case notCompleted
    }

    public var taskID: TaskID
    public var due: Date
    public var claim: Claim?
    public var completion: Completion?

    public init(taskID: TaskID, due: Date, claim: Claim? = nil, completion: Completion? = nil) {
        self.taskID = taskID
        self.due = due
        self.claim = claim
        self.completion = completion
    }

    public var id: OccurrenceID { OccurrenceID(taskID: taskID, due: due) }
    public var isDone: Bool { completion != nil }
    /// True once nothing is recorded, so the stored row can go.
    public var isEmpty: Bool { claim == nil && completion == nil }

    // MARK: Actions

    /// "I'm on it." Succeeds only if nobody else holds it and it isn't done.
    public mutating func claim(by member: MemberID, at date: Date) throws(ActionError) {
        if completion != nil { throw .alreadyCompleted }
        if let claim, claim.by != member { throw .alreadyClaimed(by: claim.by) }
        claim = Claim(by: member, at: date)
    }

    /// "I can't anymore." Only the person holding the claim can release it.
    public mutating func release(by member: MemberID) throws(ActionError) {
        guard let claim, claim.by == member else { throw .notClaimedBy(member) }
        self.claim = nil
    }

    /// Logs it done. Anyone on the team can complete a slot, claimed or not; the completion is
    /// credited to whoever did it.
    public mutating func complete(_ completion: Completion) throws(ActionError) {
        if self.completion != nil { throw .alreadyCompleted }
        self.completion = completion
    }

    /// Takes back a completion. Any claim stays, so the slot goes back to whoever was on it.
    public mutating func undo() throws(ActionError) {
        guard completion != nil else { throw .notCompleted }
        completion = nil
    }

    // MARK: Late rules

    /// Extra time someone gets once they've said they're on it.
    public static let claimGrace: TimeInterval = 30 * 60

    /// When this slot becomes late, per the PRD (in the pet's timezone):
    /// - with a time window, nobody claimed: the end of the window;
    /// - with a time window, claimed: 30 minutes after the end of the window;
    /// - "any time that day": the end of that day.
    public func deadline(window: TaskSchedule.Window, in timeZone: TimeZone) -> Date {
        switch window {
        case .minutes(let minutes):
            let end = due.addingTimeInterval(TimeInterval(minutes * 60))
            return claim == nil ? end : end.addingTimeInterval(Self.claimGrace)
        case .anyTimeThatDay:
            return LocalDate(due, in: timeZone).end(in: timeZone)
        }
    }

    /// Late: not done, and the deadline has passed by `now`.
    public func isLate(window: TaskSchedule.Window, at now: Date, in timeZone: TimeZone) -> Bool {
        completion == nil && now >= deadline(window: window, in: timeZone)
    }
}

public extension CareTask {
    /// This task's slots on `day` in the pet's timezone, earliest first: each scheduled due time,
    /// with whatever was recorded for it, or an empty occurrence if nothing was.
    func occurrences(on day: LocalDate, in timeZone: TimeZone, recorded: [TaskOccurrence]) -> [TaskOccurrence] {
        let mine = Dictionary(recorded.filter { $0.taskID == id }.map { ($0.due, $0) },
                              uniquingKeysWith: { first, _ in first })
        return schedule.dueTimes(on: day, in: timeZone).map { due in
            mine[due] ?? TaskOccurrence(taskID: id, due: due)
        }
    }
}
