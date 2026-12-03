import SwiftUI
import PhotosUI

/// Everything a caretaker needs to know: personality, food rules, home access, vet.
/// Owners also manage who has access from here.
struct PetProfileView: View {
    @Environment(AppStore.self) private var store
    @State private var showEdit = false
    @State private var showInvite = false
    @State private var editingCaretaker: Caretaker?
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
                            ForEach(pet.notes) { note in
                                KeyValueRow(symbol: note.symbol, label: note.title, value: note.body)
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

                    let home = store.home(for: pet)
                    if (store.isOwner || accessForCaretaker(pet)) && !home.isEmpty {
                        InfoCard(title: "Getting in") {
                            HomeAccessRows(home: home)
                        }
                    }

                    InfoCard(title: "Vet & emergency") {
                        if !pet.vet.clinic.isEmpty {
                            KeyValueRow(symbol: "cross-box", label: "Vet", value: pet.vet.clinic)
                        }
                        if !pet.vet.phone.isEmpty {
                            KeyValueRow(symbol: "phone", label: "Vet phone", value: pet.vet.phone, copyable: true)
                        }
                        KeyValueRow(symbol: pet.vet.permission.symbol, label: "If something's wrong", value: pet.vet.permission.label)
                        if !pet.medical.isEmpty {
                            KeyValueRow(symbol: "first-aid", label: "Medical notes", value: pet.medical)
                        }
                    }

                    if store.isOwner {
                        caretakersCard(pet)
                    } else {
                        Button { showMeet = true } label: {
                            Label("Replay \u{201C}Meet \(pet.name)\u{201D}", image: "card-stack")
                        }
                        .buttonStyle(CardButtonStyle(minHeight: 56))
                    }

                    if store.isOwner {
                        deleteButton(pet)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 40)
            }
            .background(Color.pageBackground)
            .toolbar(.hidden, for: .navigationBar)
            .tabBarInset()
            .petRemovalConfirmation($removal)
            .sheet(isPresented: $showEdit) { EditPetSheet(pet: pet, sharedHome: store.sharedHome).solidSheet() }
            .sheet(isPresented: $showInvite) { InviteCaretakerSheet().solidSheet() }
            .sheet(item: $editingCaretaker) { c in InviteCaretakerSheet(existing: c).solidSheet() }
            .fullScreenCover(isPresented: $showMeet) {
                NavigationStack { MeetThePetView(onFinish: { showMeet = false }) }
            }
        }
    }

    /// The owner's Delete button. The only pet can't be deleted, and the note under it says so.
    private func deleteButton(_ pet: Pet) -> some View {
        let isOnlyPet = store.pets.count < 2
        return VStack(spacing: 8) {
            Button { removal = .delete(pet) } label: {
                // Colored inside the label so the card style's black icon tint doesn't win.
                Label {
                    Text("Delete \(pet.name)")
                } icon: {
                    Image("trash").foregroundStyle(Color.dangerText)
                }
                .foregroundStyle(Color.dangerText)
            }
            .buttonStyle(CardButtonStyle(minHeight: 56))
            .disabled(isOnlyPet)
            .opacity(isOnlyPet ? 0.5 : 1)
            if isOnlyPet {
                Text("Your only pet can’t be deleted.")
                    .font(.boubaSecondary(.footnote))
                    .foregroundStyle(Color.textSecondary)
            }
        }
    }

    private func accessForCaretaker(_ pet: Pet) -> Bool {
        pet.caretakers.first { $0.name == store.sitterName }?.showHomeAccess ?? true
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
        basic("cake", "\(pet.age) year\(pet.age == 1 ? "" : "s") old", label: "Age")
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

    private func caretakersCard(_ pet: Pet) -> some View {
        InfoCard(title: "Care team") {
            HStack(spacing: InfoCardMetrics.gap) {
                InitialsAvatar(name: store.ownerName, color: .boubaOrange, size: InfoCardMetrics.iconColumn,
                               photo: store.ownerPhoto, customImage: store.ownerImage)
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(store.ownerName) (you)").font(.bouba(.callout, .semibold))
                    Text("Owner").font(.boubaSecondary(.subhead)).foregroundStyle(Color.textSecondary)
                }
                Spacer()
            }
            ForEach(pet.caretakers) { c in
                Button { editingCaretaker = c } label: {
                    HStack(spacing: InfoCardMetrics.gap) {
                        InitialsAvatar(name: c.name, color: c.color, size: InfoCardMetrics.iconColumn)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(c.name).font(.bouba(.callout, .semibold))
                            Text(c.role.label)
                                .font(.boubaSecondary(.subhead))
                                .foregroundStyle(Color.textSecondary)
                        }
                        Spacer()
                        StatusBadge(status: c.status)
                        Image("chevron-right")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.tertiary)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(CardPressStyle())
            }
            Hairline()
            Button { showInvite = true } label: {
                HStack(spacing: InfoCardMetrics.gap) {
                    Image("plus")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Color.primary)
                        .frame(width: InfoCardMetrics.iconColumn, height: InfoCardMetrics.iconColumn)
                        .background(Color.fieldFill, in: Circle())
                    Text("Invite someone new").font(.bouba(.callout, .semibold))
                    Spacer()
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(CardPressStyle())
        }
    }
}

