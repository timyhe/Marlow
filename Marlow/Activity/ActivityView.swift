import SwiftUI

/// The "Done!" toast after completing a task, which offers to add a note.
struct CompletionToast: Identifiable, Equatable {
    let id = UUID()
    let taskID: TaskID
    let day: LocalDate
}

/// What restarts the completion toast's timer: a new toast, or letting go of a drag.
private struct ToastTimer: Equatable {
    var toast: CompletionToast?
    var isDragging: Bool
}

/// What restarts the welcome toast's timer: a new pet, or the app coming back to the foreground.
private struct WelcomeTimer: Equatable {
    let petID: PetID?
    let isActive: Bool
}

/// Home screen: today's care for the selected pet.
/// The routine sits in a two-column grid, or one long list card (set on the Me tab).
struct ActivityView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOverOn

    @State private var showNotifications = false
    @State private var detailTask: CareTask?
    @State private var taskToEdit: CareTask?
    @State private var showNewTask = false
    @State private var toast: CompletionToast?
    /// How far the completion toast has been dragged down; up drags are damped.
    @State private var toastDrag: CGFloat = 0
    @Environment(\.scenePhase) private var scenePhase
    /// True while the new-pet toast is on screen.
    @State private var showWelcome = false
    @State private var noteFor: CompletionToast?
    /// Task cards currently on screen, so the Next task pill knows when the next one is out of view.
    @State private var visibleTasks: Set<TaskID> = []
    /// The pill's state from just before the page was pulled past its top or bottom edge. Rubber-banding
    /// pushes cards off screen for a moment; the pill holds still instead of popping up.
    @State private var pillWhileOverscrolled: Bool?
    /// True while the page is pulled past an edge, so the hold above lets go only once it has settled.
    @State private var isOverscrolled = false
    /// False when the whole day fits on screen. Then the next task is never out of reach, and a pull
    /// only rubber-bands cards out of view, so the pill stays away.
    @State private var pageScrolls = false
    /// The pill's state from when the user left this tab. While the tab is hidden its cards report
    /// themselves off screen, and coming back they report in again a moment later; without this the
    /// pill popped in and out on every tab switch.
    @State private var pillWhileAway: Bool?
    @Environment(\.isSelectedTab) private var isSelectedTab
    /// How far the day has been dragged sideways; the content follows the finger.
    @State private var dayDrag: CGFloat = 0
    /// How the next date change swaps the day's content. See `DayChange`.
    /// How the next date change moves the day. Held by reference so the day's transition reads it as it runs:
    /// a leaving day keeps the transition it was given when it came in, so a value captured then went stale
    /// (the day shown at launch slid off on the first calendar pick instead of fading).
    @State private var dayMode = DayChangeMode()
    private var dayChange: DayChange {
        get { dayMode.value }
        nonmutating set { dayMode.value = newValue }
    }
    /// A date just picked in the calendar, waiting for the crossfade to be in place before it's shown.
    @State private var pickedDay: Date?
    /// The day's content width; days sit one page (this plus the page margins) apart on a single plane.
    @State private var contentWidth: CGFloat = 0
    /// The scroll view's visible height below the header, so the empty state can center itself on the page.
    @State private var viewportHeight: CGFloat = 0
    /// The day a released swipe is gliding onto; it becomes the selected date when the glide lands.
    @State private var swipeLanding: Date?
    /// True once a drag passes the point where letting go changes the date.
    @State private var swipeArmed = false
    /// True while a day swipe is under the finger, so the card it started on doesn't also take a tap.
    @State private var swiping = false
    @State private var todayTaps = 0
    /// True while the new header's date pill is open as a month calendar.
    /// Kept in the store so the tab bar can dim too.
    private var calendarOpen: Bool { store.activityCalendarOpen }
    /// Where the open calendar sits on screen, so the tap-to-close catcher can leave it out.
    @State private var calendarFrame: CGRect = .zero
    @Namespace private var headerGlass

    var body: some View {
        let pet = store.pet

        NavigationStack {
          ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    // Days sit side by side on one plane, a page apart. A swipe drags the plane, with the
                    // neighboring day coming in beside this one; other date changes slide it the same way.
                    ZStack(alignment: .top) {
                        dayContent(pet, on: store.selectedDate, live: true)
                            .id(store.selectedDate)
                            .transition(dayTransition)
                        if let peek = peekDay {
                            dayContent(pet, on: peek, live: false)
                                .offset(x: peek > store.selectedDate ? pageStride : -pageStride)
                                .allowsHitTesting(false)
                                .accessibilityHidden(true)
                        }
                    }
                    .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { contentWidth = $0 }
                    .offset(x: dayDrag)
                    .animation(dayAnimation, value: store.selectedDate)
                    .onChange(of: pickedDay) { _, day in landPick(day) }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 40)
            }
            // The header stays put while the day scrolls under it. As a safe-area bar, the page gets the
            // system's soft blur behind it once cards scroll beneath, and none at the top.
            .safeAreaBar(edge: .top, spacing: 0) {
                Group {
                    if store.useNewActivityHeader {
                        // Only holds the header's place: the header itself is drawn over the page (below), since
                        // the calendar opening out of it reaches far past the bar, and a bar only takes taps
                        // inside its own frame. Inside, the days below the first row went to the cards behind.
                        Color.clear.frame(height: Self.headerHeight + Self.headerTopPadding)
                    } else {
                        VStack(alignment: .leading, spacing: 16) {
                            header
                            WeekStrip()
                                .padding(.horizontal, -16)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 16)
            }
            .scrollEdgeEffectStyle(.soft, for: .top)
            .scrollIndicators(.hidden)
            .scrollsToTopOnTabReselect(0)
            .scrollDisabled(calendarOpen)
            .onScrollGeometryChange(for: CGFloat.self) { geo in
                geo.containerSize.height - geo.contentInsets.top - geo.contentInsets.bottom
            } action: { _, height in viewportHeight = height }
            // While the calendar is open, a tap anywhere else on the page closes it. Out here rather than in
            // the scroll content: taps past the content's own bounds (blank space, above the header) never
            // reached a catcher in there. The calendar itself is cut out so its days still take taps.
            .overlay {
                if calendarOpen {
                    GeometryReader { geo in
                        let origin = geo.frame(in: .global).origin
                        Color.clear
                            .contentShape(CutoutShape(cutout: calendarFrame.offsetBy(dx: -origin.x, dy: -origin.y)),
                                          eoFill: true)
                            .onTapGesture { setCalendar(open: false) }
                            .accessibilityLabel("Close calendar")
                            .accessibilityAddTraits(.isButton)
                    }
                    .ignoresSafeArea()
                }
            }
            // The header, in the place the bar above keeps for it. Over the tap catcher, so the calendar takes its own taps.
            .overlay(alignment: .top) {
                if store.useNewActivityHeader {
                    glassHeader
                        .padding(.horizontal, 16)
                }
            }
            .onScrollGeometryChange(for: Bool.self) { geo in
                let y = geo.contentOffset.y + geo.contentInsets.top
                let maxY = geo.contentSize.height + geo.contentInsets.top + geo.contentInsets.bottom - geo.containerSize.height
                return y < -1 || y > max(maxY, 0) + 1
            } action: { _, overscrolled in
                isOverscrolled = overscrolled
                if overscrolled {
                    pillWhileOverscrolled = pillWhileOverscrolled ?? liveNextTaskPill
                } else {
                    // The cards report back on screen a beat after the page settles; letting go of the
                    // hold right away flashed the pill on the way back.
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        if !isOverscrolled { pillWhileOverscrolled = nil }
                    }
                }
            }
            .onScrollGeometryChange(for: Bool.self) { geo in
                geo.contentSize.height + geo.contentInsets.top + geo.contentInsets.bottom > geo.containerSize.height + 1
            } action: { _, scrolls in pageScrolls = scrolls }
            .environment(\.isSwipingDays, swiping)
            .onChange(of: isSelectedTab) { _, selected in
                if !selected {
                    pillWhileAway = showsNextTaskPill
                } else {
                    // Back on the tab: let the cards report in before the pill follows them again.
                    // Not a `.task`: TabView cancels those as it hides and shows the tab, which left the
                    // pill frozen on screen.
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                        if store.selectedTab == 0 { pillWhileAway = nil }
                    }
                }
            }
            // Swipe left or right anywhere on the page, cards and blank space alike, to move to the next or previous date.
            // The day follows the finger; past the threshold it ticks once, and letting go
            // there (or flicking) changes the date, otherwise it springs back.
            // A UIKit pan that only starts on a horizontal swipe, so vertical swipes still
            // scroll the page (a SwiftUI DragGesture here swallowed them).
            // Off while the pets drawer is out, so it can't win a swipe meant to close the drawer.
            .gesture(HorizontalSwipe(
                isEnabled: !store.showingPetDrawer,
                onChanged: { dx in
                    // With the pets drawer out, a sideways swipe belongs to the drawer.
                    guard !calendarOpen, !store.showingPetDrawer else { return }
                    if !swiping {
                        swiping = true
                        // A swipe that starts while the last one is still gliding lands that one first.
                        landSwipe()
                        // The plane itself carries the day across, so the swap underneath is instant.
                        dayChange = .instant
                    }
                    if neighborDay(for: dx) == nil {
                        // No day that way: resist, and never arm.
                        dayDrag = dx * 0.25
                        swipeArmed = false
                    } else {
                        dayDrag = dx
                        swipeArmed = abs(dx) > Self.swipeThreshold
                    }
                },
                onEnded: { dx, speed in
                    // Only a swipe this page took up; the drawer's close swipe can end after the
                    // drawer has already shut.
                    guard !calendarOpen, swiping else { return }
                    let flick = abs(dx) > 20 && abs(speed) > 600 && (dx < 0) == (speed < 0)
                    let next = neighborDay(for: dx).flatMap { abs(dx) > Self.swipeThreshold || flick ? $0 : nil }
                    if next == nil, abs(dayDrag) >= 1 {
                        // Springing back: keep the finger's speed so the return feels attached to it.
                        // Velocity is a fraction of the remaining distance per second; positive heads toward 0.
                        let onScreenSpeed = neighborDay(for: dx) == nil ? speed * 0.25 : speed
                        let v = min(8, max(-8, Double(-onScreenSpeed / dayDrag)))
                        withAnimation(.interpolatingSpring(duration: 0.25, bounce: 0, initialVelocity: v)) { dayDrag = 0 }
                    } else if let next {
                        // Committing: glide the plane on until the next day sits where this one was,
                        // carrying on at the finger's speed, then make it the selected date.
                        let target = next > store.selectedDate ? -pageStride : pageStride
                        let remaining = target - dayDrag
                        let v = remaining == 0 ? 0 : min(8, max(0, Double(speed / remaining)))
                        swipeLanding = next
                        withAnimation(.interpolatingSpring(duration: 0.32, bounce: 0, initialVelocity: v)) {
                            dayDrag = target
                        } completion: {
                            if swipeLanding == next { landSwipe() }
                        }
                    }
                    swipeArmed = false
                    // Taps that land as the finger lifts still see `swiping` and are ignored.
                    DispatchQueue.main.async {
                        swiping = false
                        if swipeLanding == nil { dayChange = .slide }
                    }
                }))
            .marlowFeedback(trigger: swipeArmed) { _, armed in armed ? .marlowSelect : nil }
            .background(Color.pageBackground)
            .toolbar(.hidden, for: .navigationBar)
            .overlay(alignment: .bottom) {
                VStack(spacing: 10) {
                    dayPill(proxy: proxy)
                    toastOverlay
                    welcomeToast
                    // After onboarding has slid away, like the welcome toast.
                    SignedInToast(delay: .seconds(0.6))
                        // Empty, it still drew the stack's spacing and lifted Back to today 10pt.
                        .padding(.top, store.accountToast > 0 ? 0 : -10)
                }
                .padding(.bottom, 10)
                // Out of the way under the calendar's dim.
                .opacity(calendarOpen ? 0 : 1)
                .allowsHitTesting(!calendarOpen)
                // Back to today pops in and out with the day. Set on the transaction itself, like the date
                // pill: a landing swipe changes the date with animations disabled, which snapped it in.
                .transaction(value: Calendar.current.isDateInToday(store.selectedDate)) { t in
                    t.disablesAnimations = false
                    t.animation = reduceMotion ? .marlowFade : .marlowMove
                }
                .animation(reduceMotion ? .marlowFade : .marlowMove,
                           value: showsNextTaskPill)
                .animation(reduceMotion ? .marlowFade : (welcomePet == nil ? .marlowToastExit : .marlowToast),
                           value: welcomePet?.id)
            }
          }
            // Gone after 5 seconds: its action is also on the task itself. Held while dragged
            // (the timer starts over on release) and for VoiceOver, which needs time to reach the button.
            .task(id: ToastTimer(toast: toast, isDragging: toastDrag != 0)) {
                guard toast != nil, toastDrag == 0, !voiceOverOn else { return }
                try? await Task.sleep(for: .seconds(5))
                guard !Task.isCancelled else { return }
                withAnimation(toastExit) { toast = nil }
            }
            // Also leaves when the day changes.
            // Animated so it leaves by the bottom edge, like the dismiss button, instead of vanishing.
            .onChange(of: store.selectedDate) { withAnimation(toastExit) { toast = nil } }
            .onChange(of: store.useNewActivityHeader) { store.activityCalendarOpen = false }
            // Completing a task is the app's main action. Only on completion, not when the toast goes away.
            .marlowFeedback(trigger: toast) { _, new in new == nil ? nil : .marlowPrimary }
            // A new pet is a big moment: celebrate it once, then let it go on its own.
            .marlowFeedback(trigger: welcomePet?.id) { _, new in new == nil ? nil : .marlowPrimary }
            // The store holds the new pet until the toast has had its moment, so a remount
            // during the onboarding transition just restarts the timer instead of losing it.
            // The timer stops while the app is in the background and starts over on return,
            // so leaving right after adding a pet doesn't miss the celebration.
            .task(id: WelcomeTimer(petID: store.newlyAddedPetID, isActive: scenePhase == .active)) {
                guard store.newlyAddedPetID != nil else { showWelcome = false; return }
                guard scenePhase == .active else { return }
                if !showWelcome {
                    // Let the sheet or the onboarding modal finish sliding away first.
                    try? await Task.sleep(for: .seconds(0.6))
                    guard !Task.isCancelled else { return }
                    showWelcome = true
                }
                try? await Task.sleep(for: .seconds(4))
                guard !Task.isCancelled else { return }
                store.newlyAddedPetID = nil
            }
            .sheet(isPresented: $showNotifications) { NotificationsSheet().solidSheet() }
            .taskDetailSheet($detailTask, day: store.day)
            .sheet(isPresented: $showNewTask) { TaskEditorSheet(task: nil, petID: store.pet.id).solidSheet() }
            .sheet(item: $taskToEdit) { task in
                TaskEditorSheet(task: task, petID: task.petID).solidSheet()
            }
            .sheet(item: $noteFor) { info in
                CompletionNoteSheet(taskID: info.taskID, day: info.day)
                .solidSheet()
            }
            // Another pet's toast or task sheet would be about the wrong pet.
            .onChange(of: store.pet.id) {
                toast = nil
                detailTask = nil
                taskToEdit = nil
            }
            // Outside the bottom overlay, so its pills and toasts sit above the custom tab bar.
            .tabBarInset()
        }
    }

    // MARK: Header

    private var header: some View {
        HStack(spacing: 12) {
            Button(action: openDrawer) {
                HStack(spacing: 12) {
                    // The photo sits in a 46pt glass circle, like the glass header's and the buttons on the right.
                    PetAvatar(pet: store.pet, size: Self.headerHeight - 8)
                        .frame(width: Self.headerHeight, height: Self.headerHeight)
                        .glassEffect(.regular.interactive(), in: .circle)
                    Text(store.pet.name)
                        .marlowFont(.title)
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }
            .buttonStyle(CardPressStyle())
            .accessibilityHint("Shows your pets")

            Spacer(minLength: 8)

            // Each button is its own 46pt glass circle, matching the pet photo on the left.
            GlassEffectContainer(spacing: 8) {
                HStack(spacing: 8) {
                    trailingHeaderButton
                        .glassEffect(.regular.interactive(), in: .circle)
                }
            }
        }
        .padding(.top, 8)
    }

    /// The bell. Emergency info is in the pet drawer.
    private var trailingHeaderButton: some View {
        headerButton("bell", label: "Updates", badge: store.hasUnreadNotifications) { showNotifications = true }
    }

    // MARK: Glass header

    /// Pet photo (switch pet) on the left, the date in the middle, notifications on the right.
    /// All three are 46pt glass. The date pill opens into a month calendar over the top of the page.
    private var glassHeader: some View {
        GlassEffectContainer(spacing: 12) {
            // While the calendar is open all three give way to it; their glass melts into the card.
            HStack(spacing: 0) {
                if calendarOpen {
                    Color.clear.frame(width: Self.headerHeight)
                } else {
                    petMenu
                        .glassEffectID("pet", in: headerGlass)
                }
                Spacer(minLength: 8)
                if !calendarOpen {
                    datePill
                }
                Spacer(minLength: 8)
                if calendarOpen {
                    Color.clear.frame(width: Self.headerHeight)
                } else {
                    trailingHeaderButton
                        .glassEffect(.regular.interactive(), in: .circle)
                        .glassEffectID("notifications", in: headerGlass)
                }
            }
            .frame(height: Self.headerHeight)
            // A light dim over the whole page behind the open calendar. It reaches far past the header in
            // every direction so it covers the page wherever it's scrolled. Taps go to the catcher below.
            .overlay {
                if calendarOpen {
                    Color.black.opacity(0.12)
                        .padding(.horizontal, -400)
                        .padding(.vertical, -3000)
                        .allowsHitTesting(false)
                        .transition(.opacity) // design-check: allow (dim scrim)
                        .accessibilityHidden(true)
                }
            }
            .overlay(alignment: .top) {
                if calendarOpen {
                    HeaderCalendar(onPick: pickFromCalendar, onClose: { setCalendar(open: false) })
                    .fixedSize(horizontal: false, vertical: true)
                    // Tinted toward the page so the task cards underneath don't show through as color.
                    .glassEffect(.regular.tint(Color.surface.opacity(0.7)),
                                 in: RoundedRectangle(cornerRadius: 30, style: .continuous))
                    .glassEffectID("date", in: headerGlass)
                    .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { calendarFrame = $0 }
                }
            }
        }
        .padding(.top, Self.headerTopPadding)
    }

    static let headerHeight: CGFloat = 46
    private static let headerTopPadding: CGFloat = 8

    private func setCalendar(open: Bool) {
        // Closing is quicker and doesn't bounce, so it settles out of the way fast.
        let spring: Animation = open ? .spring(duration: 0.4, bounce: 0.12) : .spring(duration: 0.28, bounce: 0)
        withAnimation(reduceMotion ? .marlowFade : spring) { store.activityCalendarOpen = open }
    }

    private func pickFromCalendar(_ day: Date) {
        // The leaving day picks up its transition from the update before the date changes, so switch
        // to the crossfade first; the date follows in `onChange(of: pickedDay)`, once that update has rendered.
        // A Task here sometimes ran before it (always on the first pick), and the old cards slid off instead.
        dayChange = .fade
        pickedDay = day
    }

    private func landPick(_ day: Date?) {
        guard let day else { return }
        pickedDay = nil
        store.selectDate(day)
        setCalendar(open: false)
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(0.35))
            if dayChange == .fade { dayChange = .slide }
        }
    }

    private var datePill: some View {
        Button { setCalendar(open: true) } label: {
            HStack(spacing: 8) {
                Image("calendar-line")
                    .font(.system(size: 16, weight: .medium))
                Text(Self.pillDate(store.selectedDate))
                    .font(.marlow(.callout, .semibold))
                    .lineLimit(1)
                    .contentTransition(.identity)
            }
            .foregroundStyle(.primary)
            .padding(.horizontal, 18)
            .frame(height: Self.headerHeight)
            .contentShape(Capsule())
        }
        .buttonStyle(.glassLabel)
        // A capsule-shaped rounded rectangle rather than `.capsule`: it morphs into the calendar's rounded
        // rectangle, and glass can only animate between shapes of the same type. With `.capsule` the
        // in-between frames lose their rounding and the pill's ends look cut off.
        .glassEffect(.regular.interactive(),
                     in: RoundedRectangle(cornerRadius: Self.headerHeight / 2, style: .continuous))
        .glassEffectID("date", in: headerGlass)
        // The pill eases to the new date's width rather than snapping. Set on the transaction itself:
        // a landing swipe changes the date with animations disabled, which `.animation(_:value:)` obeys.
        .transaction(value: store.selectedDate) { t in
            t.disablesAnimations = false
            t.animation = reduceMotion ? .marlowFade : .marlowMove
        }
        .accessibilityLabel(store.selectedDate.formatted(date: .complete, time: .omitted))
        .accessibilityHint("Opens a calendar")
    }

    /// "Tue Dec 1".
    static func pillDate(_ day: Date) -> String {
        [day.formatted(.dateTime.weekday(.abbreviated)),
         day.formatted(.dateTime.month(.abbreviated)),
         day.formatted(.dateTime.day())].joined(separator: " ")
    }

    /// The pet's photo in glass. Opens the pets drawer.
    private var petMenu: some View {
        Button(action: openDrawer) {
            PetAvatar(pet: store.pet, size: Self.headerHeight - 8)
                .frame(width: Self.headerHeight, height: Self.headerHeight)
                .contentShape(Circle())
        }
        .buttonStyle(.glassLabel)
        .glassEffect(.regular.interactive(), in: .circle)
        .accessibilityLabel(store.pet.name)
        .accessibilityHint("Shows your pets")
    }

    private func openDrawer() {
        withAnimation(reduceMotion ? .marlowFade : .marlowMove) { store.showingPetDrawer = true }
    }

    private func headerButton(_ symbol: String, label: String, badge: Bool = false, color: Color = .primary,
                              action: @escaping () -> Void) -> some View {
        Button(action: action) {
            // The outline twin: every header button sits on glass.
            Image(symbol + "-line")
                .font(.system(size: 19, weight: .medium))
                .foregroundStyle(color)
                .frame(width: 46, height: 46)
                // The unread dot sits in a gap cut out of the icon, so whatever is behind it
                // (the glass) shows through, instead of a painted ring that never quite matches.
                .mask {
                    Rectangle()
                        .overlay(alignment: .topTrailing) {
                            if badge {
                                Circle()
                                    .frame(width: 13, height: 13)
                                    .offset(x: -10, y: 10)
                                    .blendMode(.destinationOut)
                            }
                        }
                        .compositingGroup()
                }
                .overlay(alignment: .topTrailing) {
                    if badge {
                        Circle()
                            .fill(Color.marlowOrange)
                            .frame(width: 9, height: 9)
                            .offset(x: -12, y: 12)
                    }
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(PressableStyle())
        .accessibilityLabel(label)
    }

    // MARK: Tasks

    /// Tasks two to a row, in the owner's order.
    private func taskGrid(_ tasks: [CareTask], on date: Date, live: Bool) -> some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
            ForEach(tasks) { task in
                Group {
                    if live { trackedCard(task) } else { taskCard(task, on: date) }
                }
                .transition(.scale(scale: 0.82, anchor: .top))
            }
        }
    }

    /// The list layout: every task as a row in one long card, split by hairlines, in the owner's order.
    private func taskList(_ tasks: [CareTask], on date: Date, live: Bool) -> some View {
        let shape = RoundedRectangle(cornerRadius: 24, style: .continuous)
        return VStack(spacing: 0) {
            ForEach(Array(tasks.enumerated()), id: \.element.id) { index, task in
                if index > 0 { Hairline() }
                Group {
                    if live { tracked(taskRow(task, on: date), id: task.id) } else { taskRow(task, on: date) }
                }
                    .transition(.scale(scale: 0.82, anchor: .top))
            }
        }
        .background(Color.cardFill, in: shape)
        .clipShape(shape)
        .layeredShadow(shape)
    }

    private func taskRow(_ task: CareTask, on date: Date) -> some View {
        let day = Pet.day(for: date)
        return TaskRow(
            task: task,
            pet: store.pet,
            day: day,
            onComplete: { complete(task, on: day) },
            onUndo: { undo(task, on: day) },
            onAddDetails: { noteFor = CompletionToast(taskID: task.id, day: day) },
            onEdit: { taskToEdit = task },
            onOpen: { detailTask = task }
        )
    }

    /// Tracks which cards are on screen for the Next task pill.
    private func trackedCard(_ task: CareTask) -> some View {
        tracked(taskCard(task, on: store.selectedDate), id: task.id)
    }

    private func tracked(_ view: some View, id: TaskID) -> some View {
        view
            .id(id)
            .onScrollVisibilityChange(threshold: 0.5) { visible in
                if visible { visibleTasks.insert(id) } else { visibleTasks.remove(id) }
            }
    }

    private func taskCard(_ task: CareTask, on date: Date) -> some View {
        let day = Pet.day(for: date)
        return TaskCard(
            task: task,
            pet: store.pet,
            day: day,
            onComplete: { complete(task, on: day) },
            onUndo: { undo(task, on: day) },
            onAddDetails: { noteFor = CompletionToast(taskID: task.id, day: day) },
            onEdit: { taskToEdit = task },
            onOpen: { detailTask = task }
        )
    }

    private func undo(_ task: CareTask, on day: LocalDate) {
        withAnimation(toastExit) {
            if toast?.taskID == task.id { toast = nil }
        }
        Task { await store.undoCompletion(task.id, on: day) }
    }

    private func complete(_ task: CareTask, on day: LocalDate) {
        // A toast dragged partway and then replaced starts fresh, not from where the last one was left.
        var reset = Transaction()
        reset.disablesAnimations = true
        withTransaction(reset) { toastDrag = 0 }
        withAnimation(reduceMotion ? .marlowFade : .marlowToast) {
            toast = CompletionToast(taskID: task.id, day: day)
        }
        Task {
            await store.complete(task.id, on: day)
            // Refused (the reason is shown): the toast would offer a note on nothing.
            if store.occurrence(task.id, on: day)?.completedBy != store.me?.id, toast?.taskID == task.id {
                withAnimation(toastExit) { toast = nil }
            }
        }
    }

    /// Toasts leave faster than they arrive.
    private var toastExit: Animation { reduceMotion ? .marlowFade : .marlowToastExit }

    /// Everything below the pinned header down to the tab bar, so the empty state sits in the middle of
    /// what's visible. It reaches into the page's 40pt bottom padding (taken back below) rather
    /// than stopping above it, which left the block sitting 20pt high.
    private var emptyStateHeight: CGFloat {
        max(0, viewportHeight)
    }

    /// A past day can't take new tasks, so it only says nothing happened.
    private func emptyState(isPast: Bool) -> some View {
        VStack(spacing: 0) {
            TaskPile()
                .padding(.bottom, 24)
                .accessibilityHidden(true)
            Text(isPast ? "No tasks" : "No tasks yet")
                .marlowFont(.title2)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)
            Text(isPast
                 ? "There weren\u{2019}t any tasks recorded or added on this day."
                 : store.canEditTasks(of: store.pet.id)
                 ? "Add feeding, walks, meds and anything else \(store.pet.name) needs."
                 : "\(store.pet.name)'s owners haven't added any tasks for this day.")
                .font(.marlowSecondary(.body))
                .foregroundStyle(Color.textSecondary)
                .multilineTextAlignment(.center)
                // Its line wrapping is laid out once, not animated in when a swipe lands on this day.
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
                .padding(.horizontal, 24)
            if store.canEditTasks(of: store.pet.id) && !isPast {
                PrimaryButton(title: "Add task", size: .regular, icon: "plus") { showNewTask = true }
                    .fixedSize()
                    .padding(.top, 24)
            }
        }
        // Sits a little below the middle of the page, which reads as centered under the header.
        .offset(y: 24)
        // Nothing inside animates on its own: the text shouldn't animate in once a swipe lands.
        .transaction { $0.animation = nil }
        // But the block as a whole still moves with the day. Without the group, the transaction
        // above also stripped the animation from the position the swipe's glide and the date
        // slide hand down, so an empty day jumped into place instead of gliding.
        .geometryGroup()
        .frame(maxWidth: .infinity, minHeight: emptyStateHeight)
        // Takes back the page's bottom padding so the page doesn't scroll for an empty day.
        .padding(.bottom, emptyStateHeight > 0 ? -40 : 0)
    }

    // MARK: Next task

    /// Today's earliest task that isn't done yet.
    private var nextTask: CareTask? {
        guard Calendar.current.isDateInToday(store.selectedDate) else { return nil }
        return store.routine(of: store.pet, on: store.day)
            .first { store.occurrence($0.id, on: store.day)?.completedBy == nil }
    }

    private var showsNextTaskPill: Bool {
        pillWhileAway ?? pillWhileOverscrolled ?? liveNextTaskPill
    }

    /// Only when the next task is further down the page than anything on screen. Once it has been
    /// scrolled past, the pill stays away: every upward drag would otherwise bring it up.
    private var liveNextTaskPill: Bool {
        guard pageScrolls, let next = nextTask, !visibleTasks.contains(next.id) else { return false }
        let tasks = store.routine(of: store.pet, on: store.day)
        guard let index = tasks.firstIndex(where: { $0.id == next.id }),
              let lastVisible = tasks.indices.filter({ visibleTasks.contains(tasks[$0].id) }).max()
        else { return false }
        return index > lastVisible
    }

    static let swipeThreshold: CGFloat = 80

    /// One day's tasks. `live` is the selected day; the neighbor shown beside it mid-swipe is a
    /// look-only copy that doesn't track visibility for the Next task pill.
    @ViewBuilder
    private func dayContent(_ pet: Pet, on date: Date, live: Bool) -> some View {
        let tasks = store.routine(of: pet, on: Pet.day(for: date))
        VStack(alignment: .leading, spacing: 16) {
            if tasks.isEmpty {
                emptyState(isPast: Pet.day(for: date) < pet.today)
            } else if store.activityLayout == .list {
                taskList(tasks, on: date, live: live)
            } else {
                taskGrid(tasks, on: date, live: live)
            }
        }
    }

    /// Distance between neighboring days on the plane: the content plus the page's side margins,
    /// so the next day comes in from just off screen.
    private var pageStride: CGFloat { contentWidth + 32 }

    /// The neighboring day shown beside the selected one while a swipe drags or glides the plane.
    private var peekDay: Date? {
        if let swipeLanding { return swipeLanding }
        guard abs(dayDrag) >= 1, !calendarOpen else { return nil }
        return neighborDay(for: dayDrag)
    }

    /// Makes the day a swipe glided onto the selected date, with no animation: it's already in place.
    private func landSwipe() {
        guard let day = swipeLanding else { return }
        var t = Transaction()
        t.disablesAnimations = true
        withTransaction(t) {
            store.selectedDate = day
            dayDrag = 0
            swipeLanding = nil
        }
        // Back to sliding for other date changes, once this swap has gone through untransitioned.
        DispatchQueue.main.async { if !swiping, swipeLanding == nil { dayChange = .slide } }
    }

    enum DayChange {
        /// Back to today and other jumps: the plane slides a page, no fade.
        case slide
        /// A date picked in the calendar: a quick crossfade, so it doesn't move while the calendar folds away.
        case fade
        /// A swipe: the plane already carried the day into place, so the swap is invisible.
        case instant
    }

    private var dayTransition: AnyTransition {
        if reduceMotion { return .opacity }
        func page(removal: Bool, shown: Bool) -> DayPageTransition {
            DayPageTransition(mode: dayMode, store: store, stride: pageStride, removal: removal, shown: shown)
        }
        return .asymmetric(insertion: .modifier(active: page(removal: false, shown: false),
                                                identity: page(removal: false, shown: true)),
                           removal: .modifier(active: page(removal: true, shown: false),
                                              identity: page(removal: true, shown: true)))
    }

    private var dayAnimation: Animation? {
        switch dayChange {
        case .fade: .easeOut(duration: 0.2)
        case .instant: nil
        case .slide: .marlowMove
        }
    }

    /// The day a horizontal drag of `dx` leads to, or nil past the ends of the week strip.
    private func neighborDay(for dx: CGFloat) -> Date? {
        guard dx != 0 else { return nil }
        let next = store.selectedDate.startOfDay.adding(days: dx < 0 ? 1 : -1)
        // The calendar reaches any date; only the week strip has ends.
        if store.useNewActivityHeader { return next }
        guard let first = WeekStrip.days.first, let last = WeekStrip.days.last,
              next >= first, next <= last else { return nil }
        return next
    }

    // MARK: Back to today / Next task

    /// One glass pill at the bottom. Away from today it reads "Back to today" and goes there; on today,
    /// with the next task off screen, it reads "Next task" and scrolls to it. The two never show at once,
    /// so it's one view whose label and width morph between them instead of one popping out as the
    /// other pops in.
    @ViewBuilder private func dayPill(proxy: ScrollViewProxy) -> some View {
        let isToday = Calendar.current.isDateInToday(store.selectedDate)
        let next = isToday && showsNextTaskPill ? nextTask : nil
        if !isToday || next != nil {
            // The next task is only ever below the screen when the pill shows it (see liveNextTaskPill).
            let icon = next == nil ? "arrow-return" : "arrow-down"
            Button {
                if let next {
                    withAnimation(reduceMotion ? nil : .smooth(duration: 0.45)) {
                        proxy.scrollTo(next.id, anchor: .center)
                    }
                } else {
                    todayTaps += 1
                    store.selectDate(Date().startOfDay)
                }
            } label: {
                Label {
                    Text(next == nil ? "Back to today" : "Next task")
                } icon: {
                    Image(icon).contentTransition(.symbolEffect(.replace))
                }
                .font(.marlow(.subhead, .semibold))
                .foregroundStyle(.primary)
                .padding(.horizontal, 16)
                .frame(minHeight: 44)
                .contentShape(Capsule())
            }
            .buttonStyle(.glassLabel)
            .glassEffect(.regular.interactive(), in: .capsule)
            .accessibilityLabel(next.map { "Next task: \($0.title)" } ?? "Back to today")
            .marlowFeedback(.marlowSelect, trigger: todayTaps)
            // Pops up from the bottom rather than only fading in.
            .transition(reduceMotion ? .opacity : .scale(scale: 0.8, anchor: .bottom).combined(with: .opacity))
        }
    }

    // MARK: Toast

    @ViewBuilder private var toastOverlay: some View {
        if let toast {
            HStack(spacing: 10) {
                Image("check-circle-line")
                    .font(.system(size: 22))
                    .foregroundStyle(Color.marlowGreen)
                Text("Done!")
                    .font(.marlow(.callout, .semibold))
                    .lineLimit(1)
                Spacer(minLength: 4)
                Button {
                    noteFor = toast
                    withAnimation(toastExit) { self.toast = nil }
                } label: {
                    Label("Add photo or note",
                          image: "camera-line")
                        .font(.marlow(.footnote, .semibold))
                        // The inherited tint is Color.primary, which is white in dark mode,
                        // so pair the fill and label explicitly like PrimaryButton does.
                        .foregroundStyle(Color.onInk)
                }
                .buttonStyle(.glassProminent)
                .tint(Color.ink)
                Button {
                    withAnimation(toastExit) { self.toast = nil }
                } label: {
                    Image("cross")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Color.textSecondary)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel("Dismiss")
            }
            // The check sits centered in the capsule's round end: the toast is 60pt tall (the 44pt close
            // button plus 8pt above and below), so the 22pt check is 19pt from the left, as from the top.
            .padding(.leading, 19)
            .padding(.trailing, 2)
            .padding(.vertical, 8)
            .glassEffect(.regular, in: .capsule)
            .offset(y: toastDrag)
            .gesture(toastDismissDrag)
            .padding(.horizontal, 16)
            .transition(reduceMotion ? .opacity : .move(edge: .bottom).combined(with: .opacity))
        }
    }
}

