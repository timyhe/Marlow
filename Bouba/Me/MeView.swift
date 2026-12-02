import SwiftUI
import PhotosUI

struct MeView: View {
    @Environment(AppStore.self) private var store
    @State private var showInvites = false
    @State private var showEditProfile = false
    @State private var confirmSignOut = false
    @State private var confirmDelete = false
    @State private var deleting = false

    var body: some View {
        NavigationStack {
            List {
              // White page with gray rows, instead of the default gray page with white rows.
              Group {
                Section {
                    Button { showEditProfile = true } label: {
                        HStack(spacing: 14) {
                            if let me = store.me {
                                InitialsAvatar(person: me, size: 58)
                            }
                            VStack(alignment: .leading, spacing: 2) {
                                Text(store.me?.displayName ?? "").font(.bouba(.title2))
                                if let phone = store.me?.phone {
                                    Text(phone.formatted)
                                        .font(.boubaSecondary(.body))
                                        .foregroundStyle(Color.textSecondary)
                                }
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(.tertiary)
                        }
                        .padding(.vertical, 4)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint("Edit your name and photo")
                }

                Section {
                    ForEach(store.pets) { pet in
                        Button {
                            store.selectedPetID = pet.id
                        } label: {
                            // Avatar matches the list's icon size, and the 16pt gap puts the names on the
                            // same edge as "Invites" below.
                            HStack(spacing: 16) {
                                PetAvatar(pet: pet, size: 24)
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(pet.name).font(.bouba(.callout, .semibold))
                                    Text("\(store.isOwner(of: pet.id) ? "Owner" : "Sitter") · \(pet.subtitle)")
                                        .font(.boubaSecondary(.subhead))
                                        .foregroundStyle(Color.textSecondary)
                                }
                                .alignmentGuide(.listRowSeparatorLeading) { $0[.leading] }
                                Spacer()
                                Image(systemName: "checkmark")
                                    .foregroundStyle(Color.boubaOrange)
                                    .opacity(pet.id == store.pet.id ? 1 : 0)
                                    .instantSelection()
                                    .accessibilityHidden(pet.id != store.pet.id)
                            }
                        }
                        .tint(Color.primary)
                        .boubaFeedback(trigger: store.selectedPetID) { _, new in new == pet.id ? .boubaSelect : nil }
                    }
                    Button { showInvites = true } label: {
                        HStack {
                            Label("Invites", systemImage: "envelope")
                            Spacer()
                            if !store.invites.isEmpty {
                                Text("\(store.invites.count)")
                                    .font(.bouba(.footnote, .semibold))
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 8)
                                    .frame(minWidth: 22, minHeight: 22)
                                    .background(Color.boubaOrange, in: Capsule())
                            }
                        }
                    }
                } header: {
                    header("Pets")
                }

                Section {
                    Button(role: .destructive) {
                        confirmSignOut = true
                    } label: {
                        Label("Sign out", systemImage: "rectangle.portrait.and.arrow.right")
                            .foregroundStyle(Color.red)
                    }
                    Button(role: .destructive) {
                        confirmDelete = true
                    } label: {
                        HStack {
                            Label("Delete account", systemImage: "trash")
                                .foregroundStyle(Color.red)
                            Spacer()
                            if deleting { ProgressView() }
                        }
                    }
                    .disabled(deleting)
                }
              }
              .listRowBackground(Color.fieldFill)
            }
            .scrollContentBackground(.hidden)
            .background(Color(.systemBackground))
            .navigationTitle("Me")
            .refreshable { await store.reload() }
            .confirmationDialog("Sign out of Bouba?", isPresented: $confirmSignOut, titleVisibility: .visible) {
                Button("Sign out", role: .destructive) { Task { await store.signOut() } }
            }
            .confirmationDialog("Delete your account?", isPresented: $confirmDelete, titleVisibility: .visible) {
                Button("Delete account", role: .destructive) {
                    deleting = true
                    Task {
                        await store.deleteAccount()
                        deleting = false
                    }
                }
            } message: {
                Text("Pets only you own are deleted with their routines and history. You leave every other pet's team. This can\u{2019}t be undone.")
            }
            .sheet(isPresented: $showInvites) {
                NavigationStack {
                    InvitesView(onFinish: { showInvites = false })
                        .toolbar {
                            ToolbarItem(placement: .cancellationAction) {
                                Button("Close", systemImage: "xmark") { showInvites = false }
                            }
                        }
                }
                .solidSheet()
            }
            .sheet(isPresented: $showEditProfile) {
                EditProfileSheet().solidSheet()
            }
        }
    }

    private func header(_ text: String) -> some View {
        Text(text).formHeaderStyle()
    }
}

// MARK: - Edit profile

struct EditProfileSheet: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var photoItem: PhotosPickerItem?
    @State private var photo: UIImage?
    @State private var saving = false
    @State private var error: String?
    @State private var loaded = false

    private var trimmed: String { name.trimmingCharacters(in: .whitespaces) }

    var body: some View {
        let color = store.me?.color ?? .boubaOrange
        let photoPath = store.me?.photoPath
        NavigationStack {
            Form {
                Section {
                    HStack {
                        Spacer()
                        PhotosPicker(selection: $photoItem, matching: .images) {
                            VStack(spacing: 8) {
                                InitialsAvatar(name: trimmed.isEmpty ? "?" : trimmed, color: color,
                                               size: 100, photoPath: photoPath, picked: photo)
                                Text("Change photo").font(.bouba(.footnote, .semibold))
                            }
                        }
                        .buttonStyle(.plain)
                        Spacer()
                    }
                }
                .listRowBackground(Color.clear)

                Section {
                    TextField("Your name", text: $name).font(.alloInput)
                        .textContentType(.givenName)
                        .textInputAutocapitalization(.words)
                } header: {
                    Text("Name").formHeaderStyle()
                } footer: {
                    if let error {
                        Text(error).font(.bouba(.footnote)).foregroundStyle(Color.dangerText)
                    } else {
                        Text("Everyone you care for pets with sees this.").formFooterStyle()
                    }
                }
            }
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", systemImage: "xmark") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    if saving {
                        ProgressView()
                    } else {
                        Button("Save", systemImage: "checkmark", action: save)
                            .disabled(trimmed.isEmpty)
                    }
                }
            }
            .onAppear {
                guard !loaded else { return }
                name = store.myName
                loaded = true
            }
            .onChange(of: photoItem) { _, item in
                guard let item else { return }
                Task {
                    if let data = try? await item.loadTransferable(type: Data.self),
                       let image = UIImage(data: data) {
                        photo = image
                    }
                }
            }
        }
    }

    private func save() {
        saving = true
        error = nil
        Task {
            do {
                try await store.updateProfile(name: trimmed, photo: photo)
                dismiss()
            } catch {
                self.error = error.localizedDescription
            }
            saving = false
        }
    }
}
