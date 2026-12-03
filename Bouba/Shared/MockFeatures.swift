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

// MARK: Hidden until the backend has them

/// Features that are in the code but hidden, the same way the Supabase merge hid the ones it had
/// nowhere to store. Unlike the mock features above, these show nowhere in the app. Turn one on to
/// work on it; it then runs as mock data with a `NoBackendTag`, like the others.
enum HiddenFeature {
    /// Shared and per-pet Getting in details (address, door code, Wi-Fi). Needs a home access table
    /// with tight permissions.
    static let homeAccess = false
    /// Sitters' dates: picked when inviting, shown on the care team and the Activity month calendar.
    /// Needs start and end dates on a sitter's relation.
    static let sitterStays = false
}

// MARK: Getting in (home access)

/// MOCK DATA: how a caretaker gets in. The shared set lives in `AppStore.mockSharedHome` (edited on
/// the Me tab); each pet keeps only the fields it changes in `AppStore.mockPetHomes`, and an empty
/// field falls back to the shared one. Holds door codes and Wi-Fi passwords, so the real version
/// needs careful permissions in the backend.
struct HomeAccess: Equatable {
    var address = ""
    var entry = ""
    var code = ""
    var wifiName = ""
    var wifiPassword = ""
    var notes = ""

    private static let fields: [WritableKeyPath<HomeAccess, String>] =
        [\.address, \.entry, \.code, \.wifiName, \.wifiPassword, \.notes]

    var isEmpty: Bool { Self.fields.allSatisfy { self[keyPath: $0].isEmpty } }

    /// This pet's details with any field it leaves empty taken from `base`.
    func filled(from base: HomeAccess) -> HomeAccess {
        var result = self
        for f in Self.fields where result[keyPath: f].isEmpty { result[keyPath: f] = base[keyPath: f] }
        return result
    }

    /// Only the fields that differ from `base`, so fields matching it keep following it.
    func overrides(relativeTo base: HomeAccess) -> HomeAccess {
        var result = HomeAccess()
        for f in Self.fields {
            let value = self[keyPath: f].trimmingCharacters(in: .whitespacesAndNewlines)
            if value != base[keyPath: f] { result[keyPath: f] = value }
        }
        return result
    }

    var trimmed: HomeAccess {
        var result = self
        for f in Self.fields { result[keyPath: f] = result[keyPath: f].trimmingCharacters(in: .whitespacesAndNewlines) }
        return result
    }
}

/// The filled-in Getting in details as rows, for a pet's profile or the shared set on the Me tab.
struct HomeAccessRows: View {
    let home: HomeAccess

    var body: some View {
        if !home.address.isEmpty {
            KeyValueRow(symbol: "map-pin", label: "Address", value: home.address, copyable: true)
        }
        if !home.entry.isEmpty {
            KeyValueRow(symbol: "door-closed", label: "Entry", value: home.entry)
        }
        if !home.code.isEmpty {
            KeyValueRow(symbol: "lock", label: "Lockbox code", value: home.code, secret: true)
        }
        if !home.wifiName.isEmpty {
            KeyValueRow(symbol: "wifi", label: "Wi-Fi", value: home.wifiName)
        }
        if !home.wifiPassword.isEmpty {
            KeyValueRow(symbol: "key", label: "Wi-Fi password", value: home.wifiPassword, secret: true, copyable: true)
        }
        if !home.notes.isEmpty {
            KeyValueRow(symbol: "note", label: "Notes", value: home.notes)
        }
    }
}

/// The Getting in form fields, shared by a pet's edit sheet and the Me tab's shared details.
struct HomeAccessFields: View {
    @Binding var home: HomeAccess

    var body: some View {
        TextField("Street, apartment", text: $home.address, axis: .vertical)
            .textContentType(.fullStreetAddress)
            .labeledField("Address")
        TextField("Buzzer, side door…", text: $home.entry, axis: .vertical).labeledField("How to get in")
        TextField("Code", text: $home.code)
            .autocorrectionDisabled()
            .textInputAutocapitalization(.never)
            .labeledField("Door or lockbox code")
        TextField("Network", text: $home.wifiName)
            .autocorrectionDisabled()
            .textInputAutocapitalization(.never)
            .labeledField("Wi-Fi name")
        TextField("Password", text: $home.wifiPassword)
            .autocorrectionDisabled()
            .textInputAutocapitalization(.never)
            .labeledField("Wi-Fi password")
        TextField("Alarm, parking, trash day…", text: $home.notes, axis: .vertical).labeledField("Other notes")
    }
}

/// Edits the Getting in details shared by every pet. Pets that changed a field keep their own value.
struct EditSharedHomeSheet: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var draft = HomeAccess()
    @State private var loaded = false

    var body: some View {
        NavigationStack {
            SheetForm {
                NoBackendTag(detail: "Only kept on this phone, and caretakers don't see it yet")
                FormGroup("", footer: Text("Every pet uses these unless you've changed a field on that pet's profile.")) {
                    HomeAccessFields(home: $draft)
                }
            }
            .navigationTitle("Getting in")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", icon: "cross") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", icon: "check") {
                        // Pets store only the fields they changed, so every other field picks up the new value.
                        store.mockSharedHome = draft.trimmed
                        dismiss()
                    }
                    .tint(Color.boubaOrange)
                }
            }
            .onAppear {
                guard !loaded else { return }
                loaded = true
                draft = store.mockSharedHome
            }
        }
    }
}

// MARK: Sitter stays

/// MOCK DATA: the days a sitter looks after a pet. Kept in `AppStore.mockStays` by pet and the
/// sitter's number (an invite doesn't return a person id). Shown as bands on the Activity month
/// calendar. The backend's relations have no dates, so sitters still have access every day.
struct MockStay: Equatable {
    var start: Date
    var end: Date

    static var `default`: MockStay { MockStay(start: Date().startOfDay, end: Date().startOfDay.adding(days: 3)) }

    func contains(_ day: Date) -> Bool {
        day.startOfDay >= start.startOfDay && day.startOfDay <= end.startOfDay
    }

    var summary: String { "\(start.shortDay) – \(end.shortDay)" }
}

/// "Only for certain dates" with a range calendar under it, for a sitter's invite or their sheet.
struct StayDatesCard: View {
    @Binding var stay: MockStay?

    var body: some View {
        FormGroup("When") {
            CardRows {
                Toggle("Only for certain dates", isOn: Binding(
                    get: { stay != nil },
                    set: { on in withAnimation(.snappy) { stay = on ? (stay ?? .default) : nil } }))
                    .font(.bouba(.callout, .semibold))
                    .tint(Color.boubaOrange)
                    .formRow()
                if stay != nil {
                    FormDivider()
                    RangeCalendar(start: Binding(get: { stay?.start ?? Date() }, set: { stay?.start = $0 }),
                                  end: Binding(get: { stay?.end ?? Date() }, set: { stay?.end = $0 }),
                                  filled: false)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                }
            }
            NoBackendTag(detail: "Only kept on this phone. They can still see the pet every day.")
                .padding(.horizontal, 16)
        }
    }
}
