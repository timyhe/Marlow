import SwiftUI
import PhotosUI
import UniformTypeIdentifiers

struct RoutineSuggestion: Identifiable {
    let id: String
    let kind: TaskKind
    let title: String
    let hour: Int
    let minute: Int
    let amount: String
    var selectedByDefault = true

    var timeString: String { Date().at(hour: hour, minute: minute).timeString }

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
        case .other:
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
    @State private var photoItem: PhotosPickerItem?
    @State private var avatarColor = 0
    @State private var routine: Set<String> = []
    @State private var vetName = ""
    @State private var vetPhone = ""
    @State private var permission: VetPermission = .anytime
    @State private var home = HomeAccess()
    @State private var homePrefilled = false
    /// The note the owner scanned, if any. Its answers fill in every step.
    @State private var scan: NoteScanResult?
    @State private var showNoteSources = false
    @State private var showCamera = false
    @State private var showNotePhotos = false
    @State private var notePhotoItem: PhotosPickerItem?
    @State private var showNoteFiles = false
    @State private var showScanner = false
    @State private var invite = Caretaker(name: "", role: .temporary,
                                          color: [Color.purple, .pink, .teal, .indigo, .mint, .blue].randomElement() ?? .purple,
                                          notifyOnComplete: true, isPending: true)
    /// Set once the owner creates the invite link, so the caretaker is saved with the pet.
    @State private var inviteCreated = false
    @State private var linkCopied = false
    @FocusState private var focusedField: Field?

    private enum Field { case name, breed, address, entry, code, wifiName, wifiPassword, homeNotes }

