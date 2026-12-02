import SwiftUI
import PhotosUI

/// Everything a caretaker needs to know: personality, food rules, vet, and who's on the team.
/// Owners edit it and manage the team from here.
struct PetProfileView: View {
    @Environment(AppStore.self) private var store
    @State private var showEdit = false
    @State private var showInvite = false
    @State private var selectedMember: Member?
    @State private var showMeet = false

    var body: some View {
        let pet = store.pet

        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    header(pet)

                    if !pet.notes.isEmpty {
                        InfoCard(title: "About \(pet.name)") {
                            ForEach(Array(pet.notes.enumerated()), id: \.offset) { _, note in
                                KeyValueRow(symbol: "info.circle.fill", label: note.title, value: note.body)
                            }
                        }
                    }

                    if !pet.mustNotEat.isEmpty {
                        InfoCard(title: "Must not eat") {
                            FlowLayout {
                                ForEach(pet.mustNotEat, id: \.self) { Tag(text: $0, color: .dangerText, symbol: "xmark") }
                            }
                        }
                    }

                    if hasVetInfo(pet) {
                        InfoCard(title: "Vet & medical") {
                            if !pet.vetClinic.isEmpty {
                                KeyValueRow(symbol: "stethoscope", label: "Vet", value: pet.vetClinic)
                            }
                            if !pet.vetPhone.isEmpty {
                                KeyValueRow(symbol: "phone.fill", label: "Vet phone", value: pet.vetPhone, copyable: true)
                            }
                            if !pet.vetAddress.isEmpty {
                                KeyValueRow(symbol: "mappin.and.ellipse", label: "Vet address", value: pet.vetAddress, copyable: true)
                            }
                            if !pet.medical.isEmpty {
                                KeyValueRow(symbol: "heart.text.square.fill", label: "Medical notes", value: pet.medical)
                            }
                        }
                    }

                    teamCard(pet)

                    if !store.isOwner {
                        Button { showMeet = true } label: {
                            Label("Replay \u{201C}Meet \(pet.name)\u{201D}", systemImage: "rectangle.stack.fill")
                        }
                        .buttonStyle(CardButtonStyle())
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 40)
            }
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showEdit) { EditPetSheet(pet: pet).solidSheet() }
            .sheet(isPresented: $showInvite) { InviteCaretakerSheet(pet: pet).solidSheet() }
            .sheet(item: $selectedMember) { member in MemberSheet(petID: pet.id, personID: member.id).solidSheet() }
            .fullScreenCover(isPresented: $showMeet) {
                NavigationStack { MeetThePetView(petID: pet.id, onFinish: { showMeet = false }) }
            }
        }
    }

    private func hasVetInfo(_ pet: Pet) -> Bool {
        ![pet.vetClinic, pet.vetPhone, pet.vetAddress, pet.medical].allSatisfy(\.isEmpty)
    }

    /// A card with name, breed and two basics on the left and the photo on the right.
    private func header(_ pet: Pet) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(pet.name).boubaFont(.title2)
                        .accessibilityAddTraits(.isHeader)
                    Text(pet.breed.isEmpty ? pet.species.label : pet.breed)
                        .font(.boubaSecondary(.body))
                        .foregroundStyle(Color.textSecondary)
                }
                // Side by side when they fit beside the photo, stacked when they don't
                // (larger text sizes).
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 8) { pills(pet) }
                    VStack(alignment: .leading, spacing: 8) { pills(pet) }
                }
            }
            Spacer(minLength: 0)
            avatar(pet)
        }
        .card(padding: 20)
    }

    @ViewBuilder private func pills(_ pet: Pet) -> some View {
        basic("birthday.cake.fill", "\(pet.ageYears) year\(pet.ageYears == 1 ? "" : "s") old", label: "Age")
        basic("ruler.fill", "Size \(pet.size.short)", label: "Size \(pet.size.label)")
    }

    /// The photo, with a small gray pencil badge in the corner for owners.
    private func avatar(_ pet: Pet) -> some View {
        PetAvatar(pet: pet, size: 76, ring: false)
            .overlay(alignment: .bottomTrailing) {
                if store.isOwner {
                    Button { showEdit = true } label: {
                        Image(systemName: "pencil")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(Color.primary)
                            .frame(width: 34, height: 34)
                            .background(Color.fieldFill, in: Circle())
                            .overlay(Circle().strokeBorder(Color(.systemBackground), lineWidth: 3))
                            // A 44pt tap target around the 34pt badge.
                            .frame(width: 44, height: 44)
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .offset(x: 10, y: 8)
                    .accessibilityLabel("Edit \(pet.name)'s photo and details")
                }
            }
    }

    /// A small gray pill with gray icon and text, e.g. a cake and "8 years old".
    private func basic(_ symbol: String, _ text: String, label: String) -> some View {
        HStack(spacing: 4) {
            Image(systemName: symbol).font(.system(size: 11, weight: .semibold))
            Text(text).font(.bouba(.footnote, .medium))
        }
        .foregroundStyle(Color.textSecondary)
        .fixedSize()
        .padding(.horizontal, 9)
        .frame(minHeight: 26)
        .background(Color.fieldFill, in: Capsule())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label == "Age" ? text : label)
    }

    /// Everyone on the team. Owners can open anyone to change their role or remove them; anyone
    /// can open themselves to leave.
    private func teamCard(_ pet: Pet) -> some View {
        InfoCard(title: "Care team") {
            ForEach(store.team(of: pet.id)) { member in
                let isMe = member.id == store.me?.id
                let canOpen = store.isOwner || isMe
                Button { selectedMember = member } label: {
                    HStack(spacing: InfoCardMetrics.gap) {
                        InitialsAvatar(person: member.person, size: InfoCardMetrics.iconColumn)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(isMe ? "\(member.person.displayName) (you)" : member.person.displayName)
                                .font(.bouba(.callout, .semibold))
                            Text(member.role.label)
                                .font(.boubaSecondary(.subhead))
                                .foregroundStyle(Color.textSecondary)
                        }
                        Spacer()
                        if !member.isJoined {
                            StatusBadge(text: "Invited")
                        }
                        if canOpen {
                            Image(systemName: "chevron.right")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(.tertiary)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(!canOpen)
            }
            if store.isOwner {
                Divider()
                Button { showInvite = true } label: {
                    HStack(spacing: InfoCardMetrics.gap) {
                        Image(systemName: "plus")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(Color.primary)
                            .frame(width: InfoCardMetrics.iconColumn, height: InfoCardMetrics.iconColumn)
                            .background(Color.fieldFill, in: Circle())
                        Text("Invite someone").font(.bouba(.callout, .semibold))
                        Spacer()
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }
}

// MARK: - Edit profile

struct EditPetSheet: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var draft: Pet
    @State private var age: Int
    private let originalAge: Int
    @State private var photoItem: PhotosPickerItem?
    @State private var photo: UIImage?
    @State private var newAvoid = ""
    @State private var confirmDelete = false

    init(pet: Pet) {
        _draft = State(initialValue: pet)
        _age = State(initialValue: pet.ageYears)
        originalAge = pet.ageYears
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        Spacer()
                        PhotosPicker(selection: $photoItem, matching: .images) {
                            VStack(spacing: 8) {
                                PetAvatar(pet: draft, size: 100, picked: photo)
                                Text("Change photo").font(.bouba(.footnote, .semibold))
                            }
                        }
                        .buttonStyle(.plain)
                        Spacer()
                    }
                }
                .listRowBackground(Color.clear)

                Section(styledHeader: "Basics") {
                    TextField("Name", text: $draft.name).font(.alloInput)
                    Picker("Species", selection: $draft.species) {
                        ForEach(Species.choices, id: \.self) { Label($0.label, systemImage: $0.symbol).tag($0) }
                    }
                    TextField("Breed", text: $draft.breed).font(.alloInput)
                    Stepper("Age: \(age) yr\(age == 1 ? "" : "s")", value: $age, in: 0...30)
                    Picker("Size", selection: $draft.size) {
                        ForEach(PetSize.choices, id: \.self) { Text($0.label).tag($0) }
                    }
                    .pickerStyle(.segmented)
                }

                Section(styledHeader: "About") {
                    ForEach(draft.notes.indices, id: \.self) { i in
                        VStack(alignment: .leading, spacing: 4) {
                            TextField("Title", text: $draft.notes[i].title).font(.bouba(.callout, .semibold))
                            TextField("Details", text: $draft.notes[i].body, axis: .vertical).font(.alloInput)
                                .foregroundStyle(Color.textSecondary)
                        }
                    }
                    .onDelete { draft.notes.remove(atOffsets: $0) }
                    Button("Add note", systemImage: "plus") {
                        draft.notes.append(PetNote(title: "", body: ""))
                    }
                }

                Section(styledHeader: "Must not eat") {
                    if !draft.mustNotEat.isEmpty {
                        FlowLayout {
                            ForEach(draft.mustNotEat, id: \.self) { item in
                                Chip(label: item, symbol: "xmark", isSelected: true, tint: .dangerText, selectedText: .dangerText) {
                                    withAnimation { draft.mustNotEat.removeAll { $0 == item } }
                                }
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    HStack {
                        TextField("Add a food", text: $newAvoid).font(.alloInput)
                            .onSubmit(addAvoid)
                        Button("Add", action: addAvoid)
                            .disabled(newAvoid.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                }

                Section {
                    TextField("Vet clinic", text: $draft.vetClinic).font(.alloInput)
                    TextField("Vet phone", text: $draft.vetPhone).font(.alloInput)
                        .keyboardType(.phonePad)
                    TextField("Vet address", text: $draft.vetAddress).font(.alloInput)
                    TextField("Medical notes", text: $draft.medical, axis: .vertical).font(.alloInput)
                } header: {
                    Text("Vet & medical").formHeaderStyle()
                } footer: {
                    Text("Caretakers see this from the \(Image(systemName: "exclamationmark.triangle")) button on the Activity screen.").formFooterStyle()
                }

                Section {
                    Button("Delete \(draft.name.isEmpty ? "pet" : draft.name)", role: .destructive) {
                        confirmDelete = true
                    }
                } footer: {
                    Text("Deletes the profile, routine and history for everyone on the team.").formFooterStyle()
                }
            }
            .navigationTitle("Edit \(draft.name)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", systemImage: "xmark") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", systemImage: "checkmark", action: save)
                        .disabled(draft.name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .confirmationDialog("Delete \(draft.name)?", isPresented: $confirmDelete, titleVisibility: .visible) {
                Button("Delete \(draft.name)", role: .destructive) {
                    let id = draft.id
                    dismiss()
                    Task { await store.deletePet(id) }
                }
            } message: {
                Text("Everyone on the team loses the profile, routine and history. This can\u{2019}t be undone.")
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
        var pet = draft
        pet.name = pet.name.trimmingCharacters(in: .whitespaces)
        pet.breed = pet.breed.trimmingCharacters(in: .whitespaces)
        // Untitled, empty notes are left out rather than saved blank.
        pet.notes = pet.notes
            .map { PetNote(title: $0.title.trimmingCharacters(in: .whitespaces), body: $0.body.trimmingCharacters(in: .whitespacesAndNewlines)) }
            .filter { !$0.title.isEmpty || !$0.body.isEmpty }
        // Only a changed age moves the birthday, so an untouched one keeps its month.
        if age != originalAge { pet.bornOn = Pet.bornOn(yearsAgo: age, in: pet.zone) }
        let photo = photo
        dismiss()
        Task { await store.updatePet(pet, photo: photo) }
    }

    private func addAvoid() {
        let trimmed = newAvoid.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty, !draft.mustNotEat.contains(trimmed) else { newAvoid = ""; return }
        withAnimation { draft.mustNotEat.append(trimmed) }
        newAvoid = ""
    }
}