extension ActivityView {
    /// Swipe the completion toast down to dismiss it. It follows the finger, and a quick flick is
    /// enough: it goes on distance or speed. Dragging up meets growing resistance instead of a wall.
    private var toastDismissDrag: some Gesture {
        DragGesture(minimumDistance: 6)
            .onChanged { value in
                let dy = value.translation.height
                toastDrag = dy >= 0 ? dy : -pow(-dy, 0.6)
            }
            .onEnded { value in
                let dy = value.translation.height
                let speed = value.velocity.height // points per second, down is positive
                if dy > 44 || (dy > 8 && speed > 300) {
                    withAnimation(toastExit) { toast = nil }
                } else {
                    withAnimation(.interpolatingSpring(duration: 0.3, bounce: 0, initialVelocity: 0)) { toastDrag = 0 }
                }
            }
    }

    // MARK: Welcome toast

    /// The pet just created, once its toast is due.
    private var welcomePet: Pet? {
        guard showWelcome, let id = store.newlyAddedPetID else { return nil }
        return store.pets.first { $0.id == id }
    }

    @ViewBuilder var welcomeToast: some View {
        if let pet = welcomePet {
            HStack(spacing: 12) {
                PetAvatar(pet: pet, size: 44)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Welcome, \(pet.name)!")
                        .font(.marlow(.callout, .semibold))
                        .lineLimit(1)
                    Text(welcomeDetail(for: pet))
                        .font(.marlowSecondary(.footnote))
                        .foregroundStyle(Color.textSecondary)
                        .lineLimit(1)
                }
                Spacer(minLength: 4)
                Button {
                    store.newlyAddedPetID = nil
                } label: {
                    Image("cross")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Color.textSecondary)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel("Dismiss")
            }
            .padding(.leading, 8)
            .padding(.trailing, 2)
            .padding(.vertical, 8)
            .glassEffect(.regular, in: .capsule)
            .background { if !reduceMotion { ConfettiBurst() } }
            .padding(.horizontal, 16)
            .accessibilityElement(children: .combine)
            .transition(reduceMotion ? .opacity : .scale(scale: 0.6, anchor: .bottom).combined(with: .opacity))
        }
    }

    private func welcomeDetail(for pet: Pet) -> String {
        let count = store.routine(of: pet, on: pet.today).count
        switch count {
        case 0: return "Add a task to start the routine"
        case 1: return "1 task is ready for today"
        default: return "\(count) tasks are ready for today"
        }
    }
}

