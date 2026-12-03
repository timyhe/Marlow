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
                    if let permission = pet.vetPermission {
                        VetPermissionCard(permission: permission)
                    }

                    EmergencyContactsCard(contacts: pet.contacts)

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
                                        ContactButtons(name: owner.person.displayName, phone: phone.e164)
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
}
