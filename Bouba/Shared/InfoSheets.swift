import SwiftUI

// MARK: - Emergency

struct EmergencySheet: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var showEdit = false

    var body: some View {
        let pet = store.pet

        NavigationStack {
            Group {
                if isEmpty(pet) {
                    emptyState(pet)
                } else {
                    details(pet)
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", icon: "cross") { dismiss() }
                }
            }
            .sheet(isPresented: $showEdit) { EditPetSheet(pet: pet, openingTo: .emergency).solidSheet() }
        }
    }

    /// Nothing a sitter could use in an emergency: no vet, medical notes, foods to avoid or extra contacts.
    private func isEmpty(_ pet: Pet) -> Bool {
        !hasVet(pet) && pet.medical.isEmpty && pet.mustNotEat.isEmpty
            && !(HiddenFeature.vetPermission && store.mockVetPermissions[pet.id] != nil)
            && !(HiddenFeature.emergencyContacts && !(store.mockContacts[pet.id] ?? []).isEmpty)
    }

    /// The red emergency square with a question mark on its corner, a line on what's missing,
    /// and for an owner a gray Add info button that opens Edit on its Emergency info page.
    private func emptyState(_ pet: Pet) -> some View {
        VStack(spacing: 0) {
            EmergencyIcon()
                .overlay(alignment: .bottomTrailing) {
                    Image("question-circle")
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundStyle(Color.textSecondary)
                        // A ring of the sheet's color cuts the badge out of the square.
                        .background(Color.surface, in: Circle().inset(by: -3))
                        .offset(x: 8, y: 8)
                }
                .padding(.bottom, 24)
                .accessibilityHidden(true)
            Text("No emergency info")
                .boubaFont(.title2)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)
            Text(store.isOwner
                 ? "Add vet contact and instructions just in case!"
                 : "\(pet.name)'s owners haven't added a vet or instructions yet.")
                .font(.boubaSecondary(.body))
                .foregroundStyle(Color.textSecondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
                .padding(.horizontal, 24)
            if store.isOwner {
                PrimaryButton(title: "Add info", size: .regular, icon: "plus",
                              tint: Color(.systemGray5), foreground: .primary) { showEdit = true }
                    .fixedSize()
                    .padding(.top, 24)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func details(_ pet: Pet) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 14) {
                    EmergencyIcon()
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Emergency info").boubaFont(.title)
                        Text("If something's wrong with \(pet.name)")
                            .font(.boubaSecondary(.body))
                            .foregroundStyle(Color.textSecondary)
                    }
                }

                if hasVet(pet) {
                    // No heading: the clinic row inside says what this card is.
                    InfoCard(title: "") {
                        if !pet.vetClinic.isEmpty {
                            KeyValueRow(symbol: "cross-box", label: "Clinic", value: pet.vetClinic)
                        }
                        if !pet.vetAddress.isEmpty {
                            KeyValueRow(symbol: "map-pin", label: "Address", value: pet.vetAddress, copyable: true)
                        }

                        if let url = telURL(pet.vetPhone), !pet.vetPhone.isEmpty {
                            Link(destination: url) {
                                Label("Call \(pet.vetPhone)", image: "phone-line")
                                    .font(.bouba(.title3))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 6)
                            }
                            .buttonStyle(.glassProminent)
                            .tint(Color.dangerText)
                            .controlSize(.large)
                        }
                    }
                }
                // MOCK DATA: on this phone only (AppStore.mockVetPermissions).
                if HiddenFeature.vetPermission, let permission = store.mockVetPermissions[pet.id] {
                    VetPermissionCard(permission: permission)
                }

                // MOCK DATA: contacts besides the owners (HiddenFeature.emergencyContacts).
                EmergencyContactsCard(petID: pet.id)

                // The pet's other owners, to reach if something's wrong.
                let owners = store.team(of: pet.id).filter { $0.role == .owner && $0.isJoined && $0.id != store.me?.id }
                if !owners.isEmpty {
                    InfoCard(title: owners.count == 1 ? "Owner" : "Owners") {
                        ForEach(owners) { owner in
                            HStack(spacing: 12) {
                                InitialsAvatar(person: owner.person, size: 40)
                                Text(owner.person.displayName).font(.bouba(.callout, .semibold))
                                Spacer()
                                if let phone = owner.person.phone {
                                    HStack(spacing: 8) {
                                        contactButton("message", label: "Text \(owner.person.displayName)", url: URL(string: "sms:\(phone.e164)"))
                                        contactButton("phone", label: "Call \(owner.person.displayName)", url: URL(string: "tel:\(phone.e164)"))
                                    }
                                }
                            }
                        }
                    }
                }

                if !pet.medical.isEmpty {
                    InfoCard(title: "Medical notes") {
                        Text(pet.medical).font(.bouba(.callout))
                    }
                }

                if !pet.mustNotEat.isEmpty {
                    InfoCard(title: "Must not eat") {
                        FlowLayout {
                            ForEach(pet.mustNotEat, id: \.self) { Tag(text: $0, color: .dangerText, symbol: "cross-circle", fillOpacity: 1, fill: .redTintFill) }
                        }
                    }
                }
            }
            .padding(20)
        }
    }

    private func hasVet(_ pet: Pet) -> Bool {
        !pet.vetClinic.isEmpty || !pet.vetPhone.isEmpty || !pet.vetAddress.isEmpty
    }

    /// A round gray button that texts or calls a contact. The number itself stays off screen.
    @ViewBuilder
    private func contactButton(_ icon: String, label: String, url: URL?) -> some View {
        if let url {
            Link(destination: url) {
                Image(icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Color.textSecondary)
                    .frame(width: 44, height: 44)
                    .background(Color.fieldFill, in: Circle())
                    .contentShape(Circle())
            }
            .buttonStyle(PressableStyle())
            .accessibilityLabel(label)
        }
    }
}

/// The emergency warning in white on a red rounded square, heading Emergency info and its empty state.
private struct EmergencyIcon: View {
    var body: some View {
        Image("warning")
            .font(.system(size: 26))
            .foregroundStyle(.white)
            .frame(width: 58, height: 58)
            .background(Color.red, in: RoundedRectangle(cornerRadius: 17, style: .continuous))
    }
}
