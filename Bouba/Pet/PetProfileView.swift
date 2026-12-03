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
    @State private var removal: PetRemoval?

    var body: some View {
        let pet = store.pet

        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    PageTitle("Pet Profile")

                    header(pet)

                    if !pet.notes.isEmpty {
                        InfoCard(title: "About \(pet.name)") {
                            ForEach(Array(pet.notes.enumerated()), id: \.offset) { _, note in
                                KeyValueRow(symbol: "info", label: note.title, value: note.body)
                            }
                        }
                    }

                    if !pet.mustNotEat.isEmpty {
                        InfoCard(title: "Must not eat") {
                            FlowLayout {
                                ForEach(pet.mustNotEat, id: \.self) { Tag(text: $0, color: .dangerText, symbol: "cross-circle") }
                            }
                        }
                    }

                    // MOCK DATA: on this phone only (AppStore.mockHome), so only the owner who typed it sees it.
                    let home = store.mockHome(for: pet.id)
                    if HiddenFeature.homeAccess, store.isOwner && !home.isEmpty {
                        InfoCard(title: "Getting in") {
                            HomeAccessRows(home: home)
                            NoBackendTag(detail: "Caretakers don't see this yet")
                        }
                    }

                    if hasVetInfo(pet) || (HiddenFeature.vetPermission && store.mockVetPermissions[pet.id] != nil) {
                        InfoCard(title: "Vet & medical") {
                            if !pet.vetClinic.isEmpty {
                                KeyValueRow(symbol: "cross-box", label: "Vet", value: pet.vetClinic)
                            }
                            if !pet.vetPhone.isEmpty {
                                KeyValueRow(symbol: "phone", label: "Vet phone", value: pet.vetPhone, copyable: true)
                            }
                            if !pet.vetAddress.isEmpty {
                                KeyValueRow(symbol: "map-pin", label: "Vet address", value: pet.vetAddress, copyable: true)
                            }
                            // MOCK DATA: on this phone only (AppStore.mockVetPermissions).
                            if HiddenFeature.vetPermission, let permission = store.mockVetPermissions[pet.id] {
                                VStack(alignment: .leading, spacing: 6) {
                                    KeyValueRow(symbol: permission.symbol, label: "If something's wrong", value: permission.label)
                                    NoBackendTag()
                                }
                            }
                            if !pet.medical.isEmpty {
                                KeyValueRow(symbol: "first-aid", label: "Medical notes", value: pet.medical)
                            }
                        }
                    }

                    teamCard(pet)

                    if !store.isOwner {
                        Button { showMeet = true } label: {
                            Label("Replay \u{201C}Meet \(pet.name)\u{201D}", image: "card-stack")
                        }
                        .buttonStyle(CardButtonStyle(minHeight: 56))
                    }

                    removeButton(pet)
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 40)
            }
            .background(Color.pageBackground)
            .toolbar(.hidden, for: .navigationBar)
            .tabBarInset()
            .petRemovalConfirmation($removal)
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

    /// Delete for an owner, Leave for a sitter.
    private func removeButton(_ pet: Pet) -> some View {
        let removal = PetRemoval.for(pet, in: store)
        return Button { self.removal = removal } label: {
            // Colored inside the label so the card style's black icon tint doesn't win.
            Label {
                Text(removal.title)
            } icon: {
                Image(removal.icon).foregroundStyle(Color.dangerText)
            }
            .foregroundStyle(Color.dangerText)
        }
        .buttonStyle(CardButtonStyle(minHeight: 56))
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
        basic("cake", "\(pet.ageYears) year\(pet.ageYears == 1 ? "" : "s") old", label: "Age")
        basic("ruler", "Size \(pet.size.short)", label: "Size \(pet.size.label)")
    }

    /// The photo, with a small gray pencil badge in the corner for owners.
    private func avatar(_ pet: Pet) -> some View {
        PetAvatar(pet: pet, size: 76)
            .overlay(alignment: .bottomTrailing) {
                if store.isOwner {
                    Button { showEdit = true } label: {
                        Image("pencil")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(Color.primary)
                            .frame(width: 34, height: 34)
                            .background(Color.fieldFill, in: Circle())
                            .overlay(Circle().strokeBorder(Color(.systemBackground), lineWidth: 3))
                            // A 44pt tap target around the 34pt badge.
                            .frame(width: 44, height: 44)
                            .contentShape(Circle())
                    }
                    .buttonStyle(PressableStyle())
                    .offset(x: 10, y: 8)
                    .accessibilityLabel("Edit \(pet.name)'s photo and details")
                }
            }
    }

    /// A small gray pill with gray icon and text, e.g. a cake and "8 years old".
    private func basic(_ symbol: String, _ text: String, label: String) -> some View {
        HStack(spacing: 4) {
            Image(symbol).font(.system(size: 11, weight: .semibold))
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
                            // MOCK DATA: a sitter's dates show beside their role (AppStore.mockStays).
                            Text([member.role.label, store.mockStay(of: member, on: pet.id)?.summary]
                                    .compactMap { $0 }.joined(separator: " · "))
                                .font(.boubaSecondary(.subhead))
                                .foregroundStyle(Color.textSecondary)
                        }
                        Spacer()
                        if !member.isJoined {
                            StatusBadge(text: "Invited")
                        }
                        if canOpen {
                            Image("chevron-right")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(.tertiary)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(CardPressStyle())
                .disabled(!canOpen)
            }
            if store.isOwner {
                Hairline()
                Button { showInvite = true } label: {
                    HStack(spacing: InfoCardMetrics.gap) {
                        Image("plus")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(Color.primary)
                            .frame(width: InfoCardMetrics.iconColumn, height: InfoCardMetrics.iconColumn)
                            .background(Color.fieldFill, in: Circle())
                        Text("Invite someone").font(.bouba(.callout, .semibold))
                        Spacer()
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(CardPressStyle())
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
    /// Notes in the form, each with an id so rows animate in and out cleanly.
    @State private var notes: [EditableNote]
    @State private var photoItem: PhotosPickerItem?
    @State private var photo: UIImage?
    @State private var newAvoid = ""
    /// MOCK DATA: saved to AppStore.mockVetPermissions on this phone, not to Supabase.
    @State private var permission: VetPermission = .callFirst
    @State private var loadedPermission = false
    /// MOCK DATA: this pet's Getting in details, saved to AppStore.mockPetHomes on this phone only.
    @State private var home = HomeAccess()
    /// MOCK DATA: emergency contacts besides the owners, saved to AppStore.mockContacts.
    @State private var contacts: [MockContact] = []

    private struct EditableNote: Identifiable {
        let id = UUID()
        var title: String
        var body: String
    }

    init(pet: Pet) {
        _draft = State(initialValue: pet)
        _age = State(initialValue: pet.ageYears)
        _notes = State(initialValue: pet.notes.map { EditableNote(title: $0.title, body: $0.body) })
        originalAge = pet.ageYears
    }

    /// Once, so scrolling the picker out of view and back doesn't undo a change.
    private func loadPermission() {
        guard !loadedPermission else { return }
        loadedPermission = true
        permission = store.mockVetPermissions[draft.id] ?? .callFirst
        home = store.mockHome(for: draft.id)
        contacts = store.mockContacts[draft.id] ?? []
    }

    var body: some View {
        NavigationStack {
            SheetForm {
                PhotosPicker(selection: $photoItem, matching: .images) {
                    VStack(spacing: 8) {
                        PetAvatar(pet: draft, size: 100, picked: photo)
                        Text("Change photo").font(.bouba(.footnote, .semibold))
                    }
                }
                .buttonStyle(CardPressStyle())
                .frame(maxWidth: .infinity)

                FormGroup("") {
                    TextField("Name", text: $draft.name)
                        .textInputAutocapitalization(.words)
                        .labeledField("Name")
                    TextField("Goldendoodle", text: $draft.breed).labeledField("Breed")
                    CardRows {
                        speciesRow
                        FormDivider()
                        Stepper("\(age) yr\(age == 1 ? "" : "s")", value: $age, in: 0...30)
                            .accessibilityLabel("Age")
                            .accessibilityValue("\(age) year\(age == 1 ? "" : "s")")
                            .formRow()
                        FormDivider()
                        SegmentedPicker(selection: $draft.size, options: PetSize.choices.map { ($0.label, $0) })
                            .formRow()
                    }
                }

                FormGroup("About") {
                    ForEach($notes) { $note in
                        VStack(spacing: 8) {
                            HStack(spacing: 8) {
                                TextField("Title", text: $note.title)
                                    .font(.bouba(.callout, .semibold))
                                    .fieldStyle()
                                Button {
                                    withAnimation { notes.removeAll { $0.id == note.id } }
                                } label: {
                                    Image("trash")
                                        .font(.system(size: 18))
                                        .foregroundStyle(Color.textSecondary)
                                        .frame(width: 44, height: 44)
                                }
                                .accessibilityLabel("Remove note")
                            }
                            TextField("Details", text: $note.body, axis: .vertical)
                                .lineLimit(3...8)
                                .fieldStyle()
                        }
                        .padding(.bottom, 6)
                        .transition(.scale(scale: 0.95, anchor: .top).combined(with: .opacity))
                    }
                    Button {
                        withAnimation { notes.append(EditableNote(title: "", body: "")) }
                    } label: {
                        Label("Add note", image: "plus")
                            .font(.bouba(.callout, .semibold))
                            .foregroundStyle(Color.boubaOrange)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 6)
                    }
                    .buttonStyle(PressableStyle())
                }

                FormGroup("Must not eat") {
                    if !draft.mustNotEat.isEmpty {
                        FlowLayout {
                            ForEach(draft.mustNotEat, id: \.self) { item in
                                Chip(label: item, symbol: "cross", isSelected: true, tint: .dangerText, selectedText: .dangerText) {
                                    withAnimation { draft.mustNotEat.removeAll { $0 == item } }
                                }
                                .transition(.scale(scale: 0.6).combined(with: .opacity))
                            }
                        }
                    }
                    HStack(spacing: 8) {
                        TextField("Add a food", text: $newAvoid)
                            .onSubmit(addAvoid)
                            .fieldStyle()
                        Button("Add", action: addAvoid)
                            .font(.bouba(.callout, .semibold))
                            .buttonStyle(.glass)
                            .controlSize(.large)
                            .disabled(newAvoid.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                }

                // MOCK DATA: on this phone only (AppStore.mockPetHomes over AppStore.mockSharedHome).
                if HiddenFeature.homeAccess {
                FormGroup("Getting in",
                          footer: Text("Starts from the shared details on the Me tab. Change a field to set it for \(draft.name) only, or clear it to go back to the shared one.")) {
                    NoBackendTag(detail: "Only kept on this phone, and caretakers don't see it yet")
                    HomeAccessFields(home: $home)
                }
                }

                FormGroup("",
                          footer: Text("Caretakers find this under Emergency info on the Activity screen.")) {
                    TextField("Clinic name", text: $draft.vetClinic).labeledField("Vet clinic")
                    TextField("(555) 555-5555", text: $draft.vetPhone)
                        .keyboardType(.phonePad)
                        .labeledField("Vet phone")
                    TextField("Street, city", text: $draft.vetAddress).labeledField("Vet address")
                    TextField("Conditions, allergies, meds", text: $draft.medical, axis: .vertical)
                        .lineLimit(3...8)
                        .labeledField("Medical notes")
                    if HiddenFeature.vetPermission {
                        VetPermissionPicker(petName: draft.name, selection: $permission)
                            .padding(.vertical, 6)
                    }
                }

                if HiddenFeature.emergencyContacts {
                    EmergencyContactsFields(contacts: $contacts)
                }
            }
            .onAppear(perform: loadPermission)
            .navigationTitle("Edit \(draft.name)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", icon: "cross") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", icon: "check", action: save)
                        .disabled(draft.name.trimmingCharacters(in: .whitespaces).isEmpty)
                        .tint(Color.boubaOrange)
                }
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

    /// Like `MenuRow`, with its own label so the species icon gets room beside the name.
    private var speciesRow: some View {
        HStack {
            Text("Species")
            Spacer(minLength: 8)
            Menu {
                Picker("Species", selection: $draft.species) {
                    ForEach(Species.choices, id: \.self) { Label($0.label, image: $0.symbol).tag($0) }
                }
            } label: {
                HStack(spacing: 10) {
                    Image(draft.species.symbol)
                    Text(draft.species.label)
                    Image("chevron-up-down").font(.system(size: 13, weight: .semibold))
                }
                .frame(minHeight: 28)
                .contentShape(Rectangle())
            }
            .accessibilityLabel("Species")
            .accessibilityValue(draft.species.label)
        }
        .formRow()
    }

    private func save() {
        var pet = draft
        pet.name = pet.name.trimmingCharacters(in: .whitespaces)
        pet.breed = pet.breed.trimmingCharacters(in: .whitespaces)
        // Untitled, empty notes are left out rather than saved blank.
        pet.notes = notes
            .map { PetNote(title: $0.title.trimmingCharacters(in: .whitespaces), body: $0.body.trimmingCharacters(in: .whitespacesAndNewlines)) }
            .filter { !$0.title.isEmpty || !$0.body.isEmpty }
        // Only a changed age moves the birthday, so an untouched one keeps its month.
        if age != originalAge { pet.bornOn = Pet.bornOn(yearsAgo: age, in: pet.zone) }
        let photo = photo
        if HiddenFeature.vetPermission { store.mockVetPermissions[pet.id] = permission }
        if HiddenFeature.homeAccess {
            store.mockPetHomes[pet.id] = home.overrides(relativeTo: store.mockSharedHome)
        }
        if HiddenFeature.emergencyContacts {
            store.mockContacts[pet.id] = contacts.isEmpty ? nil : contacts
        }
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
