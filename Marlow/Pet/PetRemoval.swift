import SwiftUI

/// Leaving a pet's care team (sitters) or deleting the pet (owners).
enum PetRemoval: Identifiable {
    case leave(Pet)
    case delete(Pet)

    /// What you can do to a pet: an owner deletes it, a sitter leaves it.
    @MainActor static func `for`(_ pet: Pet, in store: AppStore) -> PetRemoval {
        store.isOwner(of: pet.id) ? .delete(pet) : .leave(pet)
    }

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

    var title: String {
        switch self {
        case .leave: "Leave care team"
        case .delete(let pet): "Delete \(pet.name)"
        }
    }

    var icon: String {
        switch self {
        case .leave: "sign-out"
        case .delete: "trash"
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
    /// Runs the delete, for a screen that wants to play its list row's exit before the pet goes.
    /// Deletes straight away when nil.
    var deletePet: (@MainActor (Pet) async -> Void)?

    /// The pet waiting on the type-its-name check, after the first delete dialog.
    @State private var typingFor: Pet?
    @State private var typedName = ""

    func body(content: Content) -> some View {
        content
            .confirmationDialog(title, isPresented: isAsking, titleVisibility: .visible, presenting: removal) { removal in
                switch removal {
                case .leave(let pet):
                    Button("Leave care team", role: .destructive) {
                        if let me = store.me?.id {
                            Task { await store.remove(me, from: pet.id) }
                        }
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
                    Text("You’ll stop seeing \(pet.name)’s routine. An owner will need to invite you again.")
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
                    Task {
                        if let deletePet { await deletePet(pet) } else { await store.deletePet(pet.id) }
                    }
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
    /// - Parameter deletePet: runs the delete, so a list can play its row's exit first.
    func petRemovalConfirmation(_ removal: Binding<PetRemoval?>,
                                onDone: @escaping () -> Void = {},
                                deletePet: (@MainActor (Pet) async -> Void)? = nil) -> some View {
        modifier(PetRemovalConfirmation(removal: removal, onDone: onDone, deletePet: deletePet))
    }
}

/// One of the app's icons drawn in red ahead of time: a menu recolors template images itself, which
/// leaves a destructive item's icon black beside its red title.
func redMenuIcon(_ name: String) -> UIImage {
    let config = UIImage.SymbolConfiguration(pointSize: 17, weight: .regular)
    return UIImage(named: name, in: nil, with: config)?
        .withTintColor(.systemRed, renderingMode: .alwaysOriginal) ?? UIImage()
}

/// The Leave or Delete item for a pet's menu.
struct PetRemovalMenuItem: View {
    @Environment(AppStore.self) private var store
    let pet: Pet
    let action: (PetRemoval) -> Void

    var body: some View {
        let removal = PetRemoval.for(pet, in: store)
        Button(role: .destructive) { action(removal) } label: {
            Label { Text(removal.title) } icon: { Image(uiImage: redMenuIcon(removal.icon + "-line")) }
        }
    }
}
