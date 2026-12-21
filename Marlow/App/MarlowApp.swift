import SwiftUI

@main
struct MarlowApp: App {
    @State private var store = AppStore()

    init() {
        AlloFont.register()
        AlloFont.applyAppearance()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
                // Buttons and icons default to black; orange is opted into where it marks an action or selection.
                .tint(Color.primary)
        }
    }
}

/// The app's light/dark setting, chosen on the Me tab. Stored in UserDefaults so it survives relaunch.
/// How the Activity page lays out the day's tasks, chosen on the Me tab. Stored in UserDefaults.
enum ActivityLayout: String, CaseIterable, Identifiable {
    case grid, list
    var id: String { rawValue }
    static let storageKey = "activityLayout"

    var title: String {
        switch self {
        case .grid: "Grid"
        case .list: "List"
        }
    }
}

enum AppAppearance: String, CaseIterable, Identifiable {
    case light, dark, system
    var id: String { rawValue }
    static let storageKey = "appearance"

    var title: String {
        switch self {
        case .light: "Light"
        case .dark: "Dark"
        case .system: "System"
        }
    }

    var interfaceStyle: UIUserInterfaceStyle {
        switch self {
        case .light: .light
        case .dark: .dark
        case .system: .unspecified
        }
    }

    /// Overrides the style on every window, so sheets, full-screen covers and UIKit-drawn colors follow too
    /// (`.preferredColorScheme(nil)` doesn't reliably hand control back to the system).
    @MainActor func apply() {
        for case let scene as UIWindowScene in UIApplication.shared.connectedScenes {
            for window in scene.windows { window.overrideUserInterfaceStyle = interfaceStyle }
        }
    }
}