// MARK: - Edit profile

struct EditPetSheet: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var draft: Pet
    @State private var photoItem: PhotosPickerItem?
    @State private var newAvoid = ""

    /// The draft starts with the pet's Getting in details filled from the shared ones, so the
    /// form shows what caretakers see; Save keeps only the fields that differ.
    init(pet: Pet, sharedHome: HomeAccess) {
        var draft = pet
        draft.home = pet.home.filled(from: sharedHome)
        _draft = State(initialValue: draft)
    }

    var body: some View {
        NavigationStack {
            SheetForm {
                PhotosPicker(selection: $photoItem, matching: .images) {
                    VStack(spacing: 8) {
                        PetAvatar(pet: draft, size: 100)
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
                        Stepper("\(draft.age) yr\(draft.age == 1 ? "" : "s")", value: $draft.age, in: 0...30)
                            .accessibilityLabel("Age")
                            .accessibilityValue("\(draft.age) year\(draft.age == 1 ? "" : "s")")
                            .formRow()
                        FormDivider()
                        SegmentedPicker(selection: $draft.size, options: PetSize.allCases.map { ($0.label, $0) })
                        .formRow()
                    }
                }

                FormGroup("About") {
                    ForEach($draft.notes) { $note in
                        VStack(spacing: 8) {
                            HStack(spacing: 8) {
                                TextField("Title", text: $note.title)
                                    .font(.bouba(.callout, .semibold))
                                    .fieldStyle()
                                Button {
                                    withAnimation { draft.notes.removeAll { $0.id == note.id } }
                                } label: {
                                    Image("trash")
                                        .font(.system(size: 18))
                                        .foregroundStyle(Color.textSecondary)
                                        .frame(width: 44, height: 44)
                                }
                                .accessibilityLabel("Remove note")
                            }
                            TextField("Details", text: $note.body, axis: .vertical).fieldStyle()
                        }
                        .padding(.bottom, 6)
                        .transition(.scale(scale: 0.95, anchor: .top).combined(with: .opacity))
                    }
                    Button {
                        withAnimation { draft.notes.append(InstructionNote(title: "", body: "")) }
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

                FormGroup("",
                          footer: Text("Starts from the shared details on the Me tab. Change a field to set it for \(draft.name) only, or clear it to go back to the shared one.")) {
                    HomeAccessFields(home: $draft.home)
                }

                FormGroup("",
                          footer: Text("Caretakers find this under Emergency info when they tap \(store.pet.name)'s photo on the Activity screen.")) {
                    TextField("Clinic name", text: $draft.vet.clinic).labeledField("Vet clinic")
                    TextField("(555) 555-5555", text: $draft.vet.phone)
                        .keyboardType(.phonePad)
                        .labeledField("Vet phone")
                    TextField("Street, city", text: $draft.vet.address).labeledField("Vet address")
                    VetPermissionPicker(petName: draft.name, selection: $draft.vet.permission)
                        .padding(.vertical, 6)
                    TextField("Conditions, allergies, meds", text: $draft.medical, axis: .vertical).labeledField("Medical notes")
                }
            }
            .navigationTitle("Edit \(draft.name)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", icon: "cross") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", icon: "check") {
                        var saved = draft
                        saved.home = draft.home.overrides(relativeTo: store.sharedHome)
                        store.pet = saved
                        dismiss()
                    }
                    .disabled(draft.name.trimmingCharacters(in: .whitespaces).isEmpty)
                    .tint(Color.boubaOrange)
                }
            }
            .onChange(of: photoItem) { _, item in
                guard let item else { return }
                Task {
                    if let data = try? await item.loadTransferable(type: Data.self),
                       let image = UIImage(data: data) {
                        draft.photo = image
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
                    ForEach(Species.allCases) { Label($0.label, image: $0.symbol).tag($0) }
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

    private func addAvoid() {
        let trimmed = newAvoid.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        withAnimation { draft.mustNotEat.append(trimmed) }
        newAvoid = ""
    }
}

// MARK: - Getting in

/// The filled-in Getting in details as rows, for a pet's profile or the shared set on the Me tab.
struct HomeAccessRows: View {
    let home: HomeAccess

    var body: some View {
        if !home.address.isEmpty {
            KeyValueRow(symbol: "map-pin", label: "Address", value: home.address, copyable: true)
        }
        if !home.entry.isEmpty {
            KeyValueRow(symbol: "door-closed", label: "Entry", value: home.entry)
        }
        if !home.code.isEmpty {
            KeyValueRow(symbol: "lock", label: "Lockbox code", value: home.code, secret: true)
        }
        if !home.wifiName.isEmpty {
            KeyValueRow(symbol: "wifi", label: "Wi-Fi", value: home.wifiName)
        }
        if !home.wifiPassword.isEmpty {
            KeyValueRow(symbol: "key", label: "Wi-Fi password", value: home.wifiPassword, secret: true, copyable: true)
        }
        if !home.notes.isEmpty {
            KeyValueRow(symbol: "note", label: "Notes", value: home.notes)
        }
    }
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
        TextField("Alarm, parking, trash day…", text: $home.notes, axis: .vertical).labeledField("Other notes")
    }
}