/// A one-shot burst of confetti from behind the welcome toast.
private struct ConfettiBurst: View {
    private struct Piece {
        let angle: Double, distance: CGFloat, size: CGFloat, spin: Double, color: Color, isCircle: Bool
    }

    private static let colors: [Color] = [.marlowOrange, .marlowGreen, .yellow, .pink, .blue, .purple]
    private let pieces: [Piece] = (0..<28).map { i in
        Piece(angle: Double.random(in: -170 ... -10),
              distance: .random(in: 70...170),
              size: .random(in: 5...9),
              spin: .random(in: -360...360),
              color: colors[i % colors.count],
              isCircle: i.isMultiple(of: 3))
    }
    @State private var burst = false

    var body: some View {
        ZStack {
            ForEach(pieces.indices, id: \.self) { i in
                let p = pieces[i]
                let r = p.angle * .pi / 180
                Group {
                    if p.isCircle { Circle().fill(p.color) }
                    else { RoundedRectangle(cornerRadius: 1.5).fill(p.color).frame(width: p.size * 0.6) }
                }
                .frame(width: p.size, height: p.size)
                .rotationEffect(.degrees(burst ? p.spin : 0))
                .offset(x: burst ? cos(r) * p.distance * 1.4 : 0,
                        y: burst ? sin(r) * p.distance + 40 : 0)
                .opacity(burst ? 0 : 1)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .onAppear {
            withAnimation(.easeOut(duration: 1.4)) { burst = true }
        }
    }
}

// MARK: - Task card

/// One task: icon, title, a single status line, and a full-width action.
struct TaskCard: View {
    let task: CareTask
    let pet: Pet
    let day: LocalDate
    var onComplete: () -> Void
    var onUndo: () -> Void
    var onAddDetails: () -> Void
    var onEdit: () -> Void
    var onOpen: () -> Void

    @Environment(AppStore.self) private var store
    @Environment(\.isSwipingDays) private var isSwiping
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Held down on the Complete button, which lies over the card (see `body`) while its drawing sits inside.
    @State private var completePressed = false
    /// Held down on Hold to undo, which lies over the card the same way.
    @State private var holdPressed = false
    /// Counts taps on Hold to undo: a quick tap can end before the press shows, and still has to arm it.
    @State private var holdTaps = 0

    private var occurrence: TaskOccurrence? { store.occurrence(task.id, on: day) }
    private var isDone: Bool { occurrence?.completedBy != nil }
    private var isClaimed: Bool { !isDone && occurrence?.claimedBy != nil }
    /// Whoever's on it, shown on the icon until the task is done.
    private var claimer: Person? { isClaimed ? store.person(occurrence?.claimedBy) : nil }

    /// Runs a tap unless it's the end of a day swipe that started on this card.
    private func tap(_ action: @escaping () -> Void) -> () -> Void {
        { if !isSwiping { action() } }
    }
    private var isFuture: Bool { store.isFuture(day, for: pet) }
    private var isLate: Bool { !isFuture && store.isLate(task, on: day, of: pet) }

    var body: some View {
        // The whole card opens the task; the info and action buttons inside take their own taps.
        Button(action: tap(onOpen)) { content }
            .buttonStyle(CardPressStyle())
            .taskQuickActions(task, pet: pet, day: day, onComplete: onComplete, onUndo: onUndo, onAddDetails: onAddDetails, onEdit: onEdit)
            // The Complete button that takes the tap lies over its drawing, outside the context menu. Under the menu,
            // a touch set off the menu's lift, which grew the card just as the button shrank and cancelled it out.
            .overlayPreferenceValue(CompleteButtonBounds.self) { bounds in
                GeometryReader { proxy in
                    // Not while done: the Complete drawing lingers as it fades out, and mustn't take a second tap.
                    if let bounds, !isDone {
                        let rect = proxy[bounds]
                        Button(action: tap(onComplete)) { Color.clear }
                            .buttonStyle(PressReportingStyle(isPressed: $completePressed))
                            .frame(width: rect.width, height: rect.height)
                            .offset(x: rect.minX, y: rect.minY)
                            .accessibilityLabel("Complete \(task.title)")
                    }
                }
            }
            // Hold to undo too: under the context menu, the hold would open the done card's menu instead.
            .overlayPreferenceValue(HoldButtonBounds.self) { bounds in
                GeometryReader { proxy in
                    if let bounds, let occurrence, isDone, store.canUndo(occurrence, petID: pet.id) {
                        let rect = proxy[bounds]
                        Button { holdTaps += 1 } label: { Color.clear }
                            .buttonStyle(PressReportingStyle(isPressed: $holdPressed))
                            .frame(width: rect.width, height: rect.height)
                            .offset(x: rect.minX, y: rect.minY)
                            .accessibilityLabel("Completed")
                            .accessibilityHint("Marks \(task.title) as not done")
                            .accessibilityAction { onUndo() }
                    }
                }
            }
    }

    private var content: some View {
        // Spacing 0 with a flexible spacer on each side of the title, so the gap above the
        // text always equals the gap below it, however tall the card stretches.
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top) {
                IconTile(kind: task.kind, size: 40, claimer: claimer)
                Spacer(minLength: 4)
                Button(action: tap(onOpen)) {
                    // Small and quiet: the whole card already opens the task; this is a secondary way in.
                    Image("info")
                        .font(.system(size: 14))
                        .foregroundStyle(Color(.systemGray4))
                        .frame(width: 44, height: 44, alignment: .topTrailing)
                        .contentShape(Rectangle())
                }
                .buttonStyle(PressableStyle())
                .accessibilityLabel("\(task.title) details")
            }

            Spacer(minLength: 12)

            VStack(alignment: .leading, spacing: 0) {
                Text(task.title)
                    .font(.marlow(.callout, .semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                Text(statusText)
                    .font(.marlowSecondary(.subhead))
                    .foregroundStyle(isLate && !isClaimed ? Color.dangerText : Color.textSecondary)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentTransition(.identity)

            if hasAction { Spacer(minLength: 12) }
            // Complete and Completed cross-fade in place, the labels blurring and scaling like Completed and Hold to
            // undo do. The animation is set inside the no-animation transaction, so nothing else in the card moves.
            actionButton
                .animation(reduceMotion ? .marlowFade : .marlowMove, value: isDone)
                .transaction { $0.animation = nil }
                // Still glides with the card when a swipe or the date slide moves the day.
                .geometryGroup()
                // Completing or undoing, the button gives a little shrink and pop as it changes.
                .changePop(on: isDone)
        }
        .outlinedCard(padding: 12, radius: 24)
        .contentShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var hasAction: Bool { isDone || !isFuture }

    private var statusText: String {
        if let occurrence, let at = occurrence.completedAt, let by = occurrence.completedBy {
            return by == store.me?.id ? "Done at \(at.timeString)" : "\(store.person(by)?.displayName ?? "Done") at \(at.timeString)"
        }
        if isLate { return "Late · \(task.timeString)" }
        return task.timeString
    }

    /// In a ZStack, so the outgoing button and the incoming one overlap while they cross-fade instead of stacking.
    private var actionButton: some View {
        ZStack {
            if let occurrence, isDone {
                // Only whoever did it, or an owner, can undo it.
                // Only the drawing: the button over it (see `body`) takes the hold and passes its press back.
                HoldToUndoButton(canUndo: store.canUndo(occurrence, petID: pet.id), isPressed: holdPressed, taps: holdTaps, onUndo: onUndo)
                    .anchorPreference(key: HoldButtonBounds.self, value: .bounds) { $0 }
                    .transition(labelSwap)
            } else if !isFuture {
                // Only the drawing: the button over it (see `body`) takes the tap and passes its press back.
                Button("Complete") {}
                    .buttonStyle(CardButtonStyle(isPressed: completePressed))
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
                    .anchorPreference(key: CompleteButtonBounds.self, value: .bounds) { $0 }
                    .transition(labelSwap)
            }
        }
    }

    /// Fades with a slight blur and scale, like Completed turning into Hold to undo. Reduce Motion keeps the fade.
    private var labelSwap: AnyTransition {
        reduceMotion ? .opacity : .modifier(active: LabelSwap(shown: false), identity: LabelSwap(shown: true))
    }
}

/// A label coming in or going out: faded, a little blurred and a little small while hidden.
private struct LabelSwap: ViewModifier {
    let shown: Bool
    func body(content: Content) -> some View {
        content
            .opacity(shown ? 1 : 0)
            .blur(radius: shown ? 0 : 3)
            .scaleEffect(shown ? 1 : 0.92)
    }
}

// MARK: - Hold to undo

/// The grid card's Completed button. A tap rumbles and turns it into "Hold to undo"; holding it for three
/// seconds marks the task not done, a red fill growing across a paler track while a haptic builds.
/// Let go early and the fill springs back; left alone, it turns back into Completed.
private struct HoldToUndoButton: View {
    let canUndo: Bool
    /// Pressed on the button that lies over this drawing, outside the card's context menu.
    let isPressed: Bool
    /// Taps on that button. A quick tap can lift before the press ever shows, so a tap arms it on its own.
    let taps: Int
    var onUndo: () -> Void

    static let holdTime: TimeInterval = 2
    /// Even a quick tap rumbles for at least this long, so it's felt.
    private static let minRumble: TimeInterval = 0.3
    /// How long Hold to undo waits after an unfinished hold before turning back into Completed.
    private static let disarmDelay: TimeInterval = 1.2

    @State private var armed = false
    @State private var holding = false
    /// How far the hold's fill has grown: 0 is empty, 1 is undone.
    @State private var progress: CGFloat = 0
    @State private var pressedAt: Date?
    @State private var disarm: Task<Void, Never>?
    @State private var stopRumble: Task<Void, Never>?

    @State private var hold: Task<Void, Never>?

    var body: some View {
        label
            // Scoped to the scale, so it doesn't take over the fill's own animation, which changes in the same moment.
            .animation(.marlowPress) { $0.scaleEffect(isPressed && canUndo ? 0.96 : 1) }
            .allowsHitTesting(false)
            .onChange(of: isPressed) { _, pressed in pressing(pressed) }
            .onChange(of: taps) { tapped() }
            .onDisappear(perform: reset)
            // The button over it speaks for it when it can undo.
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Completed")
            .accessibilityHidden(canUndo)
    }

    private var label: some View {
        // Both labels stay laid out and cross-fade with a slight blur and scale, so the swap doesn't jump.
        ZStack {
            HStack(spacing: 8) {
                Image("check-circle").foregroundStyle(Color.marlowGreen)
                Text("Completed").foregroundStyle(Color.onGreenTint)
            }
            .opacity(armed ? 0 : 1)
            .blur(radius: armed ? 3 : 0)
            .scaleEffect(armed ? 0.92 : 1)
            Text("Hold to undo")
                .foregroundStyle(Color.onRedTint)
                .opacity(armed ? 1 : 0)
                .blur(radius: armed ? 0 : 3)
                .scaleEffect(armed ? 1 : 0.92)
        }
        .font(.marlow(.callout, .semibold))
        .lineLimit(1)
        .minimumScaleFactor(0.8)
        .frame(maxWidth: .infinity, minHeight: 44)
        .padding(.horizontal, 8)
        .background {
            ZStack {
                // Completed: the pale green, full.
                Capsule().fill(Color.marlowGreen.opacity(0.12))
                    .opacity(armed ? 0 : 1)
                // Hold to undo: red, undoing takes the check away. The fill grows across a paler track.
                ZStack {
                    Capsule().fill(Color.red.opacity(0.05))
                    Capsule().fill(Color.red.opacity(0.12))
                        .mask(alignment: .leading) {
                            Rectangle().scaleEffect(x: progress, anchor: .leading)
                                // Set here, inside the card's no-animation transaction, so it isn't wiped: growing runs
                                // with the hold's time, letting go springs it back.
                                .animation(holding ? .linear(duration: Self.holdTime) : .marlowMove, value: progress) // design-check: allow (a progress bar tracking the hold's time)
                        }
                }
                .opacity(armed ? 1 : 0)
            }
        }
        // The labels and the tint ease between Completed and Hold to undo. Set here, inside the card's
        // no-animation transaction, for the same reason as the fill's.
        .animation(.marlowMove, value: armed)
    }

    private func pressing(_ isPressing: Bool) {
        guard canUndo else { return }
        if isPressing {
            disarm?.cancel()
            stopRumble?.cancel()
            armed = true
            holding = true
            pressedAt = .now
            Haptics.play(.marlowHold(Self.holdTime))
            progress = 1
            hold = Task {
                guard (try? await Task.sleep(for: .seconds(Self.holdTime))) != nil else { return }
                finish()
            }
        } else if holding {
            hold?.cancel()
            holding = false
            // A quick tap still gets a short rumble.
            let held = pressedAt.map { Date.now.timeIntervalSince($0) } ?? Self.minRumble
            stopRumble = Task {
                if held < Self.minRumble { try? await Task.sleep(for: .seconds(Self.minRumble - held)) }
                guard !Task.isCancelled else { return }
                Haptics.stop()
            }
            progress = 0
            disarm = Task {
                guard (try? await Task.sleep(for: .seconds(Self.disarmDelay))) != nil else { return }
                armed = false
            }
        }
    }

    /// A tap the press didn't catch: shows Hold to undo with a short rumble, then turns back into Completed.
    private func tapped() {
        guard canUndo, !armed, !holding else { return }
        armed = true
        Haptics.play(.marlowHold(Self.holdTime))
        stopRumble = Task {
            guard (try? await Task.sleep(for: .seconds(Self.minRumble))) != nil else { return }
            Haptics.stop()
        }
        disarm = Task {
            guard (try? await Task.sleep(for: .seconds(Self.disarmDelay))) != nil else { return }
            armed = false
        }
    }

    private func finish() {
        reset()
        Haptics.play(.marlowPrimary)
        onUndo()
    }

    private func reset() {
        hold?.cancel()
        disarm?.cancel()
        stopRumble?.cancel()
        if holding || armed { Haptics.stop() }
        holding = false
        armed = false
        var instant = Transaction()
        instant.disablesAnimations = true
        withTransaction(instant) { progress = 0 }
    }
}

// MARK: - Task row

/// One task in the list layout: icon, title, the time below (a check once done), and a checkbox on the right.
struct TaskRow: View {
    let task: CareTask
    let pet: Pet
    let day: LocalDate
    var onComplete: () -> Void
    var onUndo: () -> Void
    var onAddDetails: () -> Void
    var onEdit: () -> Void
    var onOpen: () -> Void

    static let iconSize: CGFloat = 44

    @Environment(AppStore.self) private var store
    @State private var confirmUndo = false
    @Environment(\.isSwipingDays) private var isSwiping

    private var occurrence: TaskOccurrence? { store.occurrence(task.id, on: day) }
    private var isDone: Bool { occurrence?.completedBy != nil }
    private var isClaimed: Bool { !isDone && occurrence?.claimedBy != nil }
    /// Whoever's on it, shown on the icon until the task is done.
    private var claimer: Person? { isClaimed ? store.person(occurrence?.claimedBy) : nil }
    private var isFuture: Bool { store.isFuture(day, for: pet) }
    private var isLate: Bool { !isFuture && store.isLate(task, on: day, of: pet) }

    /// Runs a tap unless it's the end of a day swipe that started on this row.
    private func tap(_ action: @escaping () -> Void) -> () -> Void {
        { if !isSwiping { action() } }
    }

    var body: some View {
        // The whole row opens the task; the checkbox takes its own tap.
        Button(action: tap(onOpen)) {
            HStack(spacing: 16) {
                IconTile(kind: task.kind, size: Self.iconSize, claimer: claimer)
                VStack(alignment: .leading, spacing: 0) {
                    // A step above the time line below it, so the title leads the row.
                    Text(task.title)
                        .font(.marlow(.body, .semibold))
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                        // Shrinks only for a title too long for the row, never because the card
                        // offers a row a hair less height than it asked for (which shrank every
                        // row but the last).
                        .fixedSize(horizontal: false, vertical: true)
                    HStack(spacing: 5) {
                        if isDone {
                            Image("check-circle")
                                .font(.system(size: 13))
                                .foregroundStyle(statusColor)
                        }
                        Text(statusText)
                            .font(.marlowSecondary(.subhead))
                            .foregroundStyle(showsLate ? Color.dangerText : Color.textSecondary)
                            .lineLimit(1)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentTransition(.identity)
                // Nothing outside animates it: checking runs the mark's own fill and draw (see `CheckboxMark`),
                // unchecking swaps instantly. The group keeps the swipe's glide on its position, so
                // it moves with its row instead of jumping ahead of it.
                checkbox
                    .transaction { $0.animation = nil }
                    .geometryGroup()
            }
            .padding(.leading, 16)
            .padding(.trailing, 8)
            .padding(.vertical, 16)
            // The list card's own fill, repeated so the row isn't see-through when the long-press menu lifts it out.
            .background(Color.cardFill)
            .contentShape(Rectangle())
        }
        .buttonStyle(CardPressStyle())
        .taskQuickActions(task, pet: pet, day: day, onComplete: onComplete, onUndo: onUndo, onAddDetails: onAddDetails, onEdit: onEdit)
    }

    private var showsLate: Bool { isLate && !isDone && !isClaimed }

    private var statusColor: Color {
        if isDone { return .marlowGreen }
        return showsLate ? .dangerText : .textTertiary
    }

    /// Same wording as the grid card's status line.
    private var statusText: String {
        if let occurrence, let at = occurrence.completedAt, let by = occurrence.completedBy {
            return by == store.me?.id ? "Done at \(at.timeString)" : "\(store.person(by)?.displayName ?? "Done") at \(at.timeString)"
        }
        if isLate { return "Late · \(task.timeString)" }
        return task.timeString
    }

    /// Filled ink with a check once done, an empty outline before; none on future days, like the grid.
    /// One button for both states, so completing animates the same mark: the fill, then the check drawing in.
    @ViewBuilder private var checkbox: some View {
        if isDone || !isFuture {
            // Only whoever did it, or an owner, can undo it.
            let canUndo = occurrence.map { store.canUndo($0, petID: pet.id) } ?? false
            Button(action: tap { if isDone { confirmUndo = true } else { onComplete() } }) {
                CheckboxMark(checked: isDone)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(PressableStyle())
            .disabled(isDone && !canUndo)
            .accessibilityLabel(isDone ? (canUndo ? "Completed. Tap to undo" : "Completed") : "Complete \(task.title)")
            // On the checkbox itself: hung on the row, which is a button around this one, it never showed.
            .confirmationDialog("Mark \(task.title) as not done?", isPresented: $confirmUndo, titleVisibility: .visible) {
                Button("Mark as not done", role: .destructive, action: onUndo)
            }
        }
    }
}

/// The list row's checkbox: a gray outline, or an ink fill with the check cut in `onInk`. Checking it fills the box
/// from the middle, then quickly draws the check stroke by stroke. Unchecking swaps back at once.
private struct CheckboxMark: View {
    let checked: Bool
    private static let size: CGFloat = 26
    /// The check icon's 24-unit canvas at the 14pt symbol size it replaced (about 1.3 × 14pt).
    private static let canvas: CGFloat = 18.2

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 8, style: .continuous)
        ZStack {
            shape.strokeBorder(Color(.systemGray3), lineWidth: 1.5)
            shape
                .fill(Color.ink)
                .scaleEffect(checked ? 1 : 0.5)
                .opacity(checked ? 1 : 0)
                .animation(checked ? .marlowPress : nil, value: checked)
            CheckStroke()
                .trim(from: 0, to: checked ? 1 : 0)
                // The icon's 2.25-unit stroke (ICONS.md › CHEVRON_W), round ends as in the set.
                .stroke(Color.onInk, style: StrokeStyle(lineWidth: 2.25 * Self.canvas / 24, lineCap: .round, lineJoin: .round))
                .frame(width: Self.canvas, height: Self.canvas)
                // Starts as the fill lands, and draws quickly.
                .animation(checked ? .marlowMove.delay(0.1) : nil, value: checked)
        }
        .frame(width: Self.size, height: Self.size)
        .accessibilityHidden(true)
    }
}

/// The `check` icon's centerline (icons.mjs: M5 12.5 L9.6 17 L19 7.5 on a 24-unit canvas), for drawing it in.
private struct CheckStroke: Shape {
    func path(in rect: CGRect) -> Path {
        let k = rect.width / 24
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.minX + x * k, y: rect.minY + y * k) }
        var path = Path()
        path.move(to: pt(5, 12.5))
        path.addLine(to: pt(9.6, 17))
        path.addLine(to: pt(19, 7.5))
        return path
    }
}

// MARK: - Quick actions

extension View {
    /// Long-press a task card or row for its quick actions, with a sharp haptic as the menu opens.
    func taskQuickActions(_ task: CareTask, pet: Pet, day: LocalDate, onComplete: @escaping () -> Void,
                          onUndo: @escaping () -> Void, onAddDetails: @escaping () -> Void,
                          onEdit: @escaping () -> Void) -> some View {
        modifier(TaskQuickActions(task: task, pet: pet, day: day, onComplete: onComplete, onUndo: onUndo, onAddDetails: onAddDetails, onEdit: onEdit))
    }
}

private struct TaskQuickActions: ViewModifier {
    let task: CareTask
    let pet: Pet
    let day: LocalDate
    var onComplete: () -> Void
    var onUndo: () -> Void
    var onAddDetails: () -> Void
    var onEdit: () -> Void

    @Environment(AppStore.self) private var store

    private var occurrence: TaskOccurrence? { store.occurrence(task.id, on: day) }
    private var isDone: Bool { occurrence?.completedBy != nil }
    /// Nobody's on it yet. Works for days ahead too, as in the detail sheet.
    private var canClaim: Bool { !isDone && occurrence?.claimedBy == nil }
    private var canComplete: Bool { !isDone && !store.isFuture(day, for: pet) }
    /// Only whoever did it, or an owner, can undo it.
    private var canUndo: Bool {
        guard let occurrence, isDone else { return false }
        return store.canUndo(occurrence, petID: pet.id)
    }

    func body(content: Content) -> some View {
        content
            // No actions, no menu. Hold to undo on a done card lies over it, outside the menu (see TaskCard).
            .contextMenu {
                if store.canEditTasks(of: task.petID) {
                    Button(action: onEdit) {
                        Label("Edit task", image: "pencil")
                    }
                }
                if canClaim {
                    Button {
                        Haptics.play(.marlowPrimary)
                        Task { await store.claim(task.id, on: day) }
                    } label: {
                        Label("I'm on it", image: "hand")
                    }
                }
                if canComplete {
                    Button(action: onComplete) {
                        Label("Mark as complete", image: "check-circle")
                    }
                }
                if isDone {
                    Button(action: onAddDetails) {
                        Label("Add photo or note", image: "camera-line")
                    }
                }
                if canUndo {
                    // The menu is already a deliberate second step, so no confirmation on top.
                    Button(role: .destructive, action: onUndo) {
                        // Tinted in the image itself: a menu draws a destructive item's title red but leaves a
                        // custom symbol black.
                        Label {
                            Text("Mark as not done")
                        } icon: {
                            Image(uiImage: UIImage(named: "arrow-return-line")!.withTintColor(.systemRed, renderingMode: .alwaysOriginal))
                        }
                    }
                }
            }
            // The haptic comes from a UIKit recognizer running alongside the menu's own: a SwiftUI long-press gesture
            // here stopped the menu from opening at all.
            .gesture(MenuPressHaptic(isEnabled: store.canEditTasks(of: task.petID) || canClaim || canComplete || isDone))
    }
}

/// Plays the sharp `marlowSnap` as a long press reaches the point where the context menu opens. It never claims the touch,
/// so the menu, the card's tap and scrolling all carry on as if it weren't there.
private struct MenuPressHaptic: UIGestureRecognizerRepresentable {
    var isEnabled: Bool

    func makeUIGestureRecognizer(context: Context) -> UILongPressGestureRecognizer {
        let press = UILongPressGestureRecognizer()
        // About when the system's own menu press commits.
        press.minimumPressDuration = 0.4
        press.cancelsTouchesInView = false
        press.delaysTouchesBegan = false
        press.delaysTouchesEnded = false
        press.delegate = context.coordinator
        press.isEnabled = isEnabled
        return press
    }

    func updateUIGestureRecognizer(_ recognizer: UILongPressGestureRecognizer, context: Context) {
        recognizer.isEnabled = isEnabled
    }

    func handleUIGestureRecognizerAction(_ recognizer: UILongPressGestureRecognizer, context: Context) {
        if recognizer.state == .began { Haptics.play(.marlowSnap) }
    }

    func makeCoordinator(converter: CoordinateSpaceConverter) -> Coordinator { Coordinator() }

    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        func gestureRecognizer(_ recognizer: UIGestureRecognizer,
                               shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool { true }
    }
}

// MARK: - Card styles

extension View {
    func outlinedCard(padding: CGFloat = 16, radius: CGFloat = 28) -> some View {
        // Task cards keep the lifted look: white with a soft shadow, unlike the flat outlined
        // cards elsewhere.
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        return self
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.cardFill, in: shape)
            .layeredShadow(shape)
    }
}

/// Full-width capsule button inside a card: gray to act, pale green once done, or orange for the
/// main choice of a pair.
struct CardButtonStyle: ButtonStyle {
    var isDone = false
    var isProminent = false
    var minHeight: CGFloat = 44
    /// Card-sized by default; a sheet's full-width button passes `.marlow(.title3)` to match PrimaryButton.
    var font: Font = .marlow(.callout, .semibold)
    /// Set when another button takes the touches and this one only draws its press.
    var isPressed: Bool?

    private var foreground: Color {
        isDone ? .onGreenTint : (isProminent ? .white : .controlInk)
    }

    private var fill: Color {
        isDone ? Color.marlowGreen.opacity(0.12) : (isProminent ? .marlowOrange : .fieldFill)
    }

    func makeBody(configuration: Configuration) -> some View {
        HeldPress(isPressed: isPressed ?? configuration.isPressed) { shown in
            body(configuration.label)
                .animation(.marlowPress) { $0.scaleEffect(shown ? 0.96 : 1) }
        }
    }

    private func body(_ label: Configuration.Label) -> some View {
        label
            .font(font)
            .labelStyle(CardButtonLabelStyle(isDone: isDone))
            .foregroundStyle(foreground)
            .tint(foreground)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .frame(maxWidth: .infinity, minHeight: minHeight)
            .padding(.horizontal, 8)
            .background(fill, in: Capsule())
            .contentShape(Capsule())
    }
}

private struct CardButtonLabelStyle: LabelStyle {
    var isDone: Bool

    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 8) {
            configuration.icon.foregroundStyle(isDone ? Color.marlowGreen : Color.controlInk)
            configuration.title
        }
    }
}