struct RootView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    /// Set while the app is away, so returning catches up on what changed (a completion from the widget, say).
    @State private var wasInBackground = false

    private var showsApp: Bool {
        store.isSignedIn && store.finishedOnboarding && !store.pets.isEmpty
    }

    var body: some View {
        let _ = AlloFont.setContentSize(dynamicTypeSize)
        ZStack {
            // Finishing onboarding slides it down off the screen (a fade with Reduce Motion), revealing the
            // Activity screen already in place underneath.
            if store.phase == .launching {
                LaunchView()
                    .transition(.opacity) // design-check: allow (launch screen dissolving away, not a state change)
            } else if store.offlineAtLaunch {
                // Opened with no connection: the app's shape, with the offline toast's Retry on top.
                SkeletonAppView()
                    .transition(.identity)
            } else if let error = store.loadError, !store.hasLoaded {
                LoadFailedView(message: error)
            } else if showsApp {
                MainTabView()
                    // Swipe in from the left edge, or tap the pet's photo, for the pets drawer.
                    .petDrawer()
                    .transition(.identity)
            } else {
                WelcomeView()
                    .transition(reduceMotion ? .opacity : .move(edge: .bottom))
                    .zIndex(1)
            }
        }
        .animation(.marlowScreen, value: showsApp)
        // The launch screen fades into whatever comes next.
        .animation(.easeOut(duration: 0.25), value: store.phase == .launching)
        // New accounts confirm their name next, keyboard up, so the toast sits at the top, clear of it.
        // Someone going straight into the app gets it in Activity's toasts above the tab bar instead,
        // since up here it covered the date.
        .overlay(alignment: .top) {
            // No stack spacing: an empty toast would still draw it and push the other down.
            VStack(spacing: 0) {
                if !showsApp { SignedInToast().padding(.bottom, store.accountToast > 0 ? 10 : 0) }
                // Everywhere, at the top: the bottom holds Activity's own toasts and the keyboard.
                OfflineToast()
            }
            .padding(.top, 8)
        }
        // Swipe in from the right edge for the debug switches.
        .debugPanel()
        // Meeting a pet just joined during onboarding opens over everything, so finishing can
        // reveal the app that's already underneath.
        .fullScreenCover(isPresented: Binding(
            get: { store.meetPetID != nil },
            set: { if !$0 { store.meetPetID = nil } }
        )) {
            if let petID = store.meetPetID {
                NavigationStack {
                    MeetThePetView(petID: petID, onFinish: {
                        store.finishedOnboarding = true
                        store.meetPetID = nil
                    })
                }
            }
        }
        .alert("Couldn't save that", isPresented: Binding(
            get: { store.alertMessage != nil },
            set: { if !$0 { store.alertMessage = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(store.alertMessage ?? "")
        }
        // Coming back runs background → inactive → active, so remember the trip through background.
        .onChange(of: scenePhase) { _, new in
            if new == .background { wasInBackground = true }
            if new == .active, wasInBackground {
                wasInBackground = false
                store.becameActive()
            }
        }
        .font(.marlow(.body))
        .onChange(of: store.appearance, initial: true) { _, new in new.apply() }
        // Allo is built at a fixed size per text-size setting, so rebuild the tree when it changes.
        .id(dynamicTypeSize)
    }
}

/// "Signed in" once the code checks out, or "Signed out" after signing out, then gone on its own. The root
/// shows it during onboarding and Activity in the app; each places it.
struct SignedInToast: View {
    /// How long to wait before showing it, so it isn't spent under onboarding sliding away.
    var delay: Duration = .zero

    @Environment(AppStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = false

    var body: some View {
        ZStack {
            if shown {
                HStack(spacing: 10) {
                    Image("check-circle-line")
                        .font(.system(size: 22))
                        .foregroundStyle(Color.marlowGreen)
                    Text(store.accountToastKind.label)
                        .font(.marlow(.callout, .semibold))
                        .lineLimit(1)
                }
                // The check sits centered in the capsule's round end: as far from the left as from the top.
                .padding(.leading, 12)
                .padding(.trailing, 18)
                .padding(.vertical, 12)
                .glassEffect(.regular, in: .capsule)
                .accessibilityElement(children: .combine)
                .transition(reduceMotion ? .opacity : .scale(scale: 0.8).combined(with: .opacity))
            }
        }
        .task(id: store.accountToast) {
            // Dismissed early (switching tabs), not run out: leave the way it would have.
            guard store.accountToast > 0 else {
                withAnimation(reduceMotion ? .marlowFade : .marlowToastExit) { shown = false }
                return
            }
            if delay > .zero {
                guard (try? await Task.sleep(for: delay)) != nil else { return }
            }
            withAnimation(reduceMotion ? .marlowFade : .marlowToast) { shown = true }
            guard (try? await Task.sleep(for: .seconds(2.5))) != nil else { return }
            withAnimation(reduceMotion ? .marlowFade : .marlowToastExit) {
                shown = false
                store.accountToast = 0
            }
        }
    }
}

/// "Update sent" after posting an update, then gone on its own. Drawn like the sign-in toast.
struct UpdateSentToast: View {
    @Environment(AppStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = false

    var body: some View {
        ZStack {
            if shown {
                HStack(spacing: 10) {
                    Image("check-circle-line")
                        .font(.system(size: 22))
                        .foregroundStyle(Color.marlowGreen)
                    Text("Update sent")
                        .font(.marlow(.callout, .semibold))
                        .lineLimit(1)
                }
                .padding(.leading, 12)
                .padding(.trailing, 18)
                .padding(.vertical, 12)
                .glassEffect(.regular, in: .capsule)
                .accessibilityElement(children: .combine)
                .transition(reduceMotion ? .opacity : .scale(scale: 0.8).combined(with: .opacity))
            }
        }
        .task(id: store.updateSentToast) {
            guard store.updateSentToast > 0 else { return }
            // Let the sheet slide away first, so the toast isn't spent behind it.
            guard (try? await Task.sleep(for: .seconds(0.4))) != nil else { return }
            withAnimation(reduceMotion ? .marlowFade : .marlowToast) { shown = true }
            guard (try? await Task.sleep(for: .seconds(2.5))) != nil else { return }
            withAnimation(reduceMotion ? .marlowFade : .marlowToastExit) { shown = false }
        }
    }
}

/// Shown for the moment it takes to find a stored session and load it: the orange wordmark in the middle of the page,
/// drawn exactly as the system launch screen draws it (same image, same size, centered), so the two meet without a jump.
private struct LaunchView: View {
    var body: some View {
        Image("LaunchWordmark")
            .accessibilityHidden(true)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color("LaunchBackground"))
            .ignoresSafeArea()
            .allowsHitTesting(false)
    }
}

/// The app as it opens with nothing loaded yet, drawn like the Activity page: the glass header (pet photo,
/// date pill, updates bell), the task cards in the chosen grid or list, and the tab bar. Gray shapes stand in
/// for the content, and a soft shine sweeps across them together. Shown when launching offline, under the offline toast.
private struct SkeletonAppView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { geo in
            // One sweep across the screen, then a pause. Still under Reduce Motion.
            TimelineView(.animation(paused: reduceMotion)) { timeline in
                let cycle = 3.4, sweep = 2.0
                let t = timeline.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: cycle)
                page
                    .environment(\.skeletonShine, reduceMotion ? nil : SkeletonShine(
                        progress: min(t / sweep, 1), screenWidth: geo.size.width))
            }
        }
        .background(Color.pageBackground.ignoresSafeArea())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Loading")
    }

    private var page: some View {
        VStack(spacing: 16) {
            header
            if store.activityLayout == .list { list } else { grid }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .overlay(alignment: .bottom) { tabBar }
    }

    // MARK: Header

    private let headerHeight = ActivityView.headerHeight

    private var header: some View {
        GlassEffectContainer(spacing: 12) {
            HStack(spacing: 0) {
                Bone(Circle()).frame(width: headerHeight - 8, height: headerHeight - 8)
                    .frame(width: headerHeight, height: headerHeight)
                    .glassEffect(.regular, in: .circle)
                Spacer(minLength: 8)
                HStack(spacing: 8) {
                    Bone(RoundedRectangle(cornerRadius: 5, style: .continuous)).frame(width: 18, height: 18)
                    Bone(Capsule()).frame(width: 84, height: 14)
                }
                .padding(.horizontal, 18)
                .frame(height: headerHeight)
                .glassEffect(.regular, in: .capsule)
                Spacer(minLength: 8)
                Bone(Circle()).frame(width: 20, height: 20)
                    .frame(width: headerHeight, height: headerHeight)
                    .glassEffect(.regular, in: .circle)
            }
        }
        .padding(.top, 8)
    }

    // MARK: Tasks

    private let titleWidths: [CGFloat] = [96, 72, 110, 84, 100, 66]

    /// Two to a row, like `TaskCard`: icon tile, title and time, then the Complete button.
    private var grid: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
            ForEach(0..<6, id: \.self) { i in
                VStack(alignment: .leading, spacing: 0) {
                    Bone(RoundedRectangle(cornerRadius: 12, style: .continuous)).frame(width: 40, height: 40)
                    Spacer(minLength: 16)
                    VStack(alignment: .leading, spacing: 7) {
                        Bone(Capsule()).frame(width: titleWidths[i], height: 14)
                        Bone(Capsule()).frame(width: 56, height: 12)
                    }
                    Spacer(minLength: 14)
                    Bone(Capsule()).frame(height: 44)
                }
                .outlinedCard(padding: 12, radius: 24)
            }
        }
    }

    /// One card of rows, like `TaskRow`: icon tile, title and time, and the checkbox.
    private var list: some View {
        let shape = RoundedRectangle(cornerRadius: 24, style: .continuous)
        return VStack(spacing: 0) {
            ForEach(0..<6, id: \.self) { i in
                if i > 0 { Hairline() }
                HStack(spacing: 16) {
                    Bone(RoundedRectangle(cornerRadius: 13, style: .continuous)).frame(width: 44, height: 44)
                    VStack(alignment: .leading, spacing: 7) {
                        Bone(Capsule()).frame(width: titleWidths[i] + 30, height: 15)
                        Bone(Capsule()).frame(width: 60, height: 12)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    Bone(Circle()).frame(width: 28, height: 28).frame(width: 44, height: 44)
                }
                .padding(.leading, 16)
                .padding(.trailing, 8)
                .padding(.vertical, 16)
            }
        }
        .background(Color.cardFill, in: shape)
        .layeredShadow(shape)
    }

    // MARK: Tab bar

    private var tabBar: some View {
        GlassEffectContainer(spacing: 12) {
            HStack(spacing: 12) {
                HStack(spacing: 0) {
                    ForEach(0..<3, id: \.self) { _ in
                        Bone(Circle()).frame(width: 24, height: 24).frame(maxWidth: .infinity)
                    }
                }
                .frame(height: TabBarMetrics.height)
                .glassEffect(.regular, in: .capsule)
                if store.showTabActionButton {
                    Bone(Circle()).frame(width: 24, height: 24)
                        .frame(width: TabBarMetrics.height, height: TabBarMetrics.height)
                        .glassEffect(.regular, in: .circle)
                }
            }
        }
        .padding(.horizontal, TabBarMetrics.inset)
        .padding(.bottom, TabBarMetrics.inset)
        .ignoresSafeArea(.container, edges: .bottom)
    }
}

