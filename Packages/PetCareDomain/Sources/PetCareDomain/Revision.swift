import Foundation

/// A record that two people might edit at once. Each save bumps `revision` by one; a store
/// accepts a save only if it is exactly one past what it holds, so the second of two
/// concurrent edits gets a conflict instead of silently overwriting the first.
public protocol Revisioned {
    /// How many times this record has been saved. 0 until its first save.
    var revision: Int { get set }
    var updatedAt: Date? { get set }
}

public extension Revisioned {
    /// This record as the next save of it, made at `date`.
    func revised(at date: Date) -> Self {
        var copy = self
        copy.revision += 1
        copy.updatedAt = date
        return copy
    }

    /// Whether `self` is the save that follows `stored` (or a first save, when nothing is stored).
    func follows(_ stored: Self?) -> Bool {
        revision == (stored?.revision ?? 0) + 1
    }
}