/// One width shared by the header avatar and the selected day, so the left edge reads as a single column.
enum TimelineMetrics {
    static let railWidth: CGFloat = 56
}

// MARK: - Week strip

struct WeekStrip: View {
    @Environment(AppStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var scrolledDay: Date?
    /// Days currently on screen, so a swipe to an off-screen day scrolls it into view.
    @State private var visibleDays: Set<Date> = []
    @State private var taps = 0

    static let days: [Date] = (-7...13).map { Date().startOfDay.adding(days: $0) }
    private var days: [Date] { Self.days }

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 8) {
                ForEach(days, id: \.self) { day in
                    let isSelected = Calendar.current.isDate(day, inSameDayAs: store.selectedDate)
                    DayCell(day: day,
                            isSelected: isSelected,
                            carers: isSelected ? carers(on: day) : [])
                        .onTapGesture {
                            if !isSelected { taps += 1 }
                            store.selectDate(day)
                        }
                        .onScrollVisibilityChange(threshold: 0.9) { visible in
                            if visible { visibleDays.insert(day) } else { visibleDays.remove(day) }
                        }
                }
            }
            // One tile that slides behind the row to the selected date. Only the tile animates: it is
            // always on screen and only its position changes, so a second swipe mid-slide just
            // retargets it. The days' own styling switches instantly (animating it could strand a
            // half-updated day on device when changes overlapped).
            .background(alignment: .topLeading) {
                selectionTile
                    .animation(reduceMotion ? nil : .marlowMove, value: store.selectedDate)
            }
            .scrollTargetLayout()
            .padding(.vertical, 6)
        }
        .scrollIndicators(.hidden)
        .scrollClipDisabled()
        .scrollPosition(id: $scrolledDay, anchor: .leading)
        .contentMargins(.horizontal, 16, for: .scrollContent)
        .onAppear {
            if scrolledDay == nil { scrolledDay = Date().startOfDay }
        }
        // Taps tick here; Back to today and the day swipe play their own.
        .marlowFeedback(.marlowSelect, trigger: taps)
        // "Back to today" brings today back into view too.
        .onChange(of: store.selectedDate) { _, day in
            if Calendar.current.isDateInToday(day) {
                withAnimation(.marlowMoveOrFade) { scrolledDay = day }
            } else if !visibleDays.contains(day.startOfDay) {
                // A swipe moved past the edge of the strip; bring the day into view.
                withAnimation(.marlowMoveOrFade) { scrolledDay = Calendar.current.date(byAdding: .day, value: -3, to: day.startOfDay) }
            }
        }
    }


    private var selectionTile: some View {
        let index = days.firstIndex { Calendar.current.isDate($0, inSameDayAs: store.selectedDate) }
        let count = carers(on: store.selectedDate).count
        let shape = DayTileShape(bumpWidth: count > 0 ? DayCell.pileWidth(count: count) + 4 : 0,
                                 bumpHeight: DayCell.pileHeight + 4)
        return shape
            .fill(Color.cardFill)
            .layeredShadow(shape)
            .frame(width: DayCell.width, height: DayCell.tileHeight)
            .offset(x: CGFloat(index ?? 0) * (DayCell.width + 8), y: DayCell.pileHeight / 2)
            .opacity(index == nil ? 0 : 1)
    }
}

