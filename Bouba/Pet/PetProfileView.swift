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

                    if (store.isOwner || accessForCaretaker(pet)) && hasHomeInfo(pet.home) {
                        InfoCard(title: "Getting in") {
                            if !pet.home.address.isEmpty {
                                KeyValueRow(symbol: "map-pin", label: "Address", value: pet.home.address, copyable: true)
                            }
                            if !pet.home.entry.isEmpty {
                                KeyValueRow(symbol: "door-closed", label: "Entry", value: pet.home.entry)
                            }
                            if !pet.home.code.isEmpty {
                                KeyValueRow(symbol: "lock", label: "Lockbox code", value: pet.home.code, secret: true)
                            }
                            if !pet.home.wifiName.isEmpty {
                                KeyValueRow(symbol: "wifi", label: "Wi-Fi", value: pet.home.wifiName)
                            }
                            if !pet.home.wifiPassword.isEmpty {
                                KeyValueRow(symbol: "key", label: "Wi-Fi password", value: pet.home.wifiPassword, secret: true, copyable: true)
                            }
                            if !pet.home.notes.isEmpty {
                                KeyValueRow(symbol: "note", label: "Notes", value: pet.home.notes)
                            }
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
                        .buttonStyle(CardButtonStyle())
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 40)
            }
            .background(Color.pageBackground)
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showEdit) { EditPetSheet(pet: pet).solidSheet() }
            .sheet(isPresented: $showInvite) { InviteCaretakerSheet().solidSheet() }
            .sheet(item: $editingCaretaker) { c in InviteCaretakerSheet(existing: c).solidSheet() }
            .fullScreenCover(isPresented: $showMeet) {
                NavigationStack { MeetThePetView(onFinish: { showMeet = false }) }
            }
        }
    }

    /// Hides the Getting in card when none of its fields are filled in.
    private func hasHomeInfo(_ home: HomeAccess) -> Bool {
        ![home.address, home.entry, home.code, home.wifiName, home.wifiPassword, home.notes].allSatisfy(\.isEmpty)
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
                    .buttonStyle(.plain)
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
                InitialsAvatar(name: store.ownerName, color: .boubaOrange, size: InfoCardMetrics.iconColumn)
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
                .buttonStyle(.plain)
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
            .buttonStyle(.plain)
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

    init(pet: Pet) {
        _draft = State(initialValue: pet)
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
                .buttonStyle(.plain)
                .frame(maxWidth: .infinity)

                FormGroup("Basics") {
                    TextField("Name", text: $draft.name)
                        .textInputAutocapitalization(.words)
                        .labeledField("Name")
                    TextField("Goldendoodle", text: $draft.breed).labeledField("Breed")
                    CardRows {
                        MenuRow("Species", selection: $draft.species) {
                            ForEach(Species.allCases) { Label($0.label, image: $0.symbol).tag($0) }
                        }
                        FormDivider()
                        Stepper("Age: \(draft.age) yr\(draft.age == 1 ? "" : "s")", value: $draft.age, in: 0...30)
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
                    .buttonStyle(.plain)
                }

                FormGroup("Must not eat") {
                    if !draft.mustNotEat.isEmpty {
                        FlowLayout {
                            ForEach(draft.mustNotEat, id: \.self) { item in
                                Chip(label: item, symbol: "cross", isSelected: true, tint: .dangerText, selectedText: .dangerText) {
                                    withAnimation { draft.mustNotEat.removeAll { $0 == item } }
                                }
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

                FormGroup("Home access") {
                    TextField("Street, apartment", text: $draft.home.address, axis: .vertical).labeledField("Address")
                    TextField("Buzzer, side door…", text: $draft.home.entry).labeledField("How to get in")
                    TextField("Code", text: $draft.home.code).labeledField("Door or lockbox code")
                    TextField("Network", text: $draft.home.wifiName).labeledField("Wi-Fi name")
                    TextField("Password", text: $draft.home.wifiPassword).labeledField("Wi-Fi password")
                    TextField("Anything else", text: $draft.home.notes, axis: .vertical).labeledField("Other notes")
                }

                FormGroup("Vet & emergency",
                          footer: Text("Caretakers see this from the \(Image("warning")) button on the Activity screen.")) {
                    TextField("Clinic name", text: $draft.vet.clinic).labeledField("Vet clinic")
                    TextField("(555) 555-5555", text: $draft.vet.phone)
                        .keyboardType(.phonePad)
                        .labeledField("Vet phone")
                    TextField("Street, city", text: $draft.vet.address).labeledField("Vet address")
                    CardRows {
                        MenuRow("If something's wrong", selection: $draft.vet.permission) {
                            ForEach(VetPermission.allCases) { Text($0.label).tag($0) }
                        }
                    }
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
                        store.pet = draft
                        dismiss()
                    }
                    .disabled(draft.name.trimmingCharacters(in: .whitespaces).isEmpty)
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

    private func addAvoid() {
        let trimmed = newAvoid.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        withAnimation { draft.mustNotEat.append(trimmed) }
        newAvoid = ""
    }
}
