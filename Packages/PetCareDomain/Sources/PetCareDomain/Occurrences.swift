import Foundation

/// Identifies one slot of a task: which task, which of its schedules, and which calendar day in
/// the pet's timezone. Each schedule gives at most one slot a day, so this is unique, and unlike
/// a raw due-time `Date` it survives storage round trips and schedule edits exactly.
public struct OccurrenceID: Hashable, Codable, Sendable {
    public var taskID: TaskID
    public var scheduleID: ScheduleID
    public var day: LocalDate

    public init(taskID: TaskID, scheduleID: ScheduleID, day: LocalDate) {
        self.taskID = taskID
        self.scheduleID = scheduleID
        self.day = day
    }
}

/// One slot of a task and what happened to it. Occurrences are created lazily: a slot nobody has
/// touched isn't stored, and shows as the empty occurrence from `CareTask.occurrences(on:...)`.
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
        public var quickAnswer: QuickAnswer?
        public var note: String
        public var photo: PhotoRef?

        public init(by: MemberID, at: Date, quickAnswer: QuickAnswer? = nil, note: String = "", photo: PhotoRef? = nil) {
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

    public var id: OccurrenceID
    /// When it's due. Kept on the record so History still shows the original time after the
    /// schedule changes; an open slot follows its schedule's current time.
    public var due: Date
    public var claim: Claim?
    public var completion: Completion?

    public init(id: OccurrenceID, due: Date, claim: Claim? = nil, completion: Completion? = nil) {
        self.id = id
        self.due = due
        self.claim = claim
        self.completion = completion
    }

    public var taskID: TaskID { id.taskID }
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
            return id.day.end(in: timeZone)
        }
    }

    /// Late: not done, and the deadline has passed by `now`.
    public func isLate(window: TaskSchedule.Window, at now: Date, in timeZone: TimeZone) -> Bool {
        completion == nil && now >= deadline(window: window, in: timeZone)
    }
}

public extension CareTask {
    /// This task's slots on `day` in the pet's timezone, earliest first: one per schedule due that
    /// day, with whatever was recorded for it, or an empty occurrence if nothing was. An open
    /// slot takes its schedule's current time; a done one keeps the time it was due.
    func occurrences(on day: LocalDate, in timeZone: TimeZone, recorded: [TaskOccurrence]) -> [TaskOccurrence] {
        let mine = Dictionary(recorded.filter { $0.taskID == id }.map { ($0.id, $0) },
                              uniquingKeysWith: { first, _ in first })
        return schedules.compactMap { schedule -> TaskOccurrence? in
            guard let due = schedule.due(on: day, in: timeZone) else { return nil }
            let id = OccurrenceID(taskID: self.id, scheduleID: schedule.id, day: day)
            guard var occurrence = mine[id] else { return TaskOccurrence(id: id, due: due) }
            if !occurrence.isDone { occurrence.due = due }
            return occurrence
        }
        .sorted { $0.due < $1.due }
    }

    /// The window for one of this task's slots.
    func window(for occurrence: TaskOccurrence) -> TaskSchedule.Window? {
        schedules.first { $0.id == occurrence.id.scheduleID }?.window
    }
}
