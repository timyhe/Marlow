import SwiftUI

/// The pets list, tucked under the app on the left. The app slides right as an inset card to reveal it.
/// Opened by tapping the pet's photo in Activity's header or swiping in from the left edge; it follows
/// the finger while it opens, and closes with a tap on the app or a swipe back.
struct PetDrawerHost: ViewModifier {
    @Environment(AppStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.displayScale) private var displayScale
    /// How far the drawer is out while a finger is on it, 0...1; nil when no drag is under way.
    @State private var dragProgress: CGFloat?
    /// True once an edge swipe is far enough out that letting go opens the drawer; the haptic plays then.
    @State private var swipeArmed = false
    /// Set while a swipe opens the drawer, so the tap-to-open haptic doesn't play a second time.
    @State private var openedBySwipe = false
    @State private var screenWidth: CGFloat = 393
    @State private var showEmergency = false
    @State private var showAddPet = false
    /// The pet open in Edit pet, from the selected row's menu.
    @State private var editingPet: Pet?
    /// The pet waiting on the leave or delete confirmation.
    @State private var removal: PetRemoval?
    /// The deleted pet's row while it folds away; the pet stays in the list until the fold ends.
    @State private var fold: RowFold?
    /// True while a swipe on the drawer itself is under the finger, so the row it started on doesn't
    /// also take a tap when the finger lifts.
    @State private var drawerSwiping = false
    /// True while the catcher's drag is under the finger. A cancelled drag never calls `onEnded`, so
    /// this resetting is what puts the drawer back instead of leaving it stuck partway.
    @GestureState private var catcherDragging = false

    /// Most of the screen, leaving a strip of the app showing to tap back to.
    private var drawerWidth: CGFloat { min(screenWidth * 0.82, 350) }
    /// How far an edge swipe has to come out for letting go to open the drawer.
    private var openDistance: CGFloat { drawerWidth * 0.35 }
    private var progress: CGFloat { dragProgress ?? (store.showingPetDrawer ? 1 : 0) }
    /// Close to the display's own corners, so the app reads as the same screen pushed aside.
    static let cornerRadius: CGFloat = 55

