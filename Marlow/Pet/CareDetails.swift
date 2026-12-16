import SwiftUI

// What owners tell caretakers about a pet: what to do if it's unwell, who to call and how to get in.

// MARK: - Vet permission

/// Every vet permission as a row in one card, in onboarding and the pet's edit sheet.
struct VetPermissionPicker: View {
    @Binding var selection: VetPermission

    var body: some View {
        CardRows {
            ForEach(VetPermission.choices, id: \.self) { p in
                if p != VetPermission.choices.first { FormDivider() }
                VetPermissionRow(permission: p, isSelected: selection == p) {
                    withAnimation(.marlowMoveOrFade) { selection = p }
                }
            }
        }
    }
}

/// One vet permission in the picker card: empty circle when off, filled check when on.
private struct VetPermissionRow: View {
    let permission: VetPermission
    let isSelected: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(permission.symbol)
                    .font(.system(size: 20))
                    .foregroundStyle(Color.marlowOrange)
                    .frame(width: 30)
                VStack(alignment: .leading, spacing: 2) {
                    Text(permission.label).font(.marlow(.callout, .semibold)).foregroundStyle(.primary)
                    Text(permission.detail).font(.marlowSecondary(.subhead)).foregroundStyle(Color.textSecondary)
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 0)
                Image(isSelected ? "check-circle" : "circle")
                    .font(.system(size: 22))
                    .foregroundStyle(isSelected ? Color.marlowOrange : Color(.systemGray3))
                    .instantSelection()
            }
            .formRow()
            .contentShape(Rectangle())
        }
        .buttonStyle(InstantSelectStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        // Only the row that becomes selected plays it, so a change gives one haptic.
        .marlowFeedback(trigger: isSelected) { _, new in new ? .marlowSelect : nil }
    }
}

/// The pet's vet permission as a card: icon, the choice, and what it means. On Emergency info.
struct VetPermissionCard: View {
    let permission: VetPermission

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 12) {
                Image(permission.symbol)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Color.marlowGreen)
                    .frame(width: 28)
                VStack(alignment: .leading, spacing: 2) {
                    Text(permission.label).font(.marlow(.subhead, .semibold))
                    Text(permission.detail).font(.marlowSecondary(.subhead))
                        .foregroundStyle(Color.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.marlowGreen.opacity(0.1), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

// MARK: - Emergency contacts

/// Adding and removing emergency contacts, in the pet's edit sheet.
struct EmergencyContactsFields: View {
    @Binding var contacts: [PetContact]
    @State private var name = ""
    @State private var phone = ""

    var body: some View {
        FormGroup("Emergency contacts") {
            ForEach(Array(contacts.enumerated()), id: \.offset) { index, contact in
                HStack(spacing: 12) {
                    InitialsAvatar(name: contact.name, size: 36)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(contact.name).font(.marlow(.callout, .semibold))
                        Text(contact.phone)
                            .font(.marlowSecondary(.subhead))
                            .foregroundStyle(Color.textSecondary)
                    }
                    Spacer()
                    Button {
                        withAnimation(.marlowMoveOrFade) { _ = contacts.remove(at: index) }
                    } label: {
                        Image("cross-circle").font(.system(size: 18)).foregroundStyle(Color.textTertiary)
                            .frame(width: 44, height: 44)
                    }
                    .buttonStyle(PressableStyle())
                    .accessibilityLabel("Remove \(contact.name)")
                }
            }
            TextField("Name", text: $name).textContentType(.name).fieldStyle()
            TextField("Phone", text: $phone).keyboardType(.phonePad).textContentType(.telephoneNumber).fieldStyle()
            Button("Add contact", action: add)
                .font(.marlow(.callout, .semibold))
                .foregroundStyle(Color.controlInk)
                .buttonStyle(.glass)
                .controlSize(.large)
                .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty || phone.filter(\.isNumber).isEmpty)
        }
    }

    private func add() {
        withAnimation(.marlowMoveOrFade) {
            contacts.append(PetContact(name: name.trimmingCharacters(in: .whitespaces),
                                       relation: "",
                                       phone: phone.trimmingCharacters(in: .whitespaces)))
        }
        name = ""; phone = ""
    }
}

// MARK: - Getting in

/// The filled-in Getting in details as rows, for a pet's profile or the shared set on the Me tab.
struct HomeAccessRows: View {
    let home: HomeAccess
    /// Off on the pet profile, where the card's header carries the icon.
    var showsIcons = true

    var body: some View {
        if !home.address.isEmpty {
            KeyValueRow(symbol: icon("map-pin"), label: "Address", value: home.address, copyable: true)
        }
        if !home.entry.isEmpty {
            KeyValueRow(symbol: icon("door-closed"), label: "Entry", value: home.entry)
        }
        if !home.code.isEmpty {
            KeyValueRow(symbol: icon("lock"), label: "Lockbox code", value: home.code, secret: true)
        }
        if !home.wifiName.isEmpty {
            KeyValueRow(symbol: icon("wifi"), label: "Wi-Fi", value: home.wifiName)
        }
        if !home.wifiPassword.isEmpty {
            KeyValueRow(symbol: icon("key"), label: "Wi-Fi password", value: home.wifiPassword, secret: true, copyable: true)
        }
        if !home.notes.isEmpty {
            KeyValueRow(symbol: icon("note"), label: "Notes", value: home.notes)
        }
    }

    private func icon(_ name: String) -> String? { showsIcons ? name : nil }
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
        TextField("Alarm, parking, trash day…", text: $home.notes, axis: .vertical)
            .lineLimit(4...10)
            .labeledField("Other notes")
    }
}

/// Edits the Getting in details your pets share. A pet with its own value for a field keeps it.
struct EditSharedHomeSheet: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var draft = HomeAccess(petID: PetID())
    @State private var loaded = false

    var body: some View {
        NavigationStack {
            SheetForm {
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
                        let draft = draft.trimmed
                        Task { await store.saveSharedHome(draft) }
                        dismiss()
                    }
                    .tint(Color.marlowOrange)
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