/// Where the skeleton's shine is in its sweep, shared by every shape so it crosses them as one.
private struct SkeletonShine: Equatable {
    /// 0 when the band is just off the left edge, 1 just off the right.
    var progress: Double
    var screenWidth: CGFloat
}

private extension EnvironmentValues {
    @Entry var skeletonShine: SkeletonShine? = nil
}

/// A gray placeholder shape. The shine is a band placed by the shape's position on screen, so it sweeps
/// across all of them together; it leans, so shapes lower down catch it a moment later.
private struct Bone<S: Shape>: View {
    @Environment(\.skeletonShine) private var shine
    let shape: S
    init(_ shape: S) { self.shape = shape }

    private let band: CGFloat = 180
    private let lean: CGFloat = 0.35

    var body: some View {
        shape.fill(Color.fieldFill)
            .overlay {
                if let shine {
                    GeometryReader { geo in
                        let frame = geo.frame(in: .global)
                        let travel = shine.screenWidth + band * 2 + 900 * lean
                        let center = -band + travel * shine.progress - frame.minY * lean
                        LinearGradient( // design-check: allow (skeleton shine is a glow effect)
                            colors: [Color.cardFill.opacity(0), Color.cardFill.opacity(0.75), Color.cardFill.opacity(0)],
                            startPoint: .leading, endPoint: .trailing)
                        .frame(width: band, height: geo.size.height)
                        .offset(x: center - band / 2 - frame.minX)
                    }
                    .clipShape(shape)
                    .allowsHitTesting(false)
                }
            }
    }
}

