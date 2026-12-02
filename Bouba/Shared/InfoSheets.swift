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
                        Image(systemName: "exclamationmark.triangle.fill")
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
                        InfoCard(title: pet.vetClinic.isEmpty ? "Vet" : pet.vetClinic) {
                            if !pet.vetAddress.isEmpty {
                                KeyValueRow(symbol: "mappin.and.ellipse", label: "Address", value: pet.vetAddress, copyable: true)
                            }
                            if let url = telURL(pet.vetPhone), !pet.vetPhone.isEmpty {
                                Link(destination: url) {
                                    Label("Call \(pet.vetPhone)", systemImage: "phone.fill")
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

                    let owners = store.team(of: pet.id).filter { $0.role == .owner && $0.isJoined && $0.id != store.me?.id }
                    if !owners.isEmpty {
                        InfoCard(title: owners.count == 1 ? "Owner" : "Owners") {
                            ForEach(owners) { owner in
                                HStack(spacing: 12) {
                                    InitialsAvatar(person: owner.person, size: 40)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(owner.person.displayName).font(.bouba(.callout, .semibold))
                                        if let phone = owner.person.phone {
                                            Text(phone.formatted)
                                                .font(.boubaSecondary(.callout))
                                                .foregroundStyle(Color.textSecondary)
                                        }
                                    }
                                    Spacer()
                                    if let phone = owner.person.phone, let url = URL(string: "tel:\(phone.e164)") {
                                        Link(destination: url) {
                                            Image(systemName: "phone.fill")
                                                .font(.system(size: 14, weight: .semibold))
                                                .foregroundStyle(Color.textSecondary)
                                                .frame(width: 44, height: 44)
                                                .contentShape(Rectangle())
                                        }
                                        .buttonStyle(.borderless)
                                        .accessibilityLabel("Call \(owner.person.displayName)")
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
                                ForEach(pet.mustNotEat, id: \.self) { Tag(text: $0, color: .dangerText, symbol: "xmark") }
                            }
                        }
                    }
                }
                .padding(20)
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", systemImage: "xmark") { dismiss() }
                }
            }
        }
    }

    private func hasVet(_ pet: Pet) -> Bool {
        !pet.vetClinic.isEmpty || !pet.vetPhone.isEmpty || !pet.vetAddress.isEmpty
    }
}