extension WeekStrip {
    /// Who's caring that day: whoever completed or is on the day's tasks, up to three.
    func carers(on date: Date) -> [Person] {
        let day = Pet.day(for: date)
        var ids: [PersonID] = []
        for task in store.routine(of: store.pet, on: day) {
            guard let occurrence = store.occurrence(task.id, on: day) else { continue }
            for id in [occurrence.completedBy, occurrence.claimedBy].compactMap({ $0 }) where !ids.contains(id) {
                ids.append(id)
            }
        }
        return ids.prefix(3).compactMap { store.person($0) }
    }
}

private struct DayCell: View {
    let day: Date
    let isSelected: Bool
    /// Who's caring that day, shown as small avatars under the date.
    var carers: [Person]

    private let avatarSize: CGFloat = 16
    static let width: CGFloat = TimelineMetrics.railWidth + 6
    static let tileHeight: CGFloat = 76

    /// Only the selected day shows who's caring.
    private var showsPile: Bool { !carers.isEmpty && isSelected }
    /// Width of the overlapping facepile, ring included.
    static func pileWidth(count: Int) -> CGFloat {
        let n = CGFloat(count)
        return n * pileHeight - max(n - 1, 0) * pileOverlap
    }

    /// The facepile's height including its ring; half of it sits above the tile's top edge.
    static let pileHeight: CGFloat = 16 + 3
    private static let pileOverlap: CGFloat = 4
    private var pileHeight: CGFloat { Self.pileHeight }
    private var pileOverlap: CGFloat { Self.pileOverlap }