/// The first load failed, usually because the phone is offline.
private struct LoadFailedView: View {
    @Environment(AppStore.self) private var store
    let message: String

    var body: some View {
        ContentUnavailableView {
            Label("Can't reach Marlow", image: "warning")
        } description: {
            Text(message).font(.marlowSecondary(.body))
        } actions: {
            Button("Try again") { store.retryLoad() }
                .font(.marlow(.callout, .semibold))
                .foregroundStyle(Color.controlInk)
                .buttonStyle(.glass)
            Button("Sign out") { Task { await store.signOut(announce: true) } }
                .font(.marlow(.callout, .semibold))
                .foregroundStyle(Color.textSecondary)
        }
        .background(Color.surface)
    }
}

struct MainTabView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(AppStore.self) private var store
    /// Kept in the store so the pet drawer can open the pet's profile. Only the tab bar writes through this
    /// binding, so the haptic plays on a tab tap and not when code switches tabs (the drawer has its own).
    private var selection: Binding<Int> {
        Binding {
            store.selectedTab
        } set: { tab in
            guard tab != store.selectedTab else {
                store.tabReselect = (tab, store.tabReselect.count + 1)
                return
            }
            Haptics.play(.marlowSelect)
            store.selectedTab = tab
        }
    }
    @State private var showNewTask = false
    @State private var showPostUpdate = false
    @State private var actionMenuOpen = false

    /// With the action button on, the system tab bar is swapped for `GlassTabBar`, which leaves room for
    /// the orange button beside it (the system bar has no slot for one).
    private var customBar: Bool { store.showTabActionButton }

    var body: some View {
        GeometryReader { _ in
            TabView(selection: selection) {
                Tab(value: 0) {
                    tabPage(ActivityView())
                        .environment(\.isSelectedTab, store.selectedTab == 0)
                } label: { tabIcon("Activity", "clipboard", 0) }
                Tab(value: 1) {
                    tabPage(PetProfileView())
                } label: { tabIcon(store.pet.name, petSymbol, 1) }
                Tab(value: 2) {
                    tabPage(MeView())
                } label: { tabIcon("Me", "person-circle", 2) }
            }
            .tabBarMinimizeBehavior(.never)
            .onAppear { Haptics.prepare() }
            // Moving on is done with the welcome: no toast left to greet the next tab with, or to
            // reappear on returning to Activity.
            .onChange(of: store.selectedTab) { store.accountToast = 0 }
            .tint(Color.primary)
            .overlay {
                // The owner's action menu closes on a tap anywhere else.
                if actionMenuOpen {
                    Color.black.opacity(0.001)
                        .ignoresSafeArea()
                        .onTapGesture {
                            withAnimation(reduceMotion ? nil : .marlowMenuClose) { actionMenuOpen = false }
                        }
                        .accessibilityHidden(true)
                }
            }
            .overlay(alignment: .bottom) {
                if customBar {
                    GlassTabBar(selection: selection, items: [
                        .init(title: "Activity", symbol: "clipboard", tag: 0),
                        .init(title: store.pet.name, symbol: petSymbol, tag: 1),
                        .init(title: "Me", symbol: "person-circle", tag: 2),
                    ]) {
                        TabActionButton(isMenuOpen: $actionMenuOpen, onAddTask: addTask, onPostUpdate: { showPostUpdate = true })
                    }
                    .overlay { if store.activityCalendarOpen { calendarDim } }
                    .padding(.horizontal, TabBarMetrics.inset)
                    .padding(.bottom, TabBarMetrics.inset)
                    .ignoresSafeArea(.container, edges: .bottom)
                }
            }
        }
        // Reaches the screen's bottom edge, so the bar above can sit 21pt from it like the system bar.
        // The pages inside still see the safe area. Without this the bar's own `ignoresSafeArea` had
        // nothing to ignore, the bar sat 34pt higher than `tabBarInset` assumes, and the pages' bottom
        // pills and toasts slid under it.
        .ignoresSafeArea(.container, edges: .bottom)
        .sheet(isPresented: $showNewTask) { TaskEditorSheet(task: nil, petID: store.pet.id).solidSheet() }
        .sheet(isPresented: $showPostUpdate) { PostUpdateSheet().solidSheet() }
        // Just above the tab bar, where Activity's completion toasts appear, on whichever tab it was posted from.
        .overlay(alignment: .bottom) {
            UpdateSentToast()
                .padding(.bottom, TabBarMetrics.height + TabBarMetrics.inset + 10)
        }
    }

    /// A tab's page. Under the custom bar, the system bar is hidden and the page keeps clear of the custom one.
    private func tabPage(_ page: some View) -> some View {
        page
            .tint(Color.primary)
            .toolbarVisibility(customBar ? .hidden : .automatic, for: .tabBar)
            // Read by `.tabBarInset()` inside each page's NavigationStack; an inset applied out here
            // doesn't reach through it.
            .environment(\.tabBarInset, customBar ? max(0, TabBarMetrics.height + TabBarMetrics.inset - Self.windowSafeBottom) : 0)
    }

    /// The screen's bottom safe area (the home indicator). Read from the window: this view ignores the
    /// bottom safe area so the bar can sit 21pt from the edge, so its GeometryReader sees 0 there,
    /// which put the pages' pills and toasts 34pt too high above the bar.
    private static var windowSafeBottom: CGFloat {
        UIApplication.shared.connectedScenes
            .compactMap { ($0 as? UIWindowScene)?.keyWindow }
            .first?.safeAreaInsets.bottom ?? 0
    }

    /// The same light dim the Activity page gets behind its open calendar, laid over the bar's two shapes.
    /// A tap on it closes the calendar instead of switching tabs.
    private var calendarDim: some View {
        let dim = Color.black.opacity(0.12)
        return HStack(spacing: 12) {
            Capsule().fill(dim)
            Circle().fill(dim).frame(width: TabBarMetrics.height)
        }
        .frame(height: TabBarMetrics.height)
        .contentShape(Rectangle())
        .onTapGesture {
            withAnimation(.spring(duration: 0.4, bounce: 0.12)) { store.activityCalendarOpen = false }
        }
        .transition(.opacity) // design-check: allow (dim scrim)
        .accessibilityLabel("Close calendar")
        .accessibilityAddTraits(.isButton)
    }

    private func addTask() {
        store.selectedTab = 0
        showNewTask = true
    }

    /// The pet's species icon, e.g. "dog".
    private var petSymbol: String { store.pet.species.symbol }

    /// Icon-only tab: the solid twin ("dog-fill") when selected, the dimmed outline ("dog-line") when not.
    /// The glass tab bar forces the fill variant and its own tint onto symbol images, so each
    /// icon is drawn into a plain bitmap first; the tab bar then shows it exactly as drawn.
    private func tabIcon(_ title: String, _ symbol: String, _ tag: Int) -> some View {
        let selected = store.selectedTab == tag
        let image = Self.bitmap(symbol: TabBarMetrics.image(for: symbol, selected: selected),
                                size: TabBarMetrics.iconSize(for: symbol),
                                color: selected ? .label : UIColor.label.withAlphaComponent(TabBarMetrics.unselectedOpacity))
        return Label { Text(title) } icon: { Image(uiImage: image) }
            .labelStyle(.iconOnly)
    }

    private static func bitmap(symbol: String, size: CGFloat, color: UIColor) -> UIImage {
        let config = UIImage.SymbolConfiguration(pointSize: size, weight: .medium)
        guard let symbolImage = UIImage(named: symbol, in: nil, with: config)?
            .withTintColor(color, renderingMode: .alwaysOriginal) else { return UIImage() }
        let rendered = UIGraphicsImageRenderer(size: symbolImage.size).image { _ in
            symbolImage.draw(at: .zero)
        }
        return rendered.withRenderingMode(.alwaysOriginal)
    }
}