    private let totalSteps = 8
    private enum StepID { static let routine = 3, home = 5, invite = 6, share = 7 }
    private var inviteName: String { invite.name.trimmingCharacters(in: .whitespaces) }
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
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    stepContent
                        .offset(x: backDrag)
                        .id(step)
                        .transition(reduceMotion ? .opacity
                                    : .asymmetric(insertion: .move(edge: goingBack ? .leading : .trailing).combined(with: .opacity),
                                                  removal: .move(edge: goingBack ? .trailing : .leading).combined(with: .opacity)))
                }
                .padding(24)
                // Room to scroll the last field above the floating button while the keyboard is up.
                .padding(.bottom, 72)
            }
            .scrollDismissesKeyboard(.interactively)
            // The button floats over the content, so fields scroll beneath it instead of being cut off by a band.
            .safeAreaInset(edge: .bottom, spacing: 0) {
                PrimaryButton(title: primaryTitle) { advance() }
                    .disabled(primaryDisabled)
                    .padding(.horizontal, 24)
                .padding(.bottom, 12)
            }
            .scrollEdgeEffectHidden(true, for: .bottom)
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
            if step > 0 {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Back", icon: "chevron-left") {
                        go(to: step - 1)
                    }
                    .tint(Color.primary)
                }
            }
            if step == StepID.home {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Skip") { skipHome() }
                        .font(.bouba(.callout, .semibold))
                        .tint(Color.primary)
                }
            }
            if step == StepID.invite {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Skip") { finish() }
                        .font(.bouba(.callout, .semibold))
                        .tint(Color.primary)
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
        home = result.home
        homePrefilled = true
        go(to: StepID.routine)
    }

    private var primaryTitle: String {
        switch step {
        case StepID.routine where scan?.species == species: return "Looks right"
        case StepID.invite: return "Create invite link"
        case StepID.share: return "Done"
        default: return "Continue"
        }
    }

    private var primaryDisabled: Bool {
        switch step {
        case 1: return name.trimmingCharacters(in: .whitespaces).isEmpty
        case StepID.invite: return inviteName.isEmpty
        default: return false
        }
    }

    private func advance() {
        if step == StepID.invite {
            invite.name = inviteName
            if invite.role == .coOwner { invite.canEditTasks = true }
            inviteCreated = true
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

    /// Skipping clears anything half-typed, so a skipped step saves nothing.
    private func skipHome() {
        focusedField = nil
        home = HomeAccess()
        go(to: StepID.invite)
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
                    guard step > 0, horizontal, caught != nil || value.startLocation.x < 32 else {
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

    private func finish() {
        let suggestions = routineOptions.filter { routine.contains($0.id) }
        var pet = Pet(
            name: name.trimmingCharacters(in: .whitespaces),
            species: species,
            breed: breed,
            age: age,
            size: size,
            photo: photo,
            color: Self.avatarColors[avatarColor],
            tasks: suggestions.map {
                CareTask(kind: $0.kind, title: $0.title, hour: $0.hour, minute: $0.minute, amount: $0.amount,
                         isTimeSensitive: $0.kind == .medication)
            },
            contacts: [Contact(name: store.ownerName, relation: "Owner", phone: "(917) 555-0101")]
        )
        pet.vet = VetInfo(clinic: vetName, phone: vetPhone, permission: permission)
        if let scan, scan.species == species {
            pet.mustNotEat = scan.mustNotEat
            pet.medical = scan.medical
        }
        // The first pet's details become the shared base; later pets keep only what they change.
        if store.sharedHome.isEmpty { store.sharedHome = home.trimmed }
        pet.home = home.overrides(relativeTo: store.sharedHome)
        if inviteCreated { pet.caretakers.append(invite) }
        store.addPet(pet)
        if isSheet {
            dismiss()
        } else {
            store.startAsOwner()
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
        case StepID.home: homeStep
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
                ForEach(Species.allCases) { s in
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
                                    Self.avatarColors[avatarColor]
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

            colorPicker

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

    /// Avatar colors to pick from; orange (index 0) is the default.
    static let avatarColors: [Color] = [
        .boubaOrange,  // the brand orange
        Color(red: 1.0, green: 0.42, blue: 0.68),   // pink
        Color(red: 0.56, green: 0.40, blue: 0.95),  // purple
        Color(red: 0.20, green: 0.58, blue: 1.0),   // blue
        Color(red: 0.10, green: 0.68, blue: 0.70),  // teal
        Color(red: 0.20, green: 0.72, blue: 0.45),  // green
    ]

    private var colorPicker: some View {
        HStack(spacing: 14) {
            ForEach(Self.avatarColors.indices, id: \.self) { i in
                let selected = avatarColor == i
                Button {
                    avatarColor = i
                } label: {
                    Circle()
                        .fill(Self.avatarColors[i])
                        .frame(width: 32, height: 32)
                        .padding(4)
                        .overlay(
                            Circle().strokeBorder(selected ? Self.avatarColors[i] : .clear, lineWidth: 2.5)
                        )
                }
                .buttonStyle(InstantSelectStyle())
                .accessibilityLabel(["Orange", "Pink", "Purple", "Blue", "Teal", "Green"][i])
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
        // One haptic for the row; on each swatch it fired once per swatch.
        .boubaFeedback(.boubaTick, trigger: avatarColor)
        .frame(maxWidth: .infinity)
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
                    ForEach(PetSize.allCases) { s in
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
                                Text([s.timeString, s.amount].filter { !$0.isEmpty }.joined(separator: " · "))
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
        HStack(spacing: 12) {
            Image("note")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(Color.textTertiary)
                .frame(width: 28)
            Text("We also filled in \(displayName)'s profile, vet and home details from your note.")
                .font(.boubaSecondary(.subhead))
                .foregroundStyle(Color.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var emergencyStep: some View {
        VStack(alignment: .leading, spacing: 22) {
            title("Just in case", Text("Caretakers can open this anytime by tapping your pet's photo."))

            VStack(spacing: 10) {
                TextField("Vet clinic", text: $vetName).fieldStyle()
                TextField("Vet phone", text: $vetPhone).keyboardType(.phonePad).fieldStyle()
            }

            VStack(alignment: .leading, spacing: 10) {
                Text("If \(displayName) seems unwell, a caretaker can…").font(.bouba(.body, .semibold))
                ForEach(VetPermission.allCases) { p in
                    SelectionCard(isSelected: permission == p, radius: 18, padding: 14) {
                        permission = p
                    } content: {
                        HStack(spacing: 14) {
                            Image(p.symbol)
                                .font(.system(size: 20))
                                .foregroundStyle(Color.boubaOrange)
                                .frame(width: 30)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(p.label).font(.bouba(.callout, .semibold)).foregroundStyle(.primary)
                                Text(p.detail).font(.boubaSecondary(.subhead)).foregroundStyle(Color.textSecondary)
                                    .multilineTextAlignment(.leading)
                            }
                        }
                    }
                }
                .boubaFeedback(.boubaSelect, trigger: permission)
            }
        }
    }

    // MARK: Getting in

    private var homeStep: some View {
        VStack(alignment: .leading, spacing: 22) {
            title("Getting in", store.sharedHome.isEmpty
                  ? "Everything a caretaker needs at the door. Only people you invite can see it, and you can add it later."
                  : "Filled in from your shared details on the Me tab. Change anything that's different for \(displayName).")

            VStack(spacing: 16) {
                TextField("Street, apartment", text: $home.address, axis: .vertical)
                    .textContentType(.fullStreetAddress)
                    .focused($focusedField, equals: .address)
                    .labeledField("Address")
                    .id(Field.address)
                TextField("Buzzer, side door, key under the mat…", text: $home.entry, axis: .vertical)
                    .focused($focusedField, equals: .entry)
                    .labeledField("How to get in")
                    .id(Field.entry)
                TextField("Code", text: $home.code)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                    .focused($focusedField, equals: .code)
                    .submitLabel(.next)
                    .onSubmit { focusedField = .wifiName }
                    .labeledField("Door or lockbox code")
                    .id(Field.code)
                TextField("Network", text: $home.wifiName)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                    .focused($focusedField, equals: .wifiName)
                    .submitLabel(.next)
                    .onSubmit { focusedField = .wifiPassword }
                    .labeledField("Wi-Fi name")
                    .id(Field.wifiName)
                TextField("Password", text: $home.wifiPassword)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                    .focused($focusedField, equals: .wifiPassword)
                    .submitLabel(.next)
                    .onSubmit { focusedField = .homeNotes }
                    .labeledField("Wi-Fi password")
                    .id(Field.wifiPassword)
                TextField("Alarm, parking, trash day…", text: $home.notes, axis: .vertical)
                    .focused($focusedField, equals: .homeNotes)
                    .labeledField("Other notes")
                    .id(Field.homeNotes)
            }
        }
        .onAppear {
            // Start from the shared Getting in details, once, so going back doesn't undo edits.
            guard !homePrefilled else { return }
            homePrefilled = true
            if home.isEmpty { home = store.sharedHome }
        }
    }

    // MARK: Invite

    private var inviteStep: some View {
        VStack(alignment: .leading, spacing: 22) {
            title("Invite someone to help?", "Share \(displayName)'s care with a sitter or co-owner. You can always do this later.")

            TextField("Their name", text: $invite.name)
                .textContentType(.name)
                .textInputAutocapitalization(.words)
                .submitLabel(.done)
                .fieldStyle()

            VStack(spacing: 10) {
                ForEach([CaretakerRole.temporary, .coOwner]) { role in
                    SelectionCard(isSelected: invite.role == role, radius: 18, padding: 14) {
                        invite.role = role
                    } content: {
                        HStack(spacing: 14) {
                            Image(role.symbol)
                                .font(.system(size: 20))
                                .foregroundStyle(Color.boubaOrange)
                                .frame(width: 30)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(role.label).font(.bouba(.callout, .semibold)).foregroundStyle(.primary)
                                Text(role.detail).font(.boubaSecondary(.subhead)).foregroundStyle(Color.textSecondary)
                                    .multilineTextAlignment(.leading)
                            }
                        }
                    }
                }
                .boubaFeedback(.boubaSelect, trigger: invite.role)
            }

            if invite.role == .temporary {
                VStack(alignment: .leading, spacing: 10) {
                    Text("How long are they caring for \(displayName)?").font(.bouba(.body, .semibold))
                    RangeCalendar(start: $invite.start, end: $invite.end)
                    Text(sitterLength)
                        .font(.boubaSecondary(.subhead))
                        .foregroundStyle(Color.textSecondary)
                }
                // Unfolds from under the role it belongs to instead of only fading in.
                .transition(.scale(scale: 0.95, anchor: .top).combined(with: .opacity))
            }
        }
        .animation(.snappy, value: invite.role)
    }

    private var sitterLength: String {
        let days = (Calendar.current.dateComponents([.day], from: invite.start.startOfDay, to: invite.end.startOfDay).day ?? 0) + 1
        return "\(days) day\(days == 1 ? "" : "s"). Access ends automatically after \(invite.end.shortDay)."
    }

    // MARK: Share

    private var inviteMessage: String {
        "Hi \(inviteName)! I'm using Bouba to share everything about caring for \(displayName). Tap to join: \(invite.inviteURL.absoluteString)"
    }

    private var shareStep: some View {
        VStack(alignment: .leading, spacing: 22) {
            title("Send \(inviteName) the link", "They'll meet \(displayName) and see everything you've set up.")

            HStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("bouba.app/join/\(invite.inviteCode)")
                        .font(.bouba(.body, .semibold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    Text(invite.role == .temporary ? "\(invite.role.label) · \(invite.accessSummary)" : invite.role.label)
                        .font(.boubaSecondary(.subhead))
                        .foregroundStyle(Color.textSecondary)
                }
                Spacer(minLength: 8)
                Button {
                    UIPasteboard.general.string = invite.inviteURL.absoluteString
                    withAnimation { linkCopied = true }
                } label: {
                    Image(linkCopied ? "check-circle" : "copy")
                        .font(.system(size: 16, weight: .semibold))
                        // The copy icon swaps to a check as one symbol, not two overlapping images.
                        .contentTransition(.symbolEffect(.replace, options: .speed(2)))
                        .foregroundStyle(Color.textSecondary)
                        .frame(width: 36, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(PressableStyle())
                .accessibilityLabel(linkCopied ? "Invite link copied" : "Copy invite link")
                .copiedFeedback($linkCopied)
                ShareLink(item: invite.inviteURL,
                          subject: Text("Help care for \(displayName)"),
                          message: Text(inviteMessage)) {
                    Image("share")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Color.textSecondary)
                        .frame(width: 36, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(PressableStyle())
                .accessibilityLabel("Share invite link")
            }
            .fieldStyle()
        }
    }
}