    var body: some View {
        // Allo's line height leaves a big gap between lines, so pull the date up.
        VStack(spacing: -2) {
            Text(day.formatted(.dateTime.weekday(.abbreviated)).uppercased())
                .font(.marlow(.subhead, .semibold))
                .foregroundStyle(isSelected ? Color.dangerText : Color.secondary)
            Text(day.formatted(.dateTime.day()))
                .font(.allo(30, .semibold)) // Date numeral: a one-off display size between title and largeTitle.
                .foregroundStyle(isSelected ? Color.primary : Color.secondary)
        }
        // Nudge the text down a touch so it clears the avatars sitting on the top edge.
        .offset(y: 2)
        .frame(width: Self.width, height: Self.tileHeight)
        // The facepile sits centered on the tile's top edge (the tile itself is drawn by the strip,
        // with a bump around the avatars so they read as part of it).
        .overlay(alignment: .top) {
            if showsPile {
                facepile.offset(y: -pileHeight / 2)
            }
        }
        .padding(.top, pileHeight / 2)
        .contentShape(Rectangle())
        // Selection styling never animates; the strip's sliding tile carries the motion.
        .transaction(value: isSelected) { $0.animation = nil }
    }

    // Overlapping facepile; each face gets a ring in the tile's color so they read as separate.
    private var facepile: some View {
        HStack(spacing: -pileOverlap) {
            ForEach(carers) { carer in
                InitialsAvatar(person: carer, size: avatarSize)
                    .padding(1.5)
                    .background(Circle().fill(Color.surface))
            }
        }
        .frame(height: pileHeight)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(carers.map(\.displayName).formatted(.list(type: .and)) + " caring")
    }
}

