import SwiftUI
import PhotosUI

struct RoutineSuggestion: Identifiable {
    let id: String
    let kind: TaskKind
    let title: String
    let hour: Int
    let minute: Int
    let amount: String
    var selectedByDefault = true

    var time: TimeOfDay { TimeOfDay(hour: hour, minute: minute) }

    static func forSpecies(_ species: Species) -> [RoutineSuggestion] {
        switch species {
        case .dog:
            return [
                .init(id: "potty-am", kind: .bathroom, title: "Morning potty", hour: 7, minute: 30, amount: ""),
                .init(id: "breakfast", kind: .food, title: "Breakfast", hour: 8, minute: 0, amount: "1 cup"),
                .init(id: "walk", kind: .walk, title: "Walk", hour: 12, minute: 0, amount: "30 min"),
                .init(id: "potty-pm", kind: .bathroom, title: "Afternoon potty", hour: 17, minute: 0, amount: ""),
                .init(id: "dinner", kind: .food, title: "Dinner", hour: 18, minute: 0, amount: "1 cup"),
                .init(id: "water", kind: .water, title: "Fresh water", hour: 19, minute: 0, amount: "", selectedByDefault: false),
                .init(id: "potty-bed", kind: .bathroom, title: "Bedtime potty", hour: 21, minute: 0, amount: ""),
                .init(id: "play", kind: .play, title: "Play time", hour: 15, minute: 0, amount: "20 min", selectedByDefault: false),
                .init(id: "meds", kind: .medication, title: "Medication", hour: 8, minute: 0, amount: "", selectedByDefault: false),
            ]
        case .cat:
            return [
                .init(id: "breakfast", kind: .food, title: "Breakfast", hour: 8, minute: 0, amount: "½ can"),
                .init(id: "dinner", kind: .food, title: "Dinner", hour: 18, minute: 0, amount: "½ can"),
                .init(id: "water", kind: .water, title: "Fresh water", hour: 9, minute: 0, amount: ""),
                .init(id: "litter", kind: .litter, title: "Scoop litter", hour: 9, minute: 0, amount: ""),
                .init(id: "play", kind: .play, title: "Play time", hour: 19, minute: 0, amount: "15 min"),
                .init(id: "brush", kind: .grooming, title: "Brushing", hour: 20, minute: 0, amount: "", selectedByDefault: false),
                .init(id: "meds", kind: .medication, title: "Medication", hour: 8, minute: 0, amount: "", selectedByDefault: false),
            ]
        case .other, .unknown:
            return [
                .init(id: "feed", kind: .food, title: "Feed", hour: 8, minute: 0, amount: ""),
                .init(id: "water", kind: .water, title: "Fresh water", hour: 8, minute: 0, amount: ""),
                .init(id: "clean", kind: .custom, title: "Clean habitat", hour: 10, minute: 0, amount: "", selectedByDefault: false),
                .init(id: "play", kind: .play, title: "Play time", hour: 18, minute: 0, amount: "", selectedByDefault: false),
            ]
        }
    }
}

