import SwiftUI

/// Leaving a pet's care team (caretakers and co-owners) or deleting the pet (the owner).
enum PetRemoval: Identifiable {
    case leave(Pet)
    case delete(Pet)

    var id: String {
        switch self {
        case .leave(let pet): "leave-\(pet.id)"
        case .delete(let pet): "delete-\(pet.id)"
        }
    }

    var pet: Pet {
        switch self {
        case .leave(let pet), .delete(let pet): pet
        }
    }

}

/// The confirmations behind leaving and deleting. Leaving asks once. Deleting asks twice: a dialog
/// that spells out what's lost, then an alert where the pet's name has to be typed before Delete
/// turns on, so a stray tap can't wipe a pet.
struct PetRemovalConfirmation: ViewModifier {
    @Environment(AppStore.self) private var store
    @Binding var removal: PetRemoval?
    /// Runs after the pet is gone or left, e.g. to dismiss the sheet it was opened from.
    var onDone: () -> Void = {}

    /// The pet waiting on the type-its-name check, after the first delete dialog.
    @State private var typingFor: Pet?
    @State private var typedName = ""

    func body(content: Content) -> some View {
        content
            .confirmationDialog(title, isPresented: isAsking, titleVisibility: .visible, presenting: removal) { removal in
                switch removal {
                case .leave(let pet):
                    Button("Leave care team", role: .destructive) {
                        store.leavePet(pet.id)
                        onDone()
                    }
                case .delete(let pet):
                    Button("Delete \(pet.name)", role: .destructive) {
                        typedName = ""
                        typingFor = pet
                    }
                }
                Button("Cancel", role: .cancel) {}
            } message: { removal in
                switch removal {
                case .leave(let pet):
                    Text("You’ll lose access to \(pet.name)’s routine, updates and home details, and be signed out. \(store.ownerName) will need to invite you again.")
                case .delete(let pet):
                    Text("\(pet.name)’s routine, history and care team will be removed for everyone. This can’t be undone.")
                }
            }
            .alert("Type \u{201C}\(typingFor?.name ?? "")\u{201D} to delete",
                   isPresented: Binding(get: { typingFor != nil }, set: { if !$0 { typingFor = nil } }),
                   presenting: typingFor) { pet in
                TextField(pet.name, text: $typedName)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                Button("Delete", role: .destructive) {
                    guard matches(pet) else { return }
                    withAnimation(.boubaMove) { store.deletePet(pet.id) }
                    onDone()
                }
                .disabled(!matches(pet))
                Button("Cancel", role: .cancel) {}
            } message: { pet in
                Text("Everyone on \(pet.name)’s care team loses access.")
            }
    }

    private var title: String {
        switch removal {
        case .leave(let pet): "Leave \(pet.name)’s care team?"
        case .delete(let pet): "Delete \(pet.name)?"
        case nil: ""
        }
    }

    private var isAsking: Binding<Bool> {
        Binding(get: { removal != nil }, set: { if !$0 { removal = nil } })
    }

    private func matches(_ pet: Pet) -> Bool {
        typedName.trimmingCharacters(in: .whitespaces).localizedCaseInsensitiveCompare(pet.name) == .orderedSame
    }
}

extension View {
    func petRemovalConfirmation(_ removal: Binding<PetRemoval?>, onDone: @escaping () -> Void = {}) -> some View {
        modifier(PetRemovalConfirmation(removal: removal, onDone: onDone))
    }
}

/// One of the app's icons drawn in red ahead of time: a menu recolors template images itself, which
/// leaves a destructive item's icon black beside its red title.
func redMenuIcon(_ name: String) -> UIImage {
    let config = UIImage.SymbolConfiguration(pointSize: 17, weight: .regular)
    return UIImage(named: name, in: nil, with: config)?
        .withTintColor(.systemRed, renderingMode: .alwaysOriginal) ?? UIImage()
}

/// The Leave or Delete item for a pet's menu. Deleting the only pet is off, with the reason underneath.
struct PetRemovalMenuItem: View {
    @Environment(AppStore.self) private var store
    let pet: Pet
    let action: (PetRemoval) -> Void

    var body: some View {
        if store.isOwner {
            Button(role: .destructive) { action(.delete(pet)) } label: {
                Label { Text("Delete pet") } icon: { Image(uiImage: redMenuIcon("trash-line")) }
                if store.pets.count < 2 { Text("Your only pet can’t be deleted") }
            }
            .disabled(store.pets.count < 2)
        } else {
            Button(role: .destructive) { action(.leave(pet)) } label: {
                Label { Text("Leave care team") } icon: { Image(uiImage: redMenuIcon("sign-out-line")) }
            }
        }
    }
}
