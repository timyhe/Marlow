import SwiftUI
import PhotosUI
import UIKit

/// Everything a caretaker needs to know: personality, food rules, vet, and who's on the team.
/// Owners edit it and manage the team from here.
struct PetProfileView: View {
    @Environment(AppStore.self) private var store
    @State private var showEdit = false
    @State private var showInvite = false
    @State private var selectedMember: Member?
    @State private var showMeet = false
    @State private var lightbox: LightboxItem?
    @Namespace private var photoTransition

    var body: some View {
        let pet = store.pet

        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    header(pet)

                    if !pet.notes.isEmpty {
                        InfoCard(title: "", divided: true, header: CardHeader(title: "A bit about \(pet.name)", icon: "info")) {
                            ForEach(Array(pet.notes.enumerated()), id: \.offset) { _, note in
                                KeyValueRow(label: note.title, value: note.body)
                            }
                        }
                    }

                    if !pet.mustNotEat.isEmpty {
                        InfoCard(title: "", header: CardHeader(title: "\(pet.name) can't eat...", icon: "skull")) {
                            FlowLayout {
                                ForEach(pet.mustNotEat, id: \.self) { Tag(text: $0, color: .dangerText, fillOpacity: 1, fill: .redTintFill, cornerRadius: 14,
                                                                          border: Color.dangerText.opacity(0.18)) }
                            }
                        }
                    }

                    // Only there for people allowed to see it.
                    if let home = store.homes[pet.id], !home.isEmpty {
                        InfoCard(title: "", divided: true, header: CardHeader(title: "Getting in", icon: "door-open")) {
                            HomeAccessRows(home: home, showsIcons: false)
                        }
                    }

                    if hasVetInfo(pet) || pet.vetPermission != nil {
                        InfoCard(title: "", divided: true, header: CardHeader(title: "In case of emergency", icon: "siren")) {
                            if !pet.vetClinic.isEmpty {
                                KeyValueRow(label: "Vet", value: pet.vetClinic)
                            }
                            if !pet.vetPhone.isEmpty {
                                KeyValueRow(label: "Vet phone", value: pet.vetPhone,
                                            call: (pet.vetPhone, "Call the vet"))
                            }
                            if !pet.vetAddress.isEmpty {
                                KeyValueRow(label: "Vet address", value: pet.vetAddress, directions: true)
                            }
                            if let permission = pet.vetPermission {
                                // "Call me first" gets a button that calls the owner.
                                let owner = permission == .callFirst ? ownerToCall(pet) : nil
                                KeyValueRow(label: "If something's wrong", value: permission.label,
                                            call: owner.map { ($0.phone, "Call \($0.name)") })
                            }
                            // The people to try when the owner doesn't pick up.
                            ForEach(Array(pet.contacts.enumerated()), id: \.offset) { _, contact in
                                KeyValueRow(label: "If you can't reach me call \(contact.name)",
                                            value: contact.phone, call: (contact.phone, "Call \(contact.name)"))
                            }
                            if !pet.medical.isEmpty {
                                KeyValueRow(label: "Medical notes", value: pet.medical)
                            }
                        }
                    }

                    if !hasAnyInfo(pet) {
                        emptyInfoCard(pet)
                    }

                    teamCard(pet)

                    if !store.isOwner {
                        Button { showMeet = true } label: {
                            Label("Replay \u{201C}Meet \(pet.name)\u{201D}", image: "card-stack")
                        }
                        .buttonStyle(CardButtonStyle(minHeight: 56))
                    }

                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 40)
            }
            .scrollsToTopOnTabReselect(1)
            .background(Color.pageBackground)
            .toolbar(.hidden, for: .navigationBar)
            .tabBarInset()
            .sheet(isPresented: $showEdit) { EditPetSheet(pet: pet).solidSheet() }
            .sheet(isPresented: $showInvite) { InviteCaretakerSheet(pet: pet).solidSheet() }
            .sheet(item: $selectedMember) { member in MemberSheet(petID: pet.id, personID: member.id).solidSheet() }
            .photoLightbox($lightbox, zoomSourceID: "pet-profile-avatar", in: photoTransition)
            .fullScreenCover(isPresented: $showMeet) {
                NavigationStack { MeetThePetView(petID: pet.id, onFinish: { showMeet = false }) }
            }
        }
    }

    private func hasVetInfo(_ pet: Pet) -> Bool {
        pet.vetPermission != nil || !pet.contacts.isEmpty
            || ![pet.vetClinic, pet.vetPhone, pet.vetAddress, pet.medical].allSatisfy(\.isEmpty)
    }

    /// The owner a sitter calls first: the first joined owner with a phone, other than you.
    private func ownerToCall(_ pet: Pet) -> (name: String, phone: String)? {
        store.team(of: pet.id)
            .first { $0.role == .owner && $0.isJoined && $0.id != store.me?.id && $0.person.phone != nil }
            .flatMap { owner in owner.person.phone.map { (owner.person.displayName, $0.e164) } }
    }

    /// Whether any of the info cards above shows.
    private func hasAnyInfo(_ pet: Pet) -> Bool {
        !pet.notes.isEmpty || !pet.mustNotEat.isEmpty || hasVetInfo(pet)
            || !(store.homes[pet.id]?.isEmpty ?? true)
            || pet.vetPermission != nil
    }

    /// In place of the info cards when there's nothing in them: a note with a question mark on its corner, and for an
    /// owner a gray Add info button that opens Edit pet.
    private func emptyInfoCard(_ pet: Pet) -> some View {
        VStack(spacing: 0) {
            Image("note")
                .font(.system(size: 26))
                .foregroundStyle(.white)
                .frame(width: 58, height: 58)
                .background(Color.marlowOrange, in: RoundedRectangle(cornerRadius: 17, style: .continuous))
                .overlay(alignment: .bottomTrailing) {
                    Image("question-circle")
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundStyle(Color.textSecondary)
                        // A ring of the card's color cuts the badge out of the square.
                        .background(Color.cardFill, in: Circle().inset(by: -3))
                        .offset(x: 8, y: 8)
                }
                .padding(.bottom, 20)
                .accessibilityHidden(true)
            Text("No pet info")
                .font(.marlow(.title3))
                .accessibilityAddTraits(.isHeader)
            Text(store.isOwner
                 ? "Add some more info to help your caretakers"
                 : "\(pet.name)'s owners haven't added any yet.")
                .font(.marlowSecondary(.body))
                .foregroundStyle(Color.textSecondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 6)
            if store.isOwner {
                headerButton("Add info", icon: "plus", fillsWidth: false) { showEdit = true }
                    .padding(.top, 20)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .card(padding: 18)
    }

    /// The name large on the left with the breed and age under it, the photo on the right, and
    /// for owners, Edit pet and Share invite below.
    private func header(_ pet: Pet) -> some View {
        VStack(spacing: 16) {
            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(pet.name)
                        .marlowFont(.largeTitle)
                        .lineLimit(2)
                        .minimumScaleFactor(0.7)
                        .accessibilityAddTraits(.isHeader)
                    // The age shortens first; the breed only if it alone is too long for the line.
                    HStack(spacing: 0) {
                        Text(pet.breed.isEmpty ? pet.species.label : pet.breed)
                            .layoutPriority(1)
                        Text(" \u{00B7} \(pet.ageYears) year\(pet.ageYears == 1 ? "" : "s") old")
                    }
                    .font(.marlowSecondary(.body))
                    .foregroundStyle(Color.textSecondary)
                    .lineLimit(1)
                    .padding(.top, 2)
                    .accessibilityElement(children: .combine)
                }
                Spacer(minLength: 0)
                avatar(pet)
            }
            if store.isOwner {
                HStack(spacing: 10) {
                    headerButton("Share invite", icon: "envelope-open") { showInvite = true }
                    headerButton("Edit pet", icon: "pencil") { showEdit = true }
                }
            }
        }
        .padding(.horizontal, 4)
    }

    /// The photo beside the name opens full screen. Owners can edit it from the lightbox.
    private func avatar(_ pet: Pet) -> some View {
        Button {
            let photo: Photo
            if let path = pet.photoPath {
                photo = Photo(path: path)
            } else {
                let renderer = ImageRenderer(content: PetAvatar(pet: pet, size: 512))
                renderer.scale = 2
                guard let image = renderer.uiImage else { return }
                photo = Photo(image: image)
            }
            let editor: (() -> AnyView)? = store.isOwner ? {
                AnyView(PetAvatarSheet(species: pet.species, color: pet.paletteIndex,
                                       allowsColorChange: false,
                                       onPhoto: { _ in },
                                       savePhoto: { image in
                    let saved = await store.updatePet(pet, photo: image)
                    if saved { lightbox = nil }
                    return saved
                }))
            } : nil
            lightbox = LightboxItem(photos: [photo], index: 0, editSheet: editor)
        } label: {
            PetAvatar(pet: pet, size: 72)
                .matchedTransitionSource(id: "pet-profile-avatar", in: photoTransition)
        }
        .buttonStyle(PressableStyle())
        .accessibilityLabel("View \(pet.name)'s photo")
    }

    /// A gray secondary button, half the header's width.
    /// A flat capsule button. `fillsWidth: false` hugs its label instead, like Add info in the empty state.
    private func headerButton(_ title: String, icon: String, fillsWidth: Bool = true,
                              action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(icon).font(.system(size: 16, weight: .semibold))
                Text(title).font(.marlow(.callout, .semibold))
            }
            .foregroundStyle(Color.controlInk)
            .padding(.horizontal, fillsWidth ? 0 : 20)
            .frame(maxWidth: fillsWidth ? .infinity : nil, minHeight: 44)
            .background(Color.fieldFill, in: Capsule())
            .contentShape(Capsule())
        }
        .buttonStyle(PressableStyle())
    }

    /// Everyone on the team. Owners can open anyone to change their role or remove them; anyone
    /// can open themselves to leave.
    private func teamCard(_ pet: Pet) -> some View {
        InfoCard(title: "") {
            ForEach(store.team(of: pet.id)) { member in
                let isMe = member.id == store.me?.id
                let canOpen = store.isOwner || isMe
                Button { selectedMember = member } label: {
                    HStack(spacing: InfoCardMetrics.gap) {
                        InitialsAvatar(person: member.person, size: InfoCardMetrics.iconColumn)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(isMe ? "\(member.person.displayName) (you)" : member.person.displayName)
                                .font(.marlow(.callout, .semibold))
                            Text([member.role.label, member.relation.stay?.summary]
                                    .compactMap { $0 }.joined(separator: " · "))
                                .font(.marlowSecondary(.subhead))
                                .foregroundStyle(Color.textSecondary)
                        }
                        Spacer()
                        if !member.isJoined {
                            StatusBadge(text: "Invited")
                        } else if member.relation.hasEnded(on: pet.today) {
                            StatusBadge(text: "Ended", tint: .textSecondary, textColor: .textSecondary)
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
                // 2pt more room each side, like the other profile cards' dividers.
                Hairline().padding(.vertical, 2)
                Button { showInvite = true } label: {
                    HStack(spacing: InfoCardMetrics.gap) {
                        AddRowIcon()
                        Text("Invite caretaker").font(.marlow(.callout, .semibold))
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
    @State private var removal: PetRemoval?
    @State private var draft: Pet
    @State private var birth: BirthDate
    private let originalBirth: BirthDate
    /// The birthday row opens the wheels in their own dialog, like Change color.
    @State private var showBirthdaySheet = false
    /// Notes in the form, each with an id so rows animate in and out cleanly.
    @State private var notes: [EditableNote]
    @State private var photo: UIImage?
    /// The avatar color, an index into `Pet.palette`.
    @State private var color: Int
    private let originalColor: Int
    @State private var showAvatarSheet = false
    @State private var showBreedSheet = false
    @State private var loaded = false
    /// This pet's Getting in details, and what they were when the sheet opened.
    @State private var home: HomeAccess
    @State private var originalHome: HomeAccess
    /// The pages pushed in the sheet, so it can open straight onto one (Emergency info's Add info).
    @State private var path: [InfoPage]

    private struct EditableNote: Identifiable {
        let id = UUID()
        var title: String
        var body: String
    }

    init(pet: Pet, openingTo page: InfoPage? = nil) {
        _draft = State(initialValue: pet)
        _path = State(initialValue: page.map { [$0] } ?? [])
        _birth = State(initialValue: BirthDate(pet.bornOn))
        // With no notes yet, About opens with one blank title and details block ready to fill in.
        // Blank notes are dropped on save.
        let notes = pet.notes.map { EditableNote(title: $0.title, body: $0.body) }
        _notes = State(initialValue: notes.isEmpty ? [EditableNote(title: "", body: "")] : notes)
        originalBirth = BirthDate(pet.bornOn)
        _color = State(initialValue: pet.paletteIndex)
        originalColor = pet.paletteIndex
        _home = State(initialValue: HomeAccess(petID: pet.id))
        _originalHome = State(initialValue: HomeAccess(petID: pet.id))
    }

    /// Reads what the sheet edits beyond the pet itself, once.
    private func loadDetails() {
        guard !loaded else { return }
        loaded = true
        let saved = store.homes[draft.id] ?? HomeAccess(petID: draft.id)
        home = saved
        originalHome = saved
        // Every pet has a vet permission in the picker, starting on Call me first.
        if draft.vetPermission == nil || draft.vetPermission == .unknown { draft.vetPermission = .callFirst }
    }

    var body: some View {
        NavigationStack(path: $path) {
            SheetForm {
                EditablePetAvatar(species: draft.species,
                                  color: Pet.palette[color],
                                  photoPath: draft.photoPath, photo: photo, size: 100,
                                  background: .pageBackground) {
                    showAvatarSheet = true
                }

                FormGroup("") {
                    TextField("Name", text: $draft.name)
                        .textInputAutocapitalization(.words)
                        .fieldStyle()
                    CardRows {
                        speciesRow
                        FormDivider()
                        breedRow
                        FormDivider()
                        birthdayRow
                        FormDivider()
                        sizeRow
                    }
                    // 16pt below Name: the group's 10pt spacing plus 6.
                    .padding(.top, 6)
                }

                infoCard
                    // 16pt below the species card, tighter than the form's 24pt section gap.
                    .padding(.top, -8)

                if store.isOwner(of: draft.id) {
                    removeButton
                }
            }
            .onAppear(perform: loadDetails)
            .petRemovalConfirmation($removal, onDone: { dismiss() })
            // A breed belongs to one species, so a new species starts with none.
            .onChange(of: draft.species) { draft.breed = "" }
            .navigationTitle("Edit \(draft.name)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", icon: "cross") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", icon: "check", action: save)
                        .disabled(!canSave)
                        .tint(Color.marlowOrange)
                }
            }
            .navigationDestination(for: InfoPage.self) { page in
                InfoPageView(page: page, draft: $draft, notes: $notes, home: $home)
                    .navigationTitle(page.title)
                    .navigationBarTitleDisplayMode(.inline)
                    // The same check as the main page: saves everything and closes the sheet.
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Save", icon: "check", action: save)
                                .disabled(!canSave)
                                .tint(Color.marlowOrange)
                        }
                    }
            }
            .sheet(isPresented: $showBreedSheet) {
                BreedSheet(species: draft.species, selected: draft.breed) { draft.breed = $0 }
            }
            .sheet(isPresented: $showBirthdaySheet) {
                BirthdaySheet(date: birth) { birth = $0 }
            }
            .sheet(isPresented: $showAvatarSheet) {
                PetAvatarSheet(species: draft.species, color: color, onPhoto: { image in
                    photo = image
                }, onColor: { picked in
                    // A color is shown on the pet's icon, so it takes the place of the photo, which goes on save.
                    color = picked
                    photo = nil
                    draft.photoPath = nil
                }, onRemovePhoto: photo != nil || draft.photoPath != nil ? {
                    // Back to the pet's icon; the stored photo goes on save.
                    photo = nil
                    draft.photoPath = nil
                } : nil)
            }
        }
    }

    /// The pages behind the rows in `infoCard`, each pushed inside the sheet.
    enum InfoPage: Hashable {
        case about, mustNotEat, gettingIn, emergency

        var title: String {
            switch self {
            case .about: "About"
            case .mustNotEat: "Foods to avoid"
            case .gettingIn: "Getting in"
            case .emergency: "Emergency info"
            }
        }

        var icon: String {
            switch self {
            case .about: "note"
            case .mustNotEat: "skull"
            case .gettingIn: "door-open"
            case .emergency: "warning"
            }
        }
    }

    /// Notes with a title or details, so the blank starter block isn't counted.
    private var filledNotes: Int {
        notes.filter { !$0.title.trimmingCharacters(in: .whitespaces).isEmpty
            || !$0.body.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }.count
    }

    private var canSave: Bool { !draft.name.trimmingCharacters(in: .whitespaces).isEmpty && !birth.isInFuture }

    private var removeButton: some View {
        let removal = PetRemoval.for(draft, in: store)
        return Button { self.removal = removal } label: {
            Label {
                Text(removal.title)
            } icon: {
                Image(removal.icon).foregroundStyle(Color.dangerText)
            }
            .foregroundStyle(Color.dangerText)
        }
        .buttonStyle(CardButtonStyle(minHeight: 56))
    }

    /// About, Foods to avoid, Getting in and Emergency info as rows, like the Me tab's Theme card.
    private var infoCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            pageRow(.about, value: filledNotes == 0 ? nil : "\(filledNotes)")
            Hairline()
            pageRow(.mustNotEat, value: draft.mustNotEat.isEmpty ? nil : "\(draft.mustNotEat.count)")
            Hairline()
            pageRow(.gettingIn)
            Hairline()
            pageRow(.emergency)
        }
        .rowCard(bottom: 10)
    }

    private func pageRow(_ page: InfoPage, value: String? = nil) -> some View {
        NavigationLink(value: page) {
            HStack(spacing: InfoCardMetrics.gap) {
                Image(page.icon)
                    .font(.system(size: 21, weight: .semibold))
                    .frame(width: InfoCardMetrics.iconColumn)
                    .foregroundStyle(Color.textTertiary)
                Text(page.title).font(.marlow(.body, .semibold))
                Spacer(minLength: 8)
                if let value {
                    Text(value)
                        .font(.marlowSecondary(.body))
                        .foregroundStyle(Color.textSecondary)
                }
                Image("chevron-right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.tertiary)
            }
            .padding(.vertical, 6)
            .foregroundStyle(Color.primary)
            .contentShape(Rectangle())
        }
        .buttonStyle(CardPressStyle())
    }

    /// One page behind a row in `infoCard`. Its own view reading through bindings, so it redraws
    /// as the sheet's state changes (a destination closure reading @State directly can lag).
    private struct InfoPageView: View {
        let page: InfoPage
        @Binding var draft: Pet
        @Binding var notes: [EditableNote]
        @Binding var home: HomeAccess
        @State private var newAvoid = ""
        /// The note whose title field has the keyboard; set when Add note makes one.
        @FocusState private var focusedNote: UUID?
        /// A just-added note to bring into view again once the keyboard is up and the visible area has shrunk.
        @State private var revealNote: UUID?

        /// Example notes for the placeholders, a different one for each note in turn.
        private static let examples: [(title: String, body: String)] = [
            ("Personality", "Shy with strangers at first, then a total cuddle bug."),
            ("Favorite things", "Squeaky toys, belly rubs and the sunny spot by the window."),
            ("Quirks", "Hides from the vacuum. Won't eat if the bowl is moved."),
            ("Health", "Sensitive stomach, so no table scraps or new treats."),
        ]

        private static func example(for id: UUID, in notes: [EditableNote]) -> (title: String, body: String) {
            let index = notes.firstIndex { $0.id == id } ?? 0
            return examples[index % examples.count]
        }

        var body: some View {
            ScrollViewReader { scroller in
            SheetForm {
                switch page {
                case .about:
                    FormGroup("") {
                        ForEach($notes) { $note in
                            let example = Self.example(for: note.id, in: notes)
                            VStack(spacing: 8) {
                                HStack(spacing: 8) {
                                    TextField("e.g. \(example.title)", text: $note.title)
                                        .font(.marlow(.callout, .semibold))
                                        .focused($focusedNote, equals: note.id)
                                        .fieldStyle()
                                    Button {
                                        withAnimation(.marlowMoveOrFade) { notes.removeAll { $0.id == note.id } }
                                    } label: {
                                        Image("trash")
                                            .font(.system(size: 18))
                                            .foregroundStyle(Color.textSecondary)
                                            .frame(width: 44, height: 44)
                                    }
                                    .accessibilityLabel("Remove note")
                                }
                                TextField("e.g. \(example.body)", text: $note.body, axis: .vertical)
                                    .lineLimit(3...8)
                                    .fieldStyle()
                            }
                            .padding(.bottom, 6)
                            .id(note.id)
                            .transition(.scale(scale: 0.95, anchor: .top).combined(with: .opacity))
                        }
                        Button {
                            let note = EditableNote(title: "", body: "")
                            withAnimation(.marlowMoveOrFade) { notes.append(note) }
                            // Next run loop, once the new field exists: give it the keyboard and bring it into view.
                            Task { @MainActor in
                                focusedNote = note.id
                                revealNote = note.id
                                withAnimation(.marlowMoveOrFade) { scroller.scrollTo(note.id, anchor: .bottom) }
                            }
                        } label: {
                            Label("Add note", image: "plus")
                                .font(.marlow(.callout, .semibold))
                                .foregroundStyle(Color.marlowOrange)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 6)
                        }
                        .buttonStyle(PressableStyle())
                    }
                case .mustNotEat:
                    FormGroup("") {
                        HStack(spacing: 8) {
                            TextField("Add a food", text: $newAvoid)
                                .onSubmit(addAvoid)
                                .fieldStyle()
                            Button("Add", action: addAvoid)
                                .font(.marlow(.callout, .semibold))
                                .foregroundStyle(Color.controlInk)
                                .buttonStyle(.glass)
                                .controlSize(.large)
                                .disabled(newAvoid.trimmingCharacters(in: .whitespaces).isEmpty)
                        }
                        if !draft.mustNotEat.isEmpty {
                            avoidList
                                .padding(.top, 6)
                        }
                    }
                case .gettingIn:
                    FormGroup("") {
                        HomeAccessFields(home: $home)
                    }
                case .emergency:
                    FormGroup("") {
                        TextField("Clinic name", text: $draft.vetClinic).labeledField("Vet clinic")
                        TextField("(555) 555-5555", text: $draft.vetPhone)
                            .keyboardType(.phonePad)
                            .labeledField("Vet phone")
                        TextField("Street, city", text: $draft.vetAddress).labeledField("Vet address")
                        TextField("Conditions, allergies, meds", text: $draft.medical, axis: .vertical)
                            .lineLimit(3...8)
                            .labeledField("Medical notes")
                        VetPermissionPicker(selection: Binding(get: { draft.vetPermission ?? .callFirst },
                                                               set: { draft.vetPermission = $0 }))
                            .padding(.vertical, 6)
                    }
                    EmergencyContactsFields(contacts: $draft.contacts)
                }
            }
            // The first scroll runs before the keyboard rises; once it's up, scroll again so the
            // whole new note sits just above it.
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardDidShowNotification)) { _ in
                guard let id = revealNote else { return }
                revealNote = nil
                withAnimation(.marlowMoveOrFade) { scroller.scrollTo(id, anchor: .bottom) }
            }
            }
        }

        /// The foods as a list card like the breed list: hairlines edge to edge between rows,
        /// each food with a red trash can on the right that removes it.
        private var avoidList: some View {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(draft.mustNotEat.enumerated()), id: \.element) { index, item in
                    VStack(spacing: 0) {
                        if index > 0 { Hairline() }
                        avoidRow(item)
                    }
                    .transition(.scale(scale: 0.95, anchor: .top).combined(with: .opacity))
                }
            }
            // 4pt above the first row and below the last, like the breed list.
            .padding(.vertical, 4)
            .card(padding: 0)
        }

        private func avoidRow(_ item: String) -> some View {
            HStack(spacing: 8) {
                Text(item).font(.marlow(.body, .semibold))
                Spacer(minLength: 8)
                Button {
                    withAnimation(.marlowMoveOrFade) { draft.mustNotEat.removeAll { $0 == item } }
                } label: {
                    Image("trash")
                        .font(.system(size: 18))
                        .foregroundStyle(Color.dangerText)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(PressableStyle())
                .accessibilityLabel("Remove \(item)")
                // The 44pt target reaches past the row's padding instead of making the row taller.
                .padding(.vertical, -8)
                .padding(.trailing, -11)
            }
            .frame(minHeight: 28)
            .padding(.vertical, 13)
            .padding(.horizontal, 18)
        }

        private func addAvoid() {
            let trimmed = newAvoid.trimmingCharacters(in: .whitespaces)
            guard !trimmed.isEmpty, !draft.mustNotEat.contains(trimmed) else { newAvoid = ""; return }
            withAnimation(.marlowMoveOrFade) { draft.mustNotEat.append(trimmed) }
            newAvoid = ""
        }
    }

    /// Like `MenuRow`, with its own label so the species icon gets room beside the name.
    /// Opens the same breed list as adding a pet.
    private var breedRow: some View {
        Button { showBreedSheet = true } label: {
            HStack(spacing: 10) {
                Text("Breed")
                Spacer(minLength: 8)
                Text(draft.breed.isEmpty ? "None" : draft.breed)
                    .font(.marlowSecondary(.body))
                    .foregroundStyle(Color.textSecondary)
                    .lineLimit(1)
                Image("chevron-right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.tertiary)
            }
            .frame(minHeight: 28)
            .contentShape(Rectangle())
            .formRow()
        }
        .buttonStyle(CardPressStyle())
        .accessibilityLabel("Breed")
        .accessibilityValue(draft.breed.isEmpty ? "None" : draft.breed)
    }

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
                        .foregroundStyle(Color.textSecondary)
                    Text(draft.species.label)
                        .font(.marlowSecondary(.body))
                        .foregroundStyle(Color.textSecondary)
                    Image("chevron-up-down").font(.system(size: 13, weight: .semibold)).foregroundStyle(.tertiary)
                }
                .frame(minHeight: 28)
                .contentShape(Rectangle())
            }
            .accessibilityLabel("Species")
            .accessibilityValue(draft.species.label)
        }
        .formRow()
    }

    /// "Birthday" with the month and year on the right; tapping opens the wheels in a dialog.
    private var birthdayRow: some View {
        Button {
            dismissKeyboard()
            showBirthdaySheet = true
        } label: {
            HStack(spacing: 10) {
                Text("Birthday")
                Spacer(minLength: 8)
                Text(birth.isInFuture ? "In the future" : birth.formatted)
                    .font(.marlowSecondary(.body))
                    .foregroundStyle(birth.isInFuture ? Color.dangerText : Color.textSecondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Image("chevron-right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.tertiary)
            }
            .frame(minHeight: 28)
            .contentShape(Rectangle())
            .formRow()
        }
        .buttonStyle(CardPressStyle())
        .accessibilityLabel("Birthday")
        .accessibilityValue(birth.formatted)
    }

    /// Size as a menu row, drawn like `speciesRow` (without an icon, since sizes have none).
    private var sizeRow: some View {
        HStack {
            Text("Size")
            Spacer(minLength: 8)
            Menu {
                Picker("Size", selection: $draft.size) {
                    ForEach(PetSize.choices, id: \.self) { Text($0.label).tag($0) }
                }
            } label: {
                HStack(spacing: 10) {
                    Text(draft.size.label)
                        .font(.marlowSecondary(.body))
                        .foregroundStyle(Color.textSecondary)
                    Image("chevron-up-down").font(.system(size: 13, weight: .semibold)).foregroundStyle(.tertiary)
                }
                .frame(minHeight: 28)
                .contentShape(Rectangle())
            }
            .accessibilityLabel("Size")
            .accessibilityValue(draft.size.label)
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
        // Only a changed birthday is saved, so an untouched one keeps its exact day.
        if birth != originalBirth { pet.bornOn = birth.localDate }
        let photo = photo
        // A color picked here is saved; an untouched one stays picked from the id.
        if color != originalColor { pet.color = PetColor.palette[color] }
        pet.contacts = pet.contacts
            .map { PetContact(name: $0.name.trimmingCharacters(in: .whitespaces),
                              relation: $0.relation.trimmingCharacters(in: .whitespaces),
                              phone: $0.phone.trimmingCharacters(in: .whitespaces)) }
            .filter { !$0.name.isEmpty || !$0.phone.isEmpty }
        dismiss()
        let home = home.trimmed != originalHome.trimmed ? home.trimmed : nil
        Task {
            await store.updatePet(pet, photo: photo)
            if let home { await store.saveHome(home) }
        }
    }
}

// MARK: - Birthday dialog

/// The wheels with the exact-day switch in a card under them, as a short dialog from the Birthday row.
/// Done hands the date back; Close leaves it as it was.
private struct BirthdaySheet: View {
    var onSave: (BirthDate) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var date: BirthDate
    /// The wheels and the card's height, so the sheet fits them. The switch's day column
    /// doesn't change it: the wheels keep their height either way.
    @State private var contentHeight: CGFloat = 0
    /// Added to the content's height for the sheet's: the inline nav bar, less the ~22pt a sheet adds below.
    private static let chromeHeight: CGFloat = 44

    init(date: BirthDate, onSave: @escaping (BirthDate) -> Void) {
        self.onSave = onSave
        _date = State(initialValue: date)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                BirthDateWheels(date: $date)
                BirthDateDayToggle(date: $date)
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 4)
            .fixedSize(horizontal: false, vertical: true)
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { contentHeight = $0 }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .navigationTitle("Birthday")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", icon: "cross") { dismiss() }
                        .tint(Color.primary)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done", icon: "check") {
                        onSave(date)
                        dismiss()
                    }
                    .tint(Color.marlowOrange)
                    // The same check as Edit pet: a birthday can't be in the future.
                    .disabled(date.isInFuture)
                }
            }
        }
        .presentationDetents([.height(contentHeight + Self.chromeHeight)])
        // Stacked on the editor sheet, a changed detent is ignored, so the height goes to the controller itself.
        .background(SheetHeight(height: (contentHeight + Self.chromeHeight).rounded()))
        .presentationDragIndicator(.hidden)
        .solidSheet()
    }
}