    func body(content: Content) -> some View {
        let radius = Self.cornerRadius * min(progress * 4, 1)
        content
            // Offsetting the app moves how it's drawn but not where its UIKit views take touches, so
            // with the drawer out they would catch taps meant for the pet rows. The catcher below
            // handles the strip of app still showing.
            // Keyed to the open state rather than the drag, so the app's views aren't switched on and
            // off on every frame of an edge swipe.
            .allowsHitTesting(!store.showingPetDrawer)
            // As the drawer comes out, the strip of app left showing fades into the page color toward
            // the screen edge. Inside the rounded corners.
            .overlay {
                fade
                    .opacity(progress)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
            }
            .mask {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .ignoresSafeArea()
            }
            // In dark mode the app's edge gets the same hairline ring as the task cards, since a shadow
            // doesn't show on black.
            .overlay {
                if colorScheme == .dark && progress > 0 {
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.14 * min(progress * 4, 1)),
                                      lineWidth: Hairline.width(displayScale))
                        .ignoresSafeArea()
                        .allowsHitTesting(false)
                }
            }
            .overlay {
                if progress > 0 {
                    catcher
                }
            }
            .background {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(Color.surface)
                    .shadow(color: .black.opacity(0.08 * progress), radius: 20)
                    .ignoresSafeArea()
            }
            .offset(x: progress * drawerWidth)
            .background {
                ZStack(alignment: .leading) {
                    Color.drawerBackground.ignoresSafeArea()
                    // Always in place, only hidden while shut: building and tearing it down as a drag
                    // passed through zero made the list flicker.
                    PetDrawer(folding: fold,
                              onEmergency: { showEmergency = true },
                              onAddPet: addPet,
                              onProfile: openProfile,
                              onEdit: { editingPet = $0 },
                              onPick: pick,
                              onRemove: { removal = $0 })
                        .frame(width: drawerWidth)
                        // Drifts in a little behind the app, rather than sitting still.
                        .offset(x: -(1 - progress) * 40)
                        .opacity(progress > 0 ? 1 : 0)
                        .allowsHitTesting(progress > 0)
                        .accessibilityHidden(progress == 0)
                }
            }
            .background { swipeInstallers }
            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { screenWidth = $0 }
            .marlowFeedback(trigger: swipeArmed) { _, armed in armed ? .marlowSelect : nil }
            // Opening with a tap on the pet's photo; a swipe already played its haptic.
            .onChange(of: store.showingPetDrawer) { _, open in
                if open && !openedBySwipe { Haptics.play(.marlowSelect) }
                openedBySwipe = false
            }
            .petRemovalConfirmation($removal, deletePet: delete)
            .sheet(isPresented: $showEmergency) { EmergencySheet().solidSheet() }
            .sheet(item: $editingPet) { EditPetSheet(pet: $0).solidSheet() }
            .sheet(isPresented: $showAddPet) {
                NavigationStack { CreatePetFlow(isSheet: true) }
                    .solidSheet()
            }
    }

    /// The window-level swipes: in from the left edge to open, and left over the open drawer to close.
    private var swipeInstallers: some View {
        ZStack {
            // Swipe left anywhere on the open drawer to close it. A window-level pan, switched on only
            // while the drawer is out: a SwiftUI-attached one blocked the page's taps even while shut.
            DrawerSwipeInstaller(
                isEnabled: store.showingPetDrawer,
                width: drawerWidth,
                onChanged: { dx in
                    drawerSwiping = true
                    dragProgress = min(max(1 + dx / drawerWidth, 0), 1)
                },
                onEnded: { dx, speed in
                    guard dragProgress != nil else { return }
                    endCloseDrag(shut: dx < -drawerWidth * 0.3 || speed < -500)
                })
            .allowsHitTesting(false)
            EdgeSwipeInstaller(
                edge: .leading,
                isEnabled: !store.showingPetDrawer && !store.showingDebugPanel,
                onChanged: { dx in
                    guard !store.showingPetDrawer else { return }
                    dragProgress = min(max(dx / drawerWidth, 0), 1)
                    swipeArmed = dx > openDistance
                },
                onEnded: { dx, speed in
                    guard !store.showingPetDrawer else { return }
                    let open = dx > openDistance || speed > 500
                    // A short flick opens it without ever arming; give it the haptic as it goes.
                    if open && !swipeArmed { Haptics.play(.marlowSelect) }
                    swipeArmed = false
                    openedBySwipe = open
                    withAnimation(.marlowMove) {
                        dragProgress = nil
                        store.showingPetDrawer = open
                    }
                })
            .allowsHitTesting(false)
        }
    }

    /// Light at the drawer's edge, solid by the screen's edge: the gradient spans just the strip of app
    /// still on screen once the drawer is fully out.
    private var fade: some View {
        let page = Color.surface
        let strip = max(screenWidth - drawerWidth, 1) / max(screenWidth, 1)
        return LinearGradient(stops: [ // design-check: allow (fade effect over the app strip)
            .init(color: page.opacity(0.15), location: 0),
            .init(color: page.opacity(0.9), location: strip),
            .init(color: page.opacity(0.9), location: 1),
        ], startPoint: .leading, endPoint: .trailing)
    }

    /// Over the app while the drawer is out: a tap or a swipe back to the left closes it.
    private var catcher: some View {
        Color.clear
            .contentShape(Rectangle())
            .ignoresSafeArea()
            .onTapGesture { close() }
            // Measured on screen: in the catcher's own space the distance changed as the app moved
            // under the finger, which fed back into the drag and made it jitter.
            .gesture(DragGesture(minimumDistance: 10, coordinateSpace: .global)
                .updating($catcherDragging) { _, dragging, _ in dragging = true }
                .onChanged { value in
                    dragProgress = min(max(1 + value.translation.width / drawerWidth, 0), 1)
                }
                .onEnded { value in
                    endCloseDrag(shut: value.translation.width < -drawerWidth * 0.3
                        || value.predictedEndTranslation.width < -drawerWidth * 0.6)
                })
            .onChange(of: catcherDragging) { _, dragging in
                if !dragging, dragProgress != nil { endCloseDrag(shut: false) }
            }
            .accessibilityLabel("Close pets")
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { close() }
    }

    /// Lets go of a drag on an open drawer: it shuts or springs back open.
    private func endCloseDrag(shut: Bool) {
        withAnimation(.marlowMove) {
            dragProgress = nil
            store.showingPetDrawer = !shut
        }
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(0.1))
            drawerSwiping = false
        }
    }

    private func close() {
        withAnimation(reduceMotion ? .marlowFade : .marlowMove) { store.showingPetDrawer = false }
    }

    /// Moves the highlight to the pet, then closes once it has landed, so the choice is seen.
    private func pick(_ pet: Pet) {
        guard !drawerSwiping else { return }
        let changed = pet.id != store.selectedPetID
        // A selection change, on the tap itself so it lands with the highlight moving.
        if changed { Haptics.play(.marlowSelect) }
        withAnimation(reduceMotion ? nil : .marlowMove) { store.selectedPetID = pet.id }
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(changed ? 0.3 : 0.12))
            close()
        }
    }

    private func openProfile() {
        store.selectedTab = 1
        close()
    }

    private func addPet() {
        guard !drawerSwiping else { return }
        close()
        showAddPet = true
    }

    /// Deletes a pet, folding its row away first: squeezed to a flat line, then the line to a dot,
    /// like an old TV switching off. The pet leaves the list once the fold has played, so the gap
    /// closes rather than jumping. Reduce Motion deletes at once.
    private func delete(_ pet: Pet) async {
        if !reduceMotion {
            withAnimation(.marlowMove) { fold = RowFold(pet: pet.id, flat: 1, glow: 1) }
            try? await Task.sleep(for: .seconds(0.18))
            guard fold?.pet == pet.id else { return }
            withAnimation(.marlowPress) {
                fold?.line = 0.01
                fold?.glow = 0
            }
            try? await Task.sleep(for: .seconds(0.16))
        }
        await store.deletePet(pet.id)
        if fold?.pet == pet.id { fold = nil }
    }
}