/// The primary action beside the tab bar, in orange glass: post an update, and for those who can, add
/// a task or check in. With only one thing to do, the button does it.
struct TabActionButton: View {
    @Environment(AppStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Binding var isMenuOpen: Bool
    var onAddTask: () -> Void
    var onPostUpdate: () -> Void

    static var size: CGFloat { TabBarMetrics.height }

    private var canAddTask: Bool { store.canEditTasks(of: store.pet.id) }
    /// An owner asked this sitter to say when they arrive and leave.
    private var checksIn: Bool { !store.isOwner && store.relation(store.me?.id, on: store.pet.id)?.checkInOut == true }

    var body: some View {
        if canAddTask || checksIn {
            Button {
                Haptics.play(.marlowPrimary)
                withAnimation(menuAnimation(opening: !isMenuOpen)) { isMenuOpen.toggle() }
            } label: {
                // One plus that rotates 45° into an ×, rather than swapping
                // images, so the icon visibly morphs as the menu opens and closes.
                face("plus", label: isMenuOpen ? "Close" : "Add")
                    .rotationEffect(.degrees(isMenuOpen ? 45 : 0))
                    .animation(menuAnimation(opening: isMenuOpen), value: isMenuOpen)
            }
            .buttonStyle(.glassProminent)
            .buttonBorderShape(.circle)
            .tint(Color.marlowOrange)
            .overlay(alignment: .bottomTrailing) {
                if isMenuOpen {
                    menu
                        .fixedSize()
                        .offset(y: -(Self.size + 10))
                        .transition(.scale(scale: 0.9, anchor: .bottomTrailing).combined(with: .opacity))
                }
            }
        } else {
            Button {
                Haptics.play(.marlowPrimary)
                onPostUpdate()
            } label: {
                face("paper-plane", label: "Post an update")
            }
            .buttonStyle(.glassProminent)
            .buttonBorderShape(.circle)
            .tint(Color.marlowOrange)
        }
    }

    /// Opens with a touch of spring and closes quicker and flat.
    private func menuAnimation(opening: Bool) -> Animation? {
        reduceMotion ? nil : (opening ? .marlowMenuOpen : .marlowMenuClose)
    }

    private var menu: some View {
        VStack(alignment: .leading, spacing: 0) {
            menuRow("Post an update", icon: "paper-plane-line", action: onPostUpdate)
            if canAddTask {
                Divider().padding(.horizontal, 16)
                menuRow("Add a task", icon: "clipboard-line", action: onAddTask)
            }
            if checksIn {
                let petID = store.pet.id
                let isIn = store.isCheckedIn(on: petID)
                Divider().padding(.horizontal, 16)
                menuRow(isIn ? "Check out" : "Check in", icon: isIn ? "door-closed-line" : "door-open-line") {
                    Haptics.play(.marlowPrimary)
                    Task { await store.toggleCheckIn(on: petID) }
                }
            }
        }
        .padding(.vertical, 6)
        .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
        .accessibilityAction(.escape) { withAnimation(menuAnimation(opening: false)) { isMenuOpen = false } }
    }

    /// Closes the menu and runs the action in the same tap, so its sheet opens straight away.
    private func menuRow(_ title: LocalizedStringKey, icon: String, action: @escaping () -> Void) -> some View {
        Button {
            withAnimation(menuAnimation(opening: false)) { isMenuOpen = false }
            action()
        } label: {
            HStack(spacing: 12) {
                Image(icon).font(.system(size: 19, weight: .medium))
                Text(title).font(.marlow(.body, .semibold))
                Spacer(minLength: 0)
            }
            .foregroundStyle(Color.primary)
            .padding(.horizontal, 18)
            .frame(width: 220, height: 50, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(InstantSelectStyle())
    }

    private func face(_ symbol: String, label: String) -> some View {
        Image(symbol)
            .font(.system(size: 22, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: Self.size - 14, height: Self.size - 14)
            .contentShape(Circle())
            .accessibilityLabel(label)
    }
}

/// A stand-in for the system tab bar, drawn the same way (a glass capsule, icon-only tabs, the selected one
/// on a sliding gray pill) but with an accessory beside it, as the system bar does for search.
enum TabBarMetrics {
    static let height: CGFloat = 62
    /// Distance from the screen's sides and bottom, as the system bar sits.
    static let inset: CGFloat = 21
    /// Tab icon size. The pet faces (dog, cat, paw) are wide and short, so at the shared size they read
    /// smaller than the clipboard and person beside them; they get a step up.
    static func iconSize(for symbol: String) -> CGFloat {
        ["dog", "cat", "paw"].contains(symbol) ? 25 : 21
    }
    /// Selection shows in the drawing too: solid when selected, outline when not.
    static func image(for symbol: String, selected: Bool) -> String {
        symbol + (selected ? "-fill" : "-line")
    }
    /// Outlines carry less ink than solids, so they are dimmed less than a solid would be.
    static let unselectedOpacity: Double = 0.55
}

struct TabBarItem: Identifiable {
    let title: String
    let symbol: String
    let tag: Int
    var id: Int { tag }
    var iconSize: CGFloat { TabBarMetrics.iconSize(for: symbol) }
}

struct GlassTabBar<Accessory: View>: View {
    @Binding var selection: Int
    let items: [TabBarItem]
    @ViewBuilder var accessory: Accessory

    @Namespace private var pill
    @Environment(\.accessibilityReduceMotion) private var reduceMotion


    var body: some View {
        GlassEffectContainer(spacing: 12) {
            HStack(spacing: 12) {
                HStack(spacing: 0) {
                    ForEach(items) { item in tab(item) }
                }
                .padding(4)
                .frame(height: TabBarMetrics.height)
                .glassEffect(.regular.interactive(), in: .capsule)

                // Above the tabs: an owner's menu opens out of the button over the capsule, and its
                // lower item would otherwise lose taps to the tabs underneath.
                accessory
                    .zIndex(1)
            }
        }
    }

    private func tab(_ item: TabBarItem) -> some View {
        let selected = selection == item.tag
        return Button {
            withAnimation(reduceMotion ? nil : .marlowMove) { selection = item.tag }
        } label: {
            Image(TabBarMetrics.image(for: item.symbol, selected: selected))
                .font(.system(size: item.iconSize, weight: .medium))
                .foregroundStyle(selected ? Color.primary : Color.primary.opacity(TabBarMetrics.unselectedOpacity))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background {
                    if selected {
                        Capsule()
                            .fill(Color.primary.opacity(0.08))
                            .matchedGeometryEffect(id: "pill", in: pill)
                    }
                }
                .contentShape(Capsule())
        }
        .buttonStyle(InstantSelectStyle())
        .accessibilityLabel(item.title)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

extension EnvironmentValues {
    /// Room to leave at the bottom of a tab's page for the custom tab bar; 0 under the system bar.
    @Entry var tabBarInset: CGFloat = 0
}

extension View {
    /// Keeps a tab page's content and bottom overlays clear of the custom tab bar.
    func tabBarInset() -> some View { modifier(TabBarInsetModifier()) }
}

extension View {
    /// Scrolls this tab page's ScrollView back to the top when its tab is tapped while already selected.
    func scrollsToTopOnTabReselect(_ tab: Int) -> some View { modifier(ScrollToTopOnReselect(tab: tab)) }
}

private struct ScrollToTopOnReselect: ViewModifier {
    let tab: Int
    @Environment(AppStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var position = ScrollPosition(edge: .top)

    func body(content: Content) -> some View {
        content
            .scrollPosition($position)
            .onChange(of: store.tabReselect.count) {
                guard store.tabReselect.tab == tab else { return }
                withAnimation(reduceMotion ? nil : .marlowMove) { position.scrollTo(edge: .top) }
            }
    }
}

private struct TabBarInsetModifier: ViewModifier {
    @Environment(\.tabBarInset) private var inset

    func body(content: Content) -> some View {
        content.safeAreaInset(edge: .bottom, spacing: 0) {
            if inset > 0 {
                Color.clear.frame(height: inset).allowsHitTesting(false)
            }
        }
    }
}
