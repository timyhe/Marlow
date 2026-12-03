import SwiftUI

// MARK: - Features with no backend yet
//
// MOCK DATA ONLY. These features were designed before the app was wired to Supabase, and the
// backend has nowhere to keep them yet. They run on this phone only: nothing here is sent to
// Supabase, so it's gone on relaunch (unless noted) and nobody else sees it. Each one shows a
// `NoBackendTag` so testers know. To wire one up, give it a column or table in the backend and
// replace the `mock…` store property it reads.

/// Marks a feature that only works on this phone for now: nothing about it is saved to the backend.
struct NoBackendTag: View {
    var text = "No backend yet"
    /// Why it matters here, e.g. "Only kept on this phone".
    var detail: String? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text(text)
                .font(.bouba(.caption, .semibold))
                .foregroundStyle(Color.textSecondary)
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .overlay {
                    Capsule().strokeBorder(Color(.systemGray3), style: StrokeStyle(lineWidth: 1, dash: [3, 2.5]))
                }
            if let detail {
                Text(detail)
                    .font(.boubaSecondary(.caption))
                    .foregroundStyle(Color.textTertiary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: Vet permission

/// MOCK DATA: what a caretaker may do if the pet seems unwell. Kept in `AppStore.mockVetPermissions`.
enum VetPermission: String, CaseIterable, Identifiable {
    case anytime, callFirst, emergencyOnly
    var id: String { rawValue }
    var label: String {
        switch self {
        case .anytime: return "Take to the vet anytime"
        case .callFirst: return "Call me first"
        case .emergencyOnly: return "Emergencies only"
        }
    }
    var detail: String {
        switch self {
        case .anytime: return "You don't need to ask before taking them in."
        case .callFirst: return "Reach the owner before any vet visit."
        case .emergencyOnly: return "Only go without asking if it's urgent."
        }
    }
    var symbol: String {
        switch self {
        case .anytime: return "shield-check"
        case .callFirst: return "phone-ringing"
        case .emergencyOnly: return "siren"
        }
    }
}

/// Every vet permission as its own selectable card, in onboarding and the pet's edit sheet.
struct VetPermissionPicker: View {
    let petName: String
    @Binding var selection: VetPermission

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("If \(petName) seems unwell, a caretaker can…").font(.bouba(.body, .semibold))
            ForEach(VetPermission.allCases) { p in
                SelectionCard(isSelected: selection == p, radius: 18, padding: 14) {
                    selection = p
                } content: {
                    HStack(spacing: 14) {
                        Image(p.symbol)
                            .font(.system(size: 20))
                            .foregroundStyle(Color.boubaOrange)
                            .frame(width: 30)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(p.label).font(.bouba(.callout, .semibold)).foregroundStyle(.primary)
                            Text(p.detail).font(.boubaSecondary(.subhead)).foregroundStyle(Color.textSecondary)
                                .multilineTextAlignment(.leading)
                        }
                    }
                }
            }
            .boubaFeedback(.boubaSelect, trigger: selection)
            NoBackendTag(detail: "Only kept on this phone")
        }
    }
}

/// The pet's vet permission as a card: icon, the choice, and what it means. On the emergency info
/// and Meet the pet screens.
struct VetPermissionCard: View {
    let permission: VetPermission

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 12) {
                Image(permission.symbol)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Color.boubaGreen)
                    .frame(width: 28)
                VStack(alignment: .leading, spacing: 2) {
                    Text(permission.label).font(.bouba(.subhead, .semibold))
                    Text(permission.detail).font(.boubaSecondary(.subhead))
                        .foregroundStyle(Color.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            NoBackendTag()
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.boubaGreen.opacity(0.1), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

// MARK: Pet updates

/// MOCK DATA: a caretaker's photo-and-mood update. Kept in `AppStore.mockUpdates`; nobody else gets it.
struct MockPetUpdate: Identifiable {
    let id = UUID()
    var petID: PetID
    var date: Date
    var by: String
    var text: String = ""
    var mood: String? = nil
    var photos: [Photo] = []

    static let moods = ["Happy", "Sleepy", "Ate well", "Playful", "Missing you", "Seems off"]

    static func moodSymbol(_ mood: String) -> String {
        switch mood {
        case "Happy": return "smiley"
        case "Sleepy": return "moon-zz"
        case "Ate well": return "bowl"
        case "Playful": return "ball"
        case "Missing you": return "heart"
        case "Seems off": return "thermometer"
        default: return "sparkles"
        }
    }
}

struct PostUpdateSheet: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var photos: [Photo] = []
    @State private var text = ""
    @State private var mood: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    NoBackendTag(detail: "Updates aren't sent to anyone yet")

                    EditablePhotoGrid(photos: $photos, maxCount: 6, emptyTitle: "Add photos of \(store.pet.name)")

                    VStack(alignment: .leading, spacing: 10) {
                        Text("How's \(store.pet.name) doing?").font(.bouba(.body, .semibold))
                        FlowLayout {
                            ForEach(MockPetUpdate.moods, id: \.self) { m in
                                Chip(label: m, symbol: MockPetUpdate.moodSymbol(m), isSelected: mood == m) { mood = mood == m ? nil : m }
                            }
                        }
                    }

                    TextField("Write a quick note…", text: $text, axis: .vertical)
                        .lineLimit(3...6)
                        .fieldStyle()
                }
                .padding(20)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .navigationTitle("New update")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", icon: "cross") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Post", icon: "paper-plane") {
                        store.mockUpdates.append(MockPetUpdate(petID: store.pet.id, date: Date(), by: store.myName,
                                                               text: text, mood: mood, photos: photos))
                        dismiss()
                    }
                    .disabled(photos.isEmpty && text.isEmpty && mood == nil)
                    .tint(Color.boubaOrange)
                }
            }
        }
    }
}