/// A deleted pet's row folding away, the way an old TV switches off: squeezed to a flat line, then
/// the line to a dot.
private struct RowFold: Equatable {
    let pet: PetID
    /// 1 at full height, 0 once the row is a flat line.
    var flat: CGFloat = 0
    /// 1 at full width, 0 once the line is a dot.
    var line: CGFloat = 1
    /// How bright the line left behind is: up as the row flattens, out as the dot fades.
    var glow: CGFloat = 0
}

extension View {
    /// Hosts the pets drawer under this view. Put it on the main app, below onboarding.
    func petDrawer() -> some View { modifier(PetDrawerHost()) }
}

private struct PetDrawer: View {
    @Environment(AppStore.self) private var store
    @Namespace private var selection
    /// The deleted pet's row while it folds away, if any.
    var folding: RowFold?
    var onEmergency: () -> Void
    var onAddPet: () -> Void
    var onProfile: () -> Void
    var onEdit: (Pet) -> Void
    var onPick: (Pet) -> Void
    var onRemove: (PetRemoval) -> Void

    /// A row's height before it folds, so its slot can close in step with the row. 0 until a row
    /// has been measured, when rows keep their natural height.
    @State private var rowHeight: CGFloat = 0
    /// What a row keeps at the end of the fold, so it shrinks to a line rather than to nothing.
    private let lineHeight: CGFloat = 2

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("Pets")
                    .marlowFont(.largeTitle)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                // The bell has the Activity header's corner, so emergency info lives here.
                // The glass `-line` warning in red, so it reads as urgent.
                Button(action: onEmergency) {
                    Image("warning-line")
                        .font(.system(size: 19, weight: .medium))
                        .foregroundStyle(Color.dangerText)
                        .frame(width: 46, height: 46)
                        .contentShape(Circle())
                }
                .buttonStyle(.glassLabel)
                .glassEffect(.regular.interactive(), in: .circle)
                .accessibilityLabel("Emergency info for \(store.pet.name)")
            }
            // Keeps the title row the button's height so the drawer doesn't shift without it.
            .frame(minHeight: 46)
            .padding(.leading, 2)
            .padding(.top, 8)
            .padding(.bottom, 16)

            ScrollView {
                VStack(spacing: 0) {
                    ForEach(store.pets) { pet in
                        row(pet)
                    }
                }
            }
            .scrollBounceBehavior(.basedOnSize)

            // Anyone can add a pet of their own, sitters included.
            Button(action: onAddPet) {
                HStack(spacing: 10) {
                    Image("plus")
                        .font(.system(size: 20, weight: .semibold))
                    Text("Add pet")
                        .font(.marlow(.title3, .semibold))
                }
                .foregroundStyle(.primary)
                .frame(maxWidth: .infinity)
                // Same height and distance from the bottom as the tab bar, so the two line up.
                .frame(height: TabBarMetrics.height)
                .background(Capsule().fill(Color.primary.opacity(0.08)))
                .contentShape(Capsule())
            }
            .buttonStyle(PressableStyle())
            .padding(.horizontal, 12)
            .padding(.top, 12)
            .padding(.bottom, TabBarMetrics.inset)
        }
        .padding(.horizontal, 16)
        // Measured from the screen's bottom edge, like the tab bar.
        .ignoresSafeArea(.container, edges: .bottom)
    }

    private func row(_ pet: Pet) -> some View {
        let selected = pet.id == store.selectedPetID
        let fold = folding?.pet == pet.id ? folding : nil
        // The slot's height and the row's squashed height: full size, then a flat line, then a dot.
        let height = rowHeight > 0
            ? (rowHeight - lineHeight) * (1 - (fold?.flat ?? 0)) + lineHeight * (fold?.line ?? 1)
            : nil
        return Button { onPick(pet) } label: {
            HStack(spacing: 14) {
                PetAvatar(pet: pet, size: 52, cornerRadius: 15)
                VStack(alignment: .leading, spacing: 2) {
                    Text(pet.name)
                        .font(.marlow(.title3, .semibold))
                        .foregroundStyle(.primary)
                    Text(subtitle(pet))
                        .font(.marlowSecondary(.callout))
                        .foregroundStyle(Color.textSecondary)
                }
                .lineLimit(1)
                Spacer(minLength: 0)
            }
            .padding(.leading, 8)
            .padding(.trailing, selected ? 44 : 8)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                if selected {
                    // Slides from the old pet's row to the new one.
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(Color.primary.opacity(0.06))
                        .matchedGeometryEffect(id: "selection", in: selection)
                }
            }
            .contentShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
        .buttonStyle(DrawerRowStyle())
        .overlay(alignment: .trailing) {
            if selected { moreMenu }
        }
        .accessibilityAddTraits(selected ? .isSelected : [])
        // The row's own height, kept for the fold; a folding row's shrinking frame is ignored.
        .fixedSize(horizontal: false, vertical: true)
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height in
            if fold == nil, height > 0 { rowHeight = height }
        }
        // Squashed into its slot, with a bright line left behind as it flattens.
        .overlay {
            if let fold, fold.glow > 0 {
                Capsule()
                    .fill(Color.primary.opacity(0.4 * fold.glow))
                    .blur(radius: 2)
            }
        }
        .scaleEffect(x: fold?.line ?? 1, y: height.map { max($0 / rowHeight, 0.01) } ?? 1, anchor: .center)
        .frame(height: height)
        .opacity(Double(fold?.line ?? 1))
        .clipped()
        .allowsHitTesting(fold == nil)
    }

    /// The selected pet's actions.
    private var moreMenu: some View {
        Menu {
            Button("Pet profile", icon: store.pet.species.symbol + "-line", action: onProfile)
            if store.isOwner(of: store.pet.id) {
                Button("Edit pet", icon: "pencil-line") { onEdit(store.pet) }
            }
            PetRemovalMenuItem(pet: store.pet, action: onRemove)
        } label: {
            HStack(spacing: 3) {
                ForEach(0..<3, id: \.self) { _ in
                    Circle().frame(width: 4, height: 4)
                }
            }
            .foregroundStyle(.primary)
            .frame(width: 44, height: 44)
            .contentShape(Rectangle())
        }
        .accessibilityLabel("More for \(store.pet.name)")
    }

    /// "Brian’s Goldendoodle", or "Brian’s dog" without a breed. Your own pets just say what they are.
    private func subtitle(_ pet: Pet) -> String {
        let kind = pet.breed.isEmpty ? pet.species.label : pet.breed
        guard !store.isOwner(of: pet.id), let owner = store.ownerName(of: pet.id) else { return kind }
        return "\(owner)’s \(pet.breed.isEmpty ? kind.lowercased() : kind)"
    }
}

