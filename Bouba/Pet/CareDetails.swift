import SwiftUI

// What owners tell caretakers about a pet: what to do if it's unwell, who to call and how to get in.

// MARK: - Vet permission

/// Every vet permission as its own selectable card, in onboarding and the pet's edit sheet.
struct VetPermissionPicker: View {
    let petName: String
    @Binding var selection: VetPermission?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("If \(petName) seems unwell, a caretaker can…").font(.bouba(.body, .semibold))
            ForEach(VetPermission.choices, id: \.self) { p in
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
        }
    }
}

/// The pet's vet permission as a card: icon, the choice, and what it means. On the emergency info
/// and Meet the pet screens.
struct VetPermissionCard: View {
    let permission: VetPermission

    var body: some View {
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
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.boubaGreen.opacity(0.1), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

// MARK: - Emergency contacts

/// The pet's contacts besides its owners, with text and call buttons, on Emergency info.
struct EmergencyContactsCard: View {
    let contacts: [PetContact]

    var body: some View {
        if !contacts.isEmpty {
            InfoCard(title: "Emergency contacts") {
                ForEach(Array(contacts.enumerated()), id: \.offset) { _, contact in
                    HStack(spacing: 12) {
                        InitialsAvatar(name: contact.name, size: 40)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(contact.name).font(.bouba(.callout, .semibold))
                            if !contact.relation.isEmpty {
                                Text(contact.relation)
                                    .font(.boubaSecondary(.callout))
                                    .foregroundStyle(Color.textSecondary)
                            }
                        }
                        Spacer()
                        ContactButtons(name: contact.name, phone: contact.phone)
                    }
                }
            }
        }
    }
}

/// The pet edit sheet's Emergency contacts: each one with a remove button, then fields to add one.
struct EmergencyContactsFields: View {
    @Binding var contacts: [PetContact]
    @State private var name = ""
    @State private var relation = ""
    @State private var phone = ""

    var body: some View {
        FormGroup("Emergency contacts", footer: Text("Besides the owners. Caretakers can text or call them from Emergency info.")) {
            ForEach(Array(contacts.enumerated()), id: \.offset) { index, contact in
                HStack(spacing: 12) {
                    InitialsAvatar(name: contact.name, size: 36)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(contact.name).font(.bouba(.callout, .semibold))
                        Text([contact.relation, contact.phone].filter { !$0.isEmpty }.joined(separator: " · "))
                            .font(.boubaSecondary(.subhead))
                            .foregroundStyle(Color.textSecondary)
                    }
                    Spacer()
                    Button {
                        withAnimation { _ = contacts.remove(at: index) }
                    } label: {
                        Image("cross-circle").font(.system(size: 18)).foregroundStyle(Color.textTertiary)
                            .frame(width: 44, height: 44)
                    }
                    .buttonStyle(PressableStyle())
                    .accessibilityLabel("Remove \(contact.name)")
                }
            }
            TextField("Name", text: $name).textContentType(.name).fieldStyle()
            TextField("Neighbor, dog walker…", text: $relation).fieldStyle()
            TextField("Phone", text: $phone).keyboardType(.phonePad).textContentType(.telephoneNumber).fieldStyle()
            Button("Add contact", action: add)
                .font(.bouba(.callout, .semibold))
                .buttonStyle(.glass)
                .controlSize(.large)
                .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty || phone.filter(\.isNumber).isEmpty)
        }
    }

    private func add() {
        withAnimation {
            contacts.append(PetContact(name: name.trimmingCharacters(in: .whitespaces),
                                        relation: relation.trimmingCharacters(in: .whitespaces),
                                        phone: phone.trimmingCharacters(in: .whitespaces)))
        }
        name = ""; relation = ""; phone = ""
    }
}

// MARK: - Getting in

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
    @State private var draft = HomeAccess(petID: PetID())
    @State private var loaded = false

    var body: some View {
        NavigationStack {
            SheetForm {
                FormGroup("", footer: Text("Saved to every pet you own. A field your pets don't share is blank here, and stays as it is unless you fill it in.")) {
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
                        let draft = draft.trimmed
                        Task { await store.saveSharedHome(draft) }
                        dismiss()
                    }
                    .tint(Color.boubaOrange)
                }
            }
            .onAppear {
                guard !loaded else { return }
                loaded = true
                draft = store.sharedHome
            }
        }
    }
}

// MARK: - Color

/// Swatches for the color behind a pet without a photo.
struct PetColorPicker: View {
    @Binding var selection: PetColor

    var body: some View {
        HStack(spacing: 14) {
            ForEach(PetColor.choices, id: \.self) { color in
                let selected = selection == color
                Button {
                    selection = color
                } label: {
                    Circle()
                        .fill(color.swatch)
                        .frame(width: 32, height: 32)
                        .padding(4)
                        .overlay(Circle().strokeBorder(selected ? color.swatch : .clear, lineWidth: 2.5))
                }
                .buttonStyle(InstantSelectStyle())
                .accessibilityLabel(color.rawValue.capitalized)
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
        // One haptic for the row; on each swatch it fired once per swatch.
        .boubaFeedback(.boubaTick, trigger: selection)
        .frame(maxWidth: .infinity)
    }
}
