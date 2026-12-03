import SwiftUI

// MARK: - Emergency

struct EmergencySheet: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let pet = store.pet

        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack(spacing: 14) {
                        Image("warning")
                            .font(.system(size: 26))
                            .foregroundStyle(.white)
                            .frame(width: 58, height: 58)
                            .background(Color.red, in: RoundedRectangle(cornerRadius: 17, style: .continuous))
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
                                ForEach(pet.mustNotEat, id: \.self) { Tag(text: $0, color: .dangerText, symbol: "cross-circle") }
                            }
                        }
                    }
                }
                .padding(20)
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", icon: "cross") { dismiss() }
                }
            }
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