/// Friendly, mostly-tap pet profile setup (doc: "quick selections replacing typing").
struct CreatePetFlow: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var isSheet = false

    @State private var step = 0
    /// True while stepping back, so pages slide in from the left.
    @State private var goingBack = false
    /// How far the current page has been pulled right by the edge swipe.
    @State private var backDrag: CGFloat = 0
    @State private var backSwipe = BackSwipe()
    @State private var species: Species = .dog
    @State private var name = ""
    @State private var breed = ""
    @State private var age = 3
    @State private var size: PetSize = .medium
    @State private var photo: UIImage?
    /// MOCK DATA: the avatar color picked on the name step, an index into `Pet.palette`
    /// (HiddenFeature.petColor). Kept in MockPetColors on this phone once the pet exists.
    @State private var avatarColor = 0
    @State private var photoItem: PhotosPickerItem?
    @State private var routine: Set<String> = []
    @State private var vetName = ""
    @State private var vetPhone = ""
    /// MOCK DATA: saved to AppStore.mockVetPermissions once the pet exists, not to Supabase.
    @State private var permission: VetPermission = .anytime
    /// MOCK DATA: the note the owner "scanned", if any. Its answers fill in every step. Every scan
    /// returns the same sample (NoteScanResult.sample) until a backend reads real notes.
    @State private var scan: NoteScanResult?
    @State private var showNoteSources = false
    @State private var showCamera = false
    @State private var showNotePhotos = false
    @State private var notePhotoItem: PhotosPickerItem?
    @State private var showNoteFiles = false
    @State private var showScanner = false
    @State private var invite = InviteForm()
    /// Set once the pet is saved, which happens on the invite step (an invite needs the pet).
    /// After that there's no going back to change what was saved.
    @State private var createdPetID: PetID?
    @State private var saving = false
    @State private var error: String?
    @FocusState private var focusedField: Field?

    private enum Field { case name, breed, inviteName }

    private let totalSteps = 7
    private enum StepID { static let routine = 3, invite = 5, share = 6 }
    private var displayName: String {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        return trimmed.isEmpty ? "your pet" : trimmed
    }

    var body: some View {
        content
            // Flat cards here too when it opens as a sheet from the app.
            .environment(\.flatCards, true)
    }

    private var content: some View {
        VStack(spacing: 0) {
            ProgressView(value: Double(step + 1), total: Double(totalSteps))
                .tint(Color.boubaOrange)
                .padding(.horizontal, 24)
                .padding(.top, 4)
                .animation(.snappy, value: step)

            ScrollViewReader { proxy in
            ZStack {
                // Each step gets its own scroll view, so a new page always starts at the top
                // while the outgoing one leaves from wherever it was scrolled.
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        stepContent
                    }
                    .padding(24)
                    // Room to scroll the last field above the floating button while the keyboard is up.
                    .padding(.bottom, 72)
                }
                .scrollDismissesKeyboard(.interactively)
                .scrollEdgeEffectHidden(true, for: .bottom)
                .offset(x: backDrag)
                .id(step)
                .transition(reduceMotion ? .opacity
                            : .asymmetric(insertion: .move(edge: goingBack ? .leading : .trailing).combined(with: .opacity),
                                          removal: .move(edge: goingBack ? .trailing : .leading).combined(with: .opacity)))
            }
            // The button floats over the content, so fields scroll beneath it instead of being cut off by a band.
            .safeAreaInset(edge: .bottom, spacing: 0) {
                PrimaryButton(title: primaryTitle, isLoading: saving) { advance() }
                    .disabled(primaryDisabled)
                    .padding(.horizontal, 24)
                .padding(.bottom, 12)
            }
            // Keep the focused field clear of the keyboard and the floating button.
            .onChange(of: focusedField) { _, field in
                guard let field else { return }
                // Wait for the keyboard's own scroll adjustment, which would otherwise override this one.
                Task {
                    try? await Task.sleep(for: .milliseconds(350))
                    withAnimation(.snappy) { proxy.scrollTo(field, anchor: UnitPoint(x: 0.5, y: 0.2)) }
                }
            }
            }
        }
        .background(OnboardingBackground())
        .simultaneousGesture(edgeSwipeBack)
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(step > 0)
        .toolbar {
            if step > 0 && createdPetID == nil {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Back", icon: "chevron-left") {
                        go(to: step - 1)
                    }
                    .tint(Color.primary)
                }
            }
            if step == StepID.invite {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Skip") { skipInvite() }
                        .font(.bouba(.callout, .semibold))
                        .tint(Color.primary)
                        .disabled(saving)
                }
            }
            if isSheet {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", icon: "cross") { dismiss() }
                        .tint(Color.primary)
                }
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
        .onChange(of: species, initial: true) { _, _ in
            routine = Set(routineOptions.filter(\.selectedByDefault).map(\.id))
        }
        .onChange(of: invite) { error = nil }
        .confirmationDialog("Scan your care notes", isPresented: $showNoteSources, titleVisibility: .visible) {
            if CameraPicker.isAvailable {
                Button("Take Photo") { showCamera = true }
            }
            Button("Photo Library") { showNotePhotos = true }
            Button("Choose File") { showNoteFiles = true }
        } message: {
            Text("A photo of a handwritten note, a screenshot or a doc all work.")
        }
        .fullScreenCover(isPresented: $showCamera) {
            CameraPicker { _ in startScan() }
                .ignoresSafeArea()
        }
        .photosPicker(isPresented: $showNotePhotos, selection: $notePhotoItem, matching: .images)
        .onChange(of: notePhotoItem) { _, item in
            guard item != nil else { return }
            notePhotoItem = nil
            startScan()
        }
        .fileImporter(isPresented: $showNoteFiles, allowedContentTypes: [.image, .pdf, .plainText, .rtf]) { result in
            if case .success = result { startScan() }
        }
        .fullScreenCover(isPresented: $showScanner) {
            NoteScanView(onCancel: { showScanner = false }) { result in
                apply(result)
                showScanner = false
            }
        }
    }

    /// The routine options on the routine step: what the note said, or the usual ones for the species.
    private var routineOptions: [RoutineSuggestion] {
        if let scan, scan.species == species { return scan.routine }
        return RoutineSuggestion.forSpecies(species)
    }

    /// Opens the scanning screen once the picker has finished sliding away, so the two don't collide.
    private func startScan() {
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(0.45))
            showScanner = true
        }
    }

    /// Fills every step from the scanned note, then lands on the routine so the owner can check it.
    private func apply(_ result: NoteScanResult) {
        scan = result
        species = result.species
        routine = Set(result.routine.filter(\.selectedByDefault).map(\.id))
        name = result.name
        breed = result.breed
        age = result.age
        size = result.size
        vetName = result.vetName
        vetPhone = result.vetPhone
        permission = result.permission
        go(to: StepID.routine)
    }

    private var primaryTitle: String {
        switch step {
        case StepID.routine where scan?.species == species: return "Looks right"
        case StepID.invite: return "Send invite"
        case StepID.share: return "Done"
        default: return "Continue"
        }
    }

    private var primaryDisabled: Bool {
        switch step {
        case 1: return name.trimmingCharacters(in: .whitespaces).isEmpty
        case StepID.invite: return !invite.isComplete
        default: return false
        }
    }

    private func advance() {
        if step == StepID.invite {
            sendInvite()
            return
        }
        if step < totalSteps - 1 {
            if focusedField != nil {
                // Let the keyboard slide away first so the next page doesn't arrive under it.
                focusedField = nil
                let next = step + 1
                Task { @MainActor in
                    try? await Task.sleep(for: .seconds(0.3))
                    if step == next - 1 { go(to: next) }
                }
            } else {
                go(to: step + 1)
            }
        } else {
            finish()
        }
    }

    /// Moves between steps. When the direction flips, the outgoing page needs one update with the
    /// new direction before it leaves, so the step changes on the next tick.
    private func go(to newStep: Int) {
        let back = newStep < step
        // The outgoing page leaves from wherever the swipe left it; the incoming one arrives straight.
        let change = { step = newStep; backDrag = 0 }
        backSwipe.settle = nil
        if back == goingBack {
            withAnimation(.snappy, change)
        } else {
            goingBack = back
            Task { @MainActor in withAnimation(.snappy, change) }
        }
    }

    // MARK: Edge swipe back

    /// Tracks one edge swipe, plus the spring-back after a cancelled one so it can be caught mid-flight.
    private struct BackSwipe {
        enum Phase { case idle, tracking, rejected }
        var phase = Phase.idle
        /// Where this drag started, so a new drag is spotted even if a cancelled one never ended.
        var origin: CGPoint?
        /// Page offset when the current drag began; non-zero when it caught a page that was settling.
        var base: CGFloat = 0
        /// The running spring-back: where it started and when.
        var settle: (from: CGFloat, start: Date)?

        static let spring = Spring.snappy

        /// Where the spring-back has the page right now.
        func settlingOffset(at now: Date = .now) -> CGFloat? {
            guard let settle else { return nil }
            let t = now.timeIntervalSince(settle.start)
            guard t < Self.spring.settlingDuration else { return nil }
            return Self.spring.value(fromValue: settle.from, toValue: 0, initialVelocity: 0, time: t)
        }
    }

    /// Hiding the system back button also turns off its edge swipe, so steps past the first get their own.
    /// The page follows the finger, and a page springing back can be grabbed again where it is.
    private var edgeSwipeBack: some Gesture {
        DragGesture(minimumDistance: 10, coordinateSpace: .global)
            .onChanged { value in
                if backSwipe.origin != value.startLocation {
                    backSwipe.origin = value.startLocation
                    backSwipe.phase = .idle
                }
                if backSwipe.phase == .idle {
                    let horizontal = value.translation.width > abs(value.translation.height)
                    let caught = backSwipe.settlingOffset()
                    // Start at the left edge, or anywhere while the page is still springing back.
                    guard step > 0, createdPetID == nil, horizontal, caught != nil || value.startLocation.x < 32 else {
                        backSwipe.phase = .rejected
                        return
                    }
                    backSwipe.phase = .tracking
                    backSwipe.base = (caught ?? 0) - value.translation.width
                    backSwipe.settle = nil
                }
                guard backSwipe.phase == .tracking else { return }
                // A transaction without animation stops the spring-back and puts the page under the finger.
                var transaction = Transaction(animation: nil)
                transaction.disablesAnimations = true
                withTransaction(transaction) {
                    backDrag = max(backSwipe.base + value.translation.width, 0)
                }
            }
            .onEnded { value in
                defer { backSwipe.phase = .idle; backSwipe.origin = nil }
                guard backSwipe.phase == .tracking else { return }
                // A fast flick can deliver most of its movement only here, never through onChanged,
                // so judge by the final translation rather than the last offset drawn.
                let offset = max(backSwipe.base + value.translation.width, 0)
                // Far enough, or a short flick still moving right on release.
                if offset > 100 || (offset > 30 && value.velocity.width > 500) {
                    go(to: step - 1)
                } else {
                    backSwipe.settle = (backDrag, .now)
                    withAnimation(.spring(BackSwipe.spring)) { backDrag = 0 }
                }
            }
    }

    /// Saves the pet once: its details, starter routine and photo, with you as its owner.
    private func createPetIfNeeded() async throws -> PetID {
        if let createdPetID { return createdPetID }
        let suggestions = routineOptions.filter { routine.contains($0.id) }
        let pet = Pet(
            id: PetID(), name: name.trimmingCharacters(in: .whitespaces), species: species,
            breed: breed.trimmingCharacters(in: .whitespaces), bornOn: Pet.bornOn(yearsAgo: age), size: size,
            timeZone: TimeZone.current.identifier, photoPath: nil,
            mustNotEat: scan?.species == species ? scan?.mustNotEat ?? [] : [],
            medical: scan?.species == species ? scan?.medical ?? "" : "", notes: [],
            vetClinic: vetName.trimmingCharacters(in: .whitespaces), vetPhone: vetPhone.trimmingCharacters(in: .whitespaces),
            vetAddress: "", createdAt: Date())
        let id = try await store.createPet(pet, routine: suggestions.map {
            Backend.NewTask(kind: $0.kind, title: $0.title, instructions: "", dueTime: $0.time)
        }, photo: photo)
        createdPetID = id
        if HiddenFeature.petColor { MockPetColors.picked[id] = avatarColor }
        if HiddenFeature.vetPermission { store.mockVetPermissions[id] = permission }
        return id
    }

    private func sendInvite() {
        guard let phone = invite.phone, !saving else { return }
        saving = true
        error = nil
        focusedField = nil
        Task {
            do {
                let id = try await createPetIfNeeded()
                try await store.invite(to: id, phone: phone, name: invite.trimmedName, role: invite.role)
                go(to: StepID.share)
            } catch {
                self.error = error.localizedDescription
                Haptics.play(.boubaError)
            }
            saving = false
        }
    }

    private func skipInvite() {
        guard !saving else { return }
        saving = true
        error = nil
        focusedField = nil
        Task {
            do {
                _ = try await createPetIfNeeded()
                finish()
            } catch {
                self.error = error.localizedDescription
                Haptics.play(.boubaError)
            }
            saving = false
        }
    }

    /// Opens the new pet in Activity, which welcomes it.
    private func finish() {
        guard let createdPetID else { return }
        store.selectedPetID = createdPetID
        store.selectedDate = Date().startOfDay
        store.selectedTab = 0
        store.newlyAddedPetID = createdPetID
        if isSheet {
            dismiss()
        } else {
            store.finishedOnboarding = true
        }
    }

    // MARK: Steps

    @ViewBuilder private var stepContent: some View {
        switch step {
        case 0: speciesStep
        case 1: nameStep
        case 2: aboutStep
        case StepID.routine: routineStep
        case 4: emergencyStep
        case StepID.invite: inviteStep
        default: shareStep
        }
    }

    private func title(_ text: String, _ subtitle: String) -> some View {
        title(text, Text(subtitle))
    }

    private func title(_ text: String, _ subtitle: Text? = nil) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(text).boubaFont(.largeTitle)
            if let subtitle {
                subtitle.font(.boubaSecondary(.body)).foregroundStyle(Color.textSecondary)
            }
        }
    }

    private var speciesStep: some View {
        VStack(alignment: .leading, spacing: 24) {
            title("Who are we\ncaring for?")

            HStack(spacing: 12) {
                ForEach(Species.choices, id: \.self) { s in
                    Button {
                        species = s
                    } label: {
                        VStack(spacing: 8) {
                            Image(s.symbol)
                                .font(.system(size: 38, weight: .semibold))
                                .foregroundStyle(species == s ? Color.boubaOrange : Color.textTertiary)
                                .frame(height: 50)
                            Text(s.label).font(.bouba(.body, .semibold))
                                // Unselected options sit back in gray, like the Appearance tiles on Me.
                                .foregroundStyle(species == s ? Color.primary : Color.textSecondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 22)
                        .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                        // Flat with a hairline, like the role cards on the welcome screen.
                        .overlay {
                            RoundedRectangle(cornerRadius: 24, style: .continuous)
                                .strokeBorder(species == s ? Color.boubaOrange : Color(.systemGray5), lineWidth: species == s ? 2.5 : 1)
                        }
                        // Colors and border snap; only the pop below animates.
                        .transaction { $0.animation = nil }
                    }
                    .buttonStyle(InstantSelectStyle())
                    .accessibilityAddTraits(species == s ? .isSelected : [])
                    .selectionPop(species == s)
                }
            }
            .boubaFeedback(.boubaSelect, trigger: species)

            if HiddenFeature.noteScanner {
            Button { showNoteSources = true } label: {
                HStack(alignment: .top, spacing: 14) {
                    Image("note")
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundStyle(Color.textTertiary)
                        .frame(width: 32)
                        .padding(.top, 2)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Already have care notes?").font(.bouba(.callout, .semibold)).foregroundStyle(.primary)
                        Text("Scan them and we'll fill this out for you").font(.boubaSecondary(.callout)).foregroundStyle(Color.textSecondary)
                        NoBackendTag(detail: "Every scan fills in the same sample pet")
                            .padding(.top, 6)
                    }
                    Spacer()
                }
                .card(padding: 14)
            }
            .buttonStyle(CardPressStyle())
            // Lifted with the app's usual card shadow, unlike the flat onboarding cards, so it stands apart.
            .environment(\.flatCards, false)
            }
        }
    }

    /// MOCK DATA: the avatar color swatches (HiddenFeature.petColor).
    private var colorPicker: some View {
        VStack(spacing: 8) {
            HStack(spacing: 14) {
                ForEach(Pet.palette.indices, id: \.self) { i in
                    let selected = avatarColor == i
                    Button {
                        avatarColor = i
                    } label: {
                        Circle()
                            .fill(Pet.palette[i])
                            .frame(width: 32, height: 32)
                            .padding(4)
                            .overlay(Circle().strokeBorder(selected ? Pet.palette[i] : .clear, lineWidth: 2.5))
                    }
                    .buttonStyle(InstantSelectStyle())
                    .accessibilityLabel(["Orange", "Pink", "Purple", "Blue", "Teal", "Green"][i])
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            }
            // One haptic for the row; on each swatch it fired once per swatch.
            .boubaFeedback(.boubaTick, trigger: avatarColor)
            NoBackendTag(detail: "Only kept on this phone")
        }
        .frame(maxWidth: .infinity)
    }

    private var nameStep: some View {
        VStack(alignment: .leading, spacing: 24) {
            title("What's their name?")

            HStack {
                Spacer()
                PhotosPicker(selection: $photoItem, matching: .images) {
                    ZStack(alignment: .bottomTrailing) {
                        Group {
                            if let photo {
                                Image(uiImage: photo).resizable().scaledToFill()
                            } else {
                                ZStack {
                                    HiddenFeature.petColor ? Pet.palette[avatarColor] : Color.boubaOrange
                                    Image(species.symbol).font(.system(size: 52, weight: .semibold)).foregroundStyle(.white)
                                }
                            }
                        }
                        .frame(width: 132, height: 132)
                        .clipShape(Circle())

                        Image("camera")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(Color(.systemGray))
                            .frame(width: 32, height: 32)
                            .background(Color(.systemGray5), in: Circle())
                            // Solid ring drawn as a disc behind, so no fringe shows around it.
                            .padding(3)
                            .background(Color(.systemBackground), in: Circle())
                    }
                }
                .buttonStyle(PressableStyle())
                Spacer()
            }

            if HiddenFeature.petColor {
                colorPicker
            }

            TextField("Name", text: $name)
                .textInputAutocapitalization(.words)
                .focused($focusedField, equals: .name)
                .submitLabel(.next)
                .onSubmit { if !primaryDisabled { advance() } }
                // Big like the phone number field, since it's the one thing this step asks for.
                .font(.bouba(.title3))
                .fieldStyle()
                .id(Field.name)
        }
    }

    private var aboutStep: some View {
        VStack(alignment: .leading, spacing: 28) {
            title("A little about \(displayName)")

            VStack(alignment: .leading, spacing: 12) {
                Text("Breed (optional)").font(.bouba(.body, .semibold))
                TextField("Goldendoodle", text: $breed)
                    .textInputAutocapitalization(.words)
                    .focused($focusedField, equals: .breed)
                    .submitLabel(.done)
                    .fieldStyle()
                    .id(Field.breed)
            }

            VStack(alignment: .leading, spacing: 12) {
                Text("Age").font(.bouba(.body, .semibold))
                HStack {
                    Button { if age > 0 { age -= 1 } } label: {
                        Image("minus").font(.system(size: 18, weight: .bold)).frame(width: 36, height: 36)
                    }
                    .buttonStyle(.glass)
                    .buttonBorderShape(.circle)
                    .tint(Color.primary)
                    .accessibilityLabel("Decrease age")
                    Spacer()
                    VStack(spacing: 0) {
                        Text("\(age)").boubaFont(.display).contentTransition(.numericText(value: Double(age)))
                        Text(age == 1 ? "year" : "years").font(.boubaSecondary(.callout)).foregroundStyle(Color.textSecondary)
                    }
                    Spacer()
                    Button { if age < 30 { age += 1 } } label: {
                        Image("plus").font(.system(size: 18, weight: .bold)).frame(width: 36, height: 36)
                    }
                    .buttonStyle(.glass)
                    .buttonBorderShape(.circle)
                    .tint(Color.primary)
                    .accessibilityLabel("Increase age")
                }
                .animation(.snappy, value: age)
                .boubaFeedback(.boubaTick, trigger: age)
                .staticCard(padding: 14)
            }

            VStack(alignment: .leading, spacing: 12) {
                Text("Size").font(.bouba(.body, .semibold))
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                    ForEach(PetSize.choices, id: \.self) { s in
                        Button {
                            size = s
                        } label: {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(s.label).font(.bouba(.body, .semibold)).foregroundStyle(.primary)
                                Text(s.detail).font(.boubaSecondary(.subhead)).foregroundStyle(Color.textSecondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(16)
                            .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                            // Flat with a hairline, like the role cards on the welcome screen.
                            .overlay {
                                RoundedRectangle(cornerRadius: 20, style: .continuous)
                                    .strokeBorder(size == s ? Color.boubaOrange : Color(.systemGray5), lineWidth: size == s ? 2.5 : 1)
                            }
                            // Colors and border snap; only the pop below animates.
                            .transaction { $0.animation = nil }
                        }
                        .buttonStyle(InstantSelectStyle())
                        .accessibilityAddTraits(size == s ? .isSelected : [])
                        .selectionPop(size == s)
                    }
                }
                .boubaFeedback(.boubaSelect, trigger: size)
            }
        }
    }

    private var routineStep: some View {
        VStack(alignment: .leading, spacing: 20) {
            if scan?.species == species {
                title("Did we get \(displayName)'s day right?", "We read this from your note. Tap to add or remove, and fine-tune times later.")
                scannedBanner
            } else {
                title("What does a typical day look like?", "Tap to add. You can fine-tune times and details later.")
            }

            VStack(spacing: 10) {
                ForEach(routineOptions) { s in
                    let isOn = routine.contains(s.id)
                    Button {
                        if isOn { routine.remove(s.id) } else { routine.insert(s.id) }
                    } label: {
                        HStack(spacing: 14) {
                            IconTile(kind: s.kind, size: 42)
                                .saturation(isOn ? 1 : 0)
                                .opacity(isOn ? 1 : 0.5)
                                .instantSelection()
                            VStack(alignment: .leading, spacing: 2) {
                                Text(s.title).font(.bouba(.callout, .semibold)).foregroundStyle(.primary)
                                Text(s.time.timeString)
                                    .font(.boubaSecondary(.callout))
                                    .foregroundStyle(Color.textSecondary)
                            }
                            Spacer()
                            Image(isOn ? "check-circle" : "plus-circle")
                                .font(.system(size: 24))
                                .foregroundStyle(isOn ? Color.boubaOrange : Color(.systemGray3))
                                .instantSelection()
                        }
                        .card(padding: 12, radius: 18)
                    }
                    .buttonStyle(InstantSelectStyle())
                    .accessibilityAddTraits(isOn ? .isSelected : [])
                    .boubaFeedback(.boubaSelect, trigger: isOn)
                }
            }
        }
    }

    /// Tells the owner the rest of onboarding is filled in too, so they know to glance at it.
    private var scannedBanner: some View {
        HStack(alignment: .top, spacing: 12) {
            Image("note")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(Color.textTertiary)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 8) {
                Text("We also filled in \(displayName)'s profile and vet details from your note.")
                    .font(.boubaSecondary(.subhead))
                    .foregroundStyle(Color.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                NoBackendTag(detail: "A sample note, not yours")
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var emergencyStep: some View {
        VStack(alignment: .leading, spacing: 22) {
            title("Just in case", Text("Caretakers can open this anytime from Emergency info on the Activity screen."))

            VStack(spacing: 10) {
                TextField("Vet clinic", text: $vetName).fieldStyle()
                TextField("Vet phone", text: $vetPhone).keyboardType(.phonePad).fieldStyle()
            }

            if HiddenFeature.vetPermission {
                VetPermissionPicker(petName: displayName, selection: $permission)
            }
        }
    }

    // MARK: Invite

    private var inviteStep: some View {
        VStack(alignment: .leading, spacing: 22) {
            title("Invite someone to help?", "Share \(displayName)'s care with a sitter or co-owner. You can always do this later.")

            VStack(spacing: 10) {
                TextField("Their name", text: $invite.name)
                    .textContentType(.name)
                    .textInputAutocapitalization(.words)
                    .focused($focusedField, equals: .inviteName)
                    .submitLabel(.done)
                    .fieldStyle()
                    .id(Field.inviteName)
                PhoneNumberField(text: $invite.phoneText)
                    .fieldStyle()
                Text(error ?? (PhoneFormat.isHopeless(invite.phoneText)
                               ? "Enter a 10-digit US number, or start with + and the country code."
                               : "They'll join by signing in to Bouba with this number."))
                    .font(.boubaSecondary(.footnote))
                    .foregroundStyle(error == nil ? Color.textSecondary : Color.dangerText)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 4)
            }

            VStack(spacing: 10) {
                ForEach([Role.sitter, .owner], id: \.self) { role in
                    SelectionCard(isSelected: invite.role == role, radius: 18, padding: 14) {
                        invite.role = role
                    } content: {
                        HStack(spacing: 14) {
                            Image(role.symbol)
                                .font(.system(size: 20))
                                .foregroundStyle(Color.boubaOrange)
                                .frame(width: 30)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(role.inviteLabel).font(.bouba(.callout, .semibold)).foregroundStyle(.primary)
                                Text(role.detail).font(.boubaSecondary(.subhead)).foregroundStyle(Color.textSecondary)
                                    .multilineTextAlignment(.leading)
                            }
                        }
                    }
                }
                .boubaFeedback(.boubaSelect, trigger: invite.role)
            }
        }
    }

    // MARK: Share

    private var shareStep: some View {
        VStack(alignment: .leading, spacing: 22) {
            title("\(invite.trimmedName) is invited!",
                  "When they sign in to Bouba with \(invite.phone?.formatted ?? "their number"), they'll meet \(displayName) and see everything you've set up. Send them a text so they know.")

            if let phone = invite.phone {
                // Done below is the step's main action, so this one is glass.
                TextInviteButton(name: invite.trimmedName, phone: phone, petName: displayName, isPrimary: false)
            }
        }
    }
}
