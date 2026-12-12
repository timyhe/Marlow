import Foundation
import PetCareCore

// What Backend sends when inviting a sitter or changing their terms. Shared with the widget,
// which compiles Backend; the helpers that go with them stay in Models.swift.

/// The days a sitter looks after a pet, first and last included.
struct Stay: Hashable {
    var start: LocalDate
    var end: LocalDate
}

/// A sitter's dates, what they're asked to do, and what they may see and change.
struct SitterTerms: Equatable {
    /// Nil when they help with no end date.
    var stay: Stay?
    var notifyOnComplete = true
    var photoFrequency: PhotoFrequency = .daily
    var checkInOut = false
    var canEditTasks = false
    var seesHome = true
}