/// A rounded tile with an optional capsule bump centered on its top edge (for the day's avatars).
private struct DayTileShape: InsettableShape {
    var bumpWidth: CGFloat
    var bumpHeight: CGFloat
    var cornerRadius: CGFloat = 18
    var insetAmount: CGFloat = 0

    func path(in rect: CGRect) -> Path {
        let tile = rect.insetBy(dx: insetAmount, dy: insetAmount)
        let path = Path(roundedRect: tile, cornerRadius: max(cornerRadius - insetAmount, 0), style: .continuous)
        guard bumpWidth > 0 else { return path }
        let bump = CGRect(x: rect.midX - bumpWidth / 2, y: rect.minY - bumpHeight / 2,
                          width: bumpWidth, height: bumpHeight)
            .insetBy(dx: insetAmount, dy: insetAmount)
        return path.union(Path(roundedRect: bump, cornerRadius: bump.height / 2))
    }

    func inset(by amount: CGFloat) -> DayTileShape {
        var shape = self
        shape.insetAmount += amount
        return shape
    }
}


extension EnvironmentValues {
    /// True while the Activity page's day swipe is under the finger; cards ignore taps meanwhile.
    @Entry var isSwipingDays = false
    /// False while the tab holding this view is not the selected one.
    @Entry var isSelectedTab = true
}