/// A pet row: a gray fill and a slight shrink while pressed, the same fill the selected row has.
private struct DrawerRowStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        HeldPress(isPressed: configuration.isPressed) { shown in
            configuration.label
                .animation(.marlowPress) { content in
                    content
                        .background {
                            RoundedRectangle(cornerRadius: 22, style: .continuous)
                                .fill(Color.primary.opacity(shown ? 0.06 : 0))
                        }
                        .scaleEffect(shown ? 0.97 : 1)
                }
        }
    }
}

/// A left swipe over the open drawer, on the window so it works over the drawer's list and buttons
/// without SwiftUI's gesture system in the way. Runs alongside the list's scrolling and only starts on a
/// mostly sideways swipe toward the left; once it starts, the row under the finger loses its tap.
/// Distances are in the window: negative is toward the left.
private struct DrawerSwipeInstaller: UIViewRepresentable {
    var isEnabled: Bool
    var width: CGFloat
    var onChanged: (CGFloat) -> Void
    var onEnded: (CGFloat, CGFloat) -> Void

    func makeUIView(context: Context) -> InstallerView {
        let view = InstallerView()
        view.coordinator = context.coordinator
        return view
    }

    func updateUIView(_ view: InstallerView, context: Context) {
        let c = context.coordinator
        c.isEnabled = isEnabled
        c.width = width
        c.onChanged = onChanged
        c.onEnded = onEnded
        view.installed?.isEnabled = isEnabled
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    final class InstallerView: UIView {
        weak var coordinator: Coordinator?
        private(set) var installed: UIPanGestureRecognizer?

        override func didMoveToWindow() {
            super.didMoveToWindow()
            if let installed { installed.view?.removeGestureRecognizer(installed); self.installed = nil }
            guard let window, let coordinator else { return }
            let pan = UIPanGestureRecognizer(target: coordinator, action: #selector(Coordinator.handle(_:)))
            pan.delegate = coordinator
            pan.isEnabled = coordinator.isEnabled
            window.addGestureRecognizer(pan)
            installed = pan
        }
    }

    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        var isEnabled = false
        var width: CGFloat = 0
        var onChanged: (CGFloat) -> Void = { _ in }
        var onEnded: (CGFloat, CGFloat) -> Void = { _, _ in }

        @objc func handle(_ pan: UIPanGestureRecognizer) {
            let dx = pan.translation(in: pan.view).x
            switch pan.state {
            case .began, .changed: onChanged(dx)
            case .ended: onEnded(dx, pan.velocity(in: pan.view).x)
            case .cancelled, .failed: onEnded(0, 0)
            default: break
            }
        }

        func gestureRecognizer(_ recognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
            guard isEnabled, let window = recognizer.view as? UIWindow,
                  window.rootViewController?.presentedViewController == nil else { return false }
            return touch.location(in: window).x < width
        }

        func gestureRecognizerShouldBegin(_ recognizer: UIGestureRecognizer) -> Bool {
            guard let pan = recognizer as? UIPanGestureRecognizer else { return false }
            let v = pan.velocity(in: pan.view)
            return v.x < 0 && abs(v.x) > abs(v.y) * 1.2
        }

        // Alongside the drawer's list scrolling, so a vertical drag still scrolls it.
        func gestureRecognizer(_ recognizer: UIGestureRecognizer,
                               shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool {
            other.view is UIScrollView
        }
    }
}
