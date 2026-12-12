import SwiftUI
import PetCareCore

/// How each kind of task is named and drawn. Shared with the widget.
extension TaskKind {
    static let choices: [TaskKind] = [.food, .water, .medication, .bathroom, .walk, .play, .litter, .treat, .grooming, .custom]

    var label: String {
        switch self {
        case .food: "Food"
        case .water: "Water"
        case .medication: "Meds"
        case .bathroom: "Potty"
        case .walk: "Walk"
        case .play: "Play"
        case .litter: "Litter"
        case .treat: "Treat"
        case .grooming: "Groom"
        case .custom, .unknown: "Other"
        }
    }

    var defaultTitle: String {
        switch self {
        case .food: "Feed"
        case .water: "Fresh water"
        case .medication: "Medication"
        case .bathroom: "Potty break"
        case .walk: "Walk"
        case .play: "Play time"
        case .litter: "Scoop litter"
        case .treat: "Treats"
        case .grooming: "Brushing"
        case .custom, .unknown: "Task"
        }
    }

    var symbol: String {
        switch self {
        case .food: "bowl"
        case .water: "drop"
        case .medication: "pill"
        case .bathroom: "tree"
        case .walk: "walk"
        case .play: "ball"
        case .litter: "litter"
        case .treat: "bone"
        case .grooming: "comb"
        case .custom, .unknown: "star"
        }
    }

    var color: Color {
        switch self {
        case .food: .foodBrown
        case .water: MarlowPalette.blue
        case .medication: MarlowPalette.rose
        case .bathroom: MarlowPalette.mustard
        case .walk: MarlowPalette.green
        case .play: MarlowPalette.purple
        case .litter: MarlowPalette.teal
        case .treat: MarlowPalette.pink
        case .grooming: MarlowPalette.periwinkle
        case .custom, .unknown: Color(.systemGray)
        }
    }
}