/// A horizontal swipe that never competes with vertical scrolling: it declines to start unless the
/// finger is moving mostly sideways, and runs alongside the scroll view's own pan.
struct HorizontalSwipe: UIGestureRecognizerRepresentable {
    /// Off, the recognizer doesn't compete for touches at all.
    var isEnabled = true
    /// The horizontal distance so far; negative is toward the left.
    var onChanged: (CGFloat) -> Void
    /// The final distance and horizontal speed when the finger lifts (or the pan is cancelled).
    var onEnded: (CGFloat, CGFloat) -> Void

    func makeUIGestureRecognizer(context: Context) -> UIPanGestureRecognizer {
        let pan = UIPanGestureRecognizer()
        pan.delegate = context.coordinator
        pan.isEnabled = isEnabled
        return pan
    }

    func updateUIGestureRecognizer(_ recognizer: UIPanGestureRecognizer, context: Context) {
        recognizer.isEnabled = isEnabled
    }

    func handleUIGestureRecognizerAction(_ recognizer: UIPanGestureRecognizer, context: Context) {
        // Measured in the window: the view this sits on may itself move with the swipe (the pet
        // drawer drifts as it closes), and measuring in its space would feed that back into the drag.
        let distance = recognizer.translation(in: nil).x
        switch recognizer.state {
        case .began, .changed:
            onChanged(distance)
        case .ended:
            onEnded(distance, recognizer.velocity(in: nil).x)
        case .cancelled, .failed:
            onEnded(0, 0)
        default:
            break
        }
    }

    func makeCoordinator(converter: CoordinateSpaceConverter) -> Coordinator { Coordinator() }

    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        func gestureRecognizerShouldBegin(_ recognizer: UIGestureRecognizer) -> Bool {
            guard let pan = recognizer as? UIPanGestureRecognizer, let view = pan.view else { return false }
            let velocity = pan.velocity(in: view)
            guard abs(velocity.x) > abs(velocity.y) * 1.5 else { return false }
            // The screen edges belong to the pet drawer (left) and debug panel (right).
            if ScreenEdge.began(pan) { return false }
            // Leave sideways scrollers (the week strip) to scroll themselves.
            var hit = view.hitTest(pan.location(in: view), with: nil)
            while let current = hit, current !== view {
                if let scroll = current as? UIScrollView, scroll.contentSize.width > scroll.bounds.width + 1 {
                    return false
                }
                hit = current.superview
            }
            return true
        }

        // The page's vertical scroll runs alongside the swipe. So do the cards and buttons on the
        // page: they show their press right away (otherwise they'd claim the touch and the swipe
        // would never start), and ignore their tap while a swipe is under way (isSwipingDays).
        func gestureRecognizer(_ recognizer: UIGestureRecognizer,
                               shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool {
            if other.view is UIScrollView { return other is UIPanGestureRecognizer }
            return other.view?.isDescendant(of: recognizer.view ?? UIView()) == true
        }
    }
}

/// A rectangle filling its frame with a hole where `cutout` is. Used with even-odd fill as a hit shape.
private struct CutoutShape: Shape {
    var cutout: CGRect

    func path(in rect: CGRect) -> Path {
        var path = Path(rect)
        path.addRoundedRect(in: cutout, cornerSize: CGSize(width: 30, height: 30), style: .continuous)
        return path
    }
}

/// The empty state's picture: a walk, food and pills tile tumbled into a little pile, each cut out
/// of the page by a 4pt ring in the page's own color so the overlaps read.
private struct TaskPile: View {
    private let size: CGFloat = 64
    private let ring: CGFloat = 4
    /// Back to front: the middle tile sits on top.
    private let tiles: [(kind: TaskKind, x: CGFloat, y: CGFloat, angle: Double)] = [
        (.walk, -46, 6, -12),
        (.medication, 46, 8, 12),
        (.food, 0, -6, -3),
    ]

    var body: some View {
        ZStack {
            ForEach(tiles, id: \.kind) { tile in
                // Gray rather than the kinds' own colors: a quiet placeholder, not real tasks.
                Image(tile.kind.symbol)
                    .font(.system(size: size * 0.42, weight: .semibold))
                    .foregroundStyle(Color(.systemGray))
                    .frame(width: size, height: size)
                    .background(Color(.systemGray5), in: RoundedRectangle(cornerRadius: size * 0.3, style: .continuous))
                    .padding(ring)
                    .background(Color.pageBackground,
                                in: RoundedRectangle(cornerRadius: size * 0.3 + ring, style: .continuous))
                    .rotationEffect(.degrees(tile.angle))
                    .offset(x: tile.x, y: tile.y)
            }
        }
        .frame(width: size * 2.6, height: size + 32)
    }
}

/// Where a grid card draws its Complete button, for the button laid over it.
private struct CompleteButtonBounds: PreferenceKey {
    static var defaultValue: Anchor<CGRect>? { nil }
    static func reduce(value: inout Anchor<CGRect>?, nextValue: () -> Anchor<CGRect>?) { value = value ?? nextValue() }
}

/// Where a done grid card draws Hold to undo, for the button that lies over it.
private struct HoldButtonBounds: PreferenceKey {
    static var defaultValue: Anchor<CGRect>? { nil }
    static func reduce(value: inout Anchor<CGRect>?, nextValue: () -> Anchor<CGRect>?) { value = value ?? nextValue() }
}

/// Draws nothing of its own; reports each press and release, for a button drawn somewhere else.
private struct PressReportingStyle: ButtonStyle {
    @Binding var isPressed: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .contentShape(Capsule())
            .onChange(of: configuration.isPressed) { _, pressed in isPressed = pressed }
    }
}

@Observable
private final class DayChangeMode {
    var value: ActivityView.DayChange = .slide
}

/// A day coming in or going out, as the date change's mode says when it runs: sliding a page, fading, or
/// not moving at all (a swipe already carried it). Both effects always applied, so a mode change doesn't
/// rebuild the day.
private struct DayPageTransition: ViewModifier {
    let mode: DayChangeMode
    let store: AppStore
    let stride: CGFloat
    let removal: Bool
    let shown: Bool

    func body(content: Content) -> some View {
        let change = mode.value
        let forward = store.dateSlideEdge == .trailing
        let offset: CGFloat = removal ? (forward ? -stride : stride) : (forward ? stride : -stride)
        content
            .opacity(change == .fade && !shown ? 0 : 1)
            .offset(x: change == .slide && !shown ? offset : 0)
    }
}
