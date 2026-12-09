import SwiftUI

// MARK: - Task detail

extension View {
    /// Presents `TaskDetailSheet` for `task` on `day`, opened at exactly the height of its content.
    func taskDetailSheet(_ task: Binding<CareTask?>, day: LocalDate) -> some View {
        modifier(TaskDetailPresenter(task: task, day: day))
    }
}

/// A sheet only honors the detents it has when it first presents; changing them afterwards
/// (as the content measures itself) is ignored and it stays at medium. So this lays out an
/// invisible copy of the content first, then presents the sheet already sized to it.
private struct TaskDetailPresenter: ViewModifier {
    @Environment(AppStore.self) private var store
    @Binding var task: CareTask?
    let day: LocalDate
    @State private var measuring = false
    @State private var shown: Shown?
    @State private var contentHeight: CGFloat?

    /// The task and the day it was opened for, so a change of day underneath doesn't change the sheet.
    struct Shown: Identifiable {
        let taskID: TaskID
        let day: LocalDate
        var id: TaskID { taskID }
    }

    func body(content: Content) -> some View {
        content
            .background(alignment: .top) {
                if measuring, let task, let live = store.task(task.id) {
                    TaskDetailBody(task: live, day: day)
                        .padding(.horizontal, TaskDetailSheet.sideInset)
                        .fixedSize(horizontal: false, vertical: true)
                        .hidden()
                        .allowsHitTesting(false)
                        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height in
                            guard measuring else { return }
                            measuring = false
                            contentHeight = height
                            shown = Shown(taskID: task.id, day: day)
                        }
                }
            }
            .onChange(of: task?.id) { _, id in measuring = id != nil && shown == nil }
            .sheet(item: $shown, onDismiss: { task = nil }) { shown in
                TaskDetailSheet(taskID: shown.taskID, day: shown.day, contentHeight: contentHeight).solidSheet()
            }
    }
}

struct TaskDetailSheet: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let taskID: TaskID
    /// The day it was opened for, so a change of day underneath doesn't change what it shows.
    let day: LocalDate
    /// The content's height, measured before presenting, so short tasks open hugging it.
    var contentHeight: CGFloat? = nil

    /// The content's height as laid out in the sheet, so the sheet follows it when an edit adds or removes details.
    @State private var liveHeight: CGFloat?
    @State private var editing = false
    @State private var writingNote = false

    /// The floating sheet's inset from each screen edge, so the measuring copy wraps text the same.
    static let sideInset: CGFloat = 9
    /// Added to the content's height for a sheet that hugs it: the inline nav bar and drag
    /// indicator above (~66pt), less the ~22pt the floating sheet adds below a `.height` detent,
    /// leaving the content's own 20pt padding as the bottom margin. Measured on iOS 27.
    private static let chromeHeight: CGFloat = 44

    var body: some View {
        NavigationStack {
            Group {
                if let task = store.task(taskID) {
                    ScrollView {
                        TaskDetailBody(task: task, day: day,
                                       onWriteNote: { writingNote = true })
                            .onGeometryChange(for: CGFloat.self) { $0.size.height.rounded() } action: { liveHeight = $0 }
                    }
                    // The content's own 20pt bottom padding is the margin, so skip the bottom safe area.
                    .ignoresSafeArea(.container, edges: .bottom)
                    // Content that fits doesn't bounce, so a drag on it moves the sheet, not the page.
                    .scrollBounceBehavior(.basedOnSize)
                } else {
                    ContentUnavailableView("Task removed", image: "trash")
                }
            }
            .navigationTitle(store.task(taskID)?.title ?? "")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", icon: "cross") { dismiss() }
                }
                if let task = store.task(taskID), store.canEditTasks(of: task.petID) {
                    ToolbarItem(placement: .primaryAction) {
                        Button { editing = true } label: { Text("Edit").font(.marlow(.body, .medium)) }
                    }
                }
            }
            .sheet(isPresented: $editing) {
                if let task = store.task(taskID) {
                    TaskEditorSheet(task: task, petID: task.petID, onDelete: { dismiss() })
                        .solidSheet()
                }
            }
            .sheet(isPresented: $writingNote) {
                CompletionNoteSheet(taskID: taskID, day: day).solidSheet()
            }
        }
        // A schedule change (here or by someone else) that takes the task off this day drops its
        // card from the routine, so the sheet goes with it rather than offering work the server refuses.
        .onChange(of: store.task(taskID)?.isScheduled(on: day)) { _, scheduled in
            if scheduled == false { dismiss() }
        }
        .presentationDetents(detents)
        // SwiftUI keeps the detents the sheet opened with (and ignores changes while the editor is stacked on top),
        // so the controller gets them directly: the sheet grows or shrinks with its content after an edit.
        .background(SheetHeight(height: sheetHeight, expandable: expandable))
        .presentationDragIndicator(.visible)
    }

    /// Completed tasks and tasks with history can expand to full height. Other tasks hug their content.
    private var expandable: Bool {
        store.completions(of: taskID).contains { $0.day != day }
            || store.occurrence(taskID, on: day)?.completedBy != nil
    }

    /// The small detent's height: hugging the content, capped at half the screen when it can expand.
    /// Nil once the content is taller than a hugging sheet gets, so it opens at full height.
    private var sheetHeight: CGFloat? {
        guard let fitted = fittedHeight else { return Self.screenHeight / 2 }
        if expandable { return min(fitted, (Self.screenHeight / 2).rounded()) }
        return fitted < Self.screenHeight * Self.maxFittedFraction ? fitted : nil
    }

    private var detents: Set<PresentationDetent> {
        guard let height = sheetHeight else { return [.large] }
        return expandable ? [.height(height), .large] : [.height(height)]
    }

    /// The tallest a hugging sheet gets, as a share of the screen, before it opens full height instead: about where
    /// the full-height sheet's top sits, below the status bar.
    private static let maxFittedFraction: CGFloat = 0.9

    private var fittedHeight: CGFloat? {
        (liveHeight ?? contentHeight).map { ($0 + Self.chromeHeight).rounded() }
    }

    private static var screenHeight: CGFloat {
        UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.screen.bounds.height }.first ?? 874
    }
}

/// The detail sheet's content, also laid out invisibly beforehand to size the sheet.
private struct TaskDetailBody: View {
    @Environment(AppStore.self) private var store
    let task: CareTask
    let day: LocalDate
    var onWriteNote: () -> Void = {}
    @State private var confirmUndo = false
    @State private var lightbox: LightboxItem?
    /// Sheets for the manual time action and its audit details.
    @State private var showTimeInfo = false
    /// "I'll do it" and the "on it" banner share one frame, so claiming grows the button into the banner.
    /// Mark complete and the green "Done" banner do the same.
    @Namespace private var claimMorph
    /// Bumped when the task is completed while the sheet is open, so the banner's check bounces once.
    @State private var completedPop = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// The button and banner cross-fade inside the shared frame; Reduce Motion keeps only the fade.
    private var claimTransition: AnyTransition {
        reduceMotion ? .opacity : .opacity.combined(with: .scale(scale: 0.97))
    }

    var body: some View {
        let pet = store.pets.first { $0.id == task.petID } ?? store.pet
        let occurrence = store.occurrence(task.id, on: day)
        let isFuture = store.isFuture(day, for: pet)
        let history = store.completions(of: task.id).filter { $0.day != day }.prefix(8)

        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 12) {
                IconTile(kind: task.kind, size: 50)
                VStack(alignment: .leading, spacing: 2) {
                    Text(task.scheduleString)
                        .font(.marlow(.body, .semibold))
                    HStack(spacing: 6) {
                        // In orange, with its own icon, only when it has to happen on time. Leads the line.
                        if task.timeSensitive {
                            HStack(spacing: 4) {
                                Image("clock-alert")
                                Text("Time sensitive")
                            }
                            .foregroundStyle(Color.marlowOrangeText)
                            Text("·")
                                .foregroundStyle(Color.textSecondary)
                                .accessibilityHidden(true)
                        }
                        Text(Calendar.current.isDateInToday(day.date) ? "Today" : day.date.relativeDay)
                            .foregroundStyle(Color.textSecondary)
                    }
                    .font(.marlowSecondary(.subhead))
                    .lineLimit(1)
                    .accessibilityElement(children: .combine)
                }
            }

            if !task.amount.isEmpty || !task.instructions.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    if !task.amount.isEmpty {
                        KeyValueRow(symbol: task.kind.amountSymbol, label: "Amount", value: task.amount)
                    }
                    if !task.instructions.isEmpty {
                        KeyValueRow(symbol: "quote", label: "How to", value: task.instructions)
                    }
                }
                .staticCard()
            }

            let photos = task.photoPaths.map(Photo.init(path:))
            if !photos.isEmpty {
                ScrollView(.horizontal) {
                    HStack(spacing: 8) {
                        ForEach(Array(photos.enumerated()), id: \.element.id) { i, photo in
                            Button {
                                lightbox = LightboxItem(photos: photos, index: i)
                            } label: {
                                PhotoView(photo: photo)
                                    .frame(width: 110, height: 110)
                                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                            }
                            .buttonStyle(PressableStyle())
                            .accessibilityLabel("Photo \(i + 1) of \(photos.count)")
                        }
                    }
                }
                .scrollIndicators(.hidden)
                .scrollClipDisabled()
                .photoLightbox($lightbox)
            }

            status(pet: pet, occurrence: occurrence, isFuture: isFuture)

            if !history.isEmpty {
                Text("Recent").font(.marlow(.title3)).padding(.top, 4)
                // Laid out like a feed: plain rows split by hairlines, no card.
                VStack(spacing: 0) {
                    ForEach(Array(history)) { c in
                        if c.id != history.first?.id { Hairline() }
                        CompletionRow(occurrence: c)
                            .padding(.vertical, 12)
                    }
                }
                .padding(.top, -8)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Who did it, or who's on it, and what you can do about it.
    @ViewBuilder
    private func status(pet: Pet, occurrence: TaskOccurrence?, isFuture: Bool) -> some View {
        let me = store.me?.id
        Group {
            if let occurrence, let by = occurrence.completedBy {
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 10) {
                        Image("check-circle")
                            .foregroundStyle(Color.marlowGreen)
                            .symbolEffect(.bounce, options: .nonRepeating, value: completedPop)
                        HStack(spacing: 6) {
                            Text("Done by \(by == me ? "you" : store.person(by)?.displayName ?? "someone")\(occurrence.completedAt.map { " at \($0.timeString)" } ?? "")")
                                .font(.marlow(.subhead, .semibold))
                                .foregroundStyle(Color.onGreenTint)
                            if occurrence.isTimeEdited {
                            Button {
                                showTimeInfo = true
                            } label: {
                                Image("info")
                                    .font(.system(size: 12, weight: .regular))
                                    .foregroundStyle(Color.onGreenTint.opacity(0.72))
                                    .frame(width: 22, height: 22)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(PressableStyle())
                            .accessibilityLabel("Time set by hand")
                            }
                        }
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        Spacer(minLength: 0)
                    }
                    if !occurrence.note.isEmpty {
                        Text(occurrence.note)
                            .font(.marlowSecondary(.callout))
                            .foregroundStyle(Color.onGreenTint)
                    }
                    CompletionDetailView(occurrence: occurrence)
                    FlowLayout(spacing: 4, verticalSpacing: 6) {
                        if by == me {
                            Button { onWriteNote() } label: {
                                Text(occurrence.hasDetails ? "Edit details" : "Add photo or note")
                                    .fixedSize(horizontal: true, vertical: false)
                            }
                        }
                        if store.canUndo(occurrence, petID: pet.id) {
                            Button { confirmUndo = true } label: {
                                Text("Mark as not done")
                                    .fixedSize(horizontal: true, vertical: false)
                            }
                                // On the button, so the confirmation points at it rather than at the sheet.
                                .confirmationDialog("Mark \(task.title) as not done?", isPresented: $confirmUndo,
                                                    titleVisibility: .visible) {
                                    Button("Mark as not done", role: .destructive) {
                                        Task { await store.undoCompletion(task.id, on: day) }
                                    }
                                }
                        }
                    }
                    .font(.marlow(.footnote, .semibold))
                    .foregroundStyle(Color.controlInk)
                    .buttonStyle(.glass)
                }
                .padding(14)
                .background(Color.marlowGreen.opacity(0.1), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                .sheet(isPresented: $showTimeInfo) {
                    CompletionTimeInfoSheet(task: task, day: day, occurrence: occurrence, by: by, me: me)
                        .solidSheet()
                }
                .matchedGeometryEffect(id: "complete", in: claimMorph)
                .transition(claimTransition)
            } else {
                VStack(spacing: 10) {
                    if let by = occurrence?.claimedBy {
                        HStack(spacing: 10) {
                            if let person = store.person(by) { InitialsAvatar(person: person, size: 28) }
                            Text(by == me ? "You're on it" : "\(store.person(by)?.displayName ?? "Someone")'s on it")
                                .font(.marlow(.subhead, .semibold))
                            Spacer(minLength: 0)
                            if by == me || store.isOwner(of: pet.id) {
                                Button(by == me ? "I can't anymore" : "Free it up") {
                                    Task { await store.release(task.id, on: day) }
                                }
                                .font(.marlow(.footnote, .semibold))
                                .foregroundStyle(Color.controlInk)
                                .buttonStyle(.glass)
                            }
                        }
                        .padding(14)
                        .background(Color.fieldFill, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                        .matchedGeometryEffect(id: "claim", in: claimMorph)
                        .transition(claimTransition)
                    } else {
                        // Claiming says "I'll do it", so nobody doubles up. Works for days ahead too.
                        Button {
                            Haptics.play(.marlowPrimary)
                            Task { await store.claim(task.id, on: day) }
                        } label: {
                            Label("I'll do it", image: "hand")
                        }
                        // As tall as Mark complete below it, with its text and icon size.
                        .buttonStyle(CardButtonStyle(minHeight: 67, font: .marlow(.title3)))
                        .matchedGeometryEffect(id: "claim", in: claimMorph)
                        .transition(claimTransition)
                    }
                    if !isFuture {
                        PrimaryButton(title: "Mark complete", icon: "check-circle") {
                            Task { await store.complete(task.id, on: day) }
                        }
                        .matchedGeometryEffect(id: "complete", in: claimMorph)
                        .transition(claimTransition)
                    }
                }
                // The claim lands before the server answers, so animate on the state itself: claiming,
                // "I can't anymore" and someone else picking it up all morph the same way.
                .animation(reduceMotion ? .marlowFade : .spring(duration: 0.35, bounce: 0), value: occurrence?.claimedBy)
            }
        }
        // Completing grows Mark complete into the green banner; Mark as not done shrinks it back.
        // Like claiming, the change lands before the server answers, so animate on the state itself.
        .animation(reduceMotion ? .marlowFade : .spring(duration: 0.4, bounce: 0), value: occurrence?.completedBy)
        .onChange(of: occurrence?.completedBy) { old, new in
            if old == nil, new != nil, !reduceMotion { completedPop += 1 }
        }
    }
}

struct CompletionRow: View {
    let occurrence: TaskOccurrence
    @Environment(AppStore.self) private var store

    var body: some View {
        let person = store.person(occurrence.completedBy)
        let name = occurrence.completedBy == store.me?.id ? "You" : person?.displayName ?? "Someone"
        let when = occurrence.completedAt ?? occurrence.day.date
        HStack(alignment: .top, spacing: 12) {
            Group {
                if let person { InitialsAvatar(person: person, size: 36) } else { InitialsAvatar(name: name, size: 36) }
            }
            .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text("\(Text(name).font(.marlow(.callout, .semibold))) \(Text(when.shortAgo).font(.marlowSecondary(.callout)).foregroundStyle(Color.textTertiary))")
                    .accessibilityLabel("\(name), \(when.relativeDay) at \(when.timeString)")
                // Always two lines, so rows without a note don't leave a gap beside the avatar.
                Text(occurrence.note.isEmpty ? "\(when.relativeDay) at \(when.timeString)" : occurrence.note)
                    .font(.marlowSecondary(.callout))
                    .foregroundStyle(Color.textSecondary)
                CompletionDetailView(occurrence: occurrence, photoSize: 72)
                    .padding(.top, 4)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

extension TaskOccurrence {
    var hasDetails: Bool { !note.isEmpty || !answer.isEmpty || !photoPaths.isEmpty }
}

/// The quick answer and photos of a completion, if any, for the task sheet and the history rows.
struct CompletionDetailView: View {
    let occurrence: TaskOccurrence
    var photoSize: CGFloat = 120
    @State private var lightbox: LightboxItem?

    var body: some View {
        let photos = occurrence.photoPaths.map(Photo.init(path:))
        if !occurrence.answer.isEmpty || !photos.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                if !occurrence.answer.isEmpty {
                    Tag(text: occurrence.answer, color: .ink, fillOpacity: 0.06)
                }
                if !photos.isEmpty {
                    HStack(spacing: 8) {
                        ForEach(Array(photos.enumerated()), id: \.element.id) { i, photo in
                            Button { lightbox = LightboxItem(photos: photos, index: i) } label: {
                                PhotoView(photo: photo)
                                    .frame(width: photoSize, height: photoSize)
                                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            }
                            .buttonStyle(PressableStyle())
                            .accessibilityLabel("Photo \(i + 1) of \(photos.count)")
                        }
                    }
                }
            }
            .photoLightbox($lightbox)
        }
    }
}

// MARK: - Task editor

/// Adds a task to a pet's routine, or edits one. For owners, and sitters they let.
struct TaskEditorSheet: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    /// The task being edited, as it was when the sheet opened; nil for a new one.
    private let task: CareTask?
    private var taskID: TaskID? { task?.id }
    private let petID: PetID
    var onDelete: (() -> Void)? = nil

    @State private var kind: TaskKind
    @State private var title: String
    @State private var instructions: String
    @State private var time: Date
    @State private var photos: [Photo]
    @State private var loaded = false
    @State private var timeSensitive: Bool
    @State private var repeats: Repeats
    /// Weekly: ISO day, 1 = Monday. Kept while another choice is picked, so switching back restores it.
    @State private var weekday: Int
    /// One time: the day, in the pet's time zone.
    @State private var onceOn: LocalDate
    @State private var amount: String
    @State private var confirmDelete = false
    @State private var showKindPicker = false

    init(task: CareTask?, petID: PetID, onDelete: (() -> Void)? = nil) {
        self.task = task
        self.petID = petID
        self.onDelete = onDelete
        let kind = task?.kind ?? .food
        _kind = State(initialValue: kind == .unknown ? .custom : kind)
        _title = State(initialValue: task?.title ?? TaskKind.food.defaultTitle)
        _instructions = State(initialValue: task?.instructions ?? "")
        _time = State(initialValue: (task?.dueTime ?? TimeOfDay(hour: 9, minute: 0)).date)
        _timeSensitive = State(initialValue: task?.timeSensitive ?? false)
        _amount = State(initialValue: task?.amount ?? "")
        _photos = State(initialValue: task?.photoPaths.map { Photo(path: $0) } ?? [])
        let today = LocalDate(Date(), in: .current)
        _repeats = State(initialValue: task.map { $0.repeats == .unknown ? .daily : $0.repeats } ?? .daily)
        _weekday = State(initialValue: task?.weekday ?? today.isoWeekday)
        _onceOn = State(initialValue: task?.onceOn ?? today)
    }

    private var isNew: Bool { taskID == nil }
    private var trimmedTitle: String { title.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        NavigationStack {
            SheetForm {
                kindHeader

                FormCard("") {
                    MenuRow("Repeats", selection: $repeats) {
                        ForEach(Repeats.choices, id: \.self) { Text($0.label).tag($0) }
                    }
                    switch repeats {
                    case .weekly:
                        FormDivider()
                        weekdayRow
                    case .once:
                        FormDivider()
                        DatePicker("On", selection: onceDate, in: earliestOnceDate..., displayedComponents: .date)
                            .formRow()
                    case .daily, .unknown:
                        EmptyView()
                    }
                    FormDivider()
                    DatePicker("Complete at", selection: $time, displayedComponents: .hourAndMinute)
                        .formRow()
                    FormDivider()
                    HStack(alignment: .top, spacing: 12) {
                        Image("clock-alert")
                            .frame(width: 20, height: 20)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Time sensitive")
                            // Says what "on time" means, so owner and sitter read it the same way.
                            Text("Must be done within 30 minutes of scheduled time")
                                .font(.marlowSecondary(.subhead))
                                .foregroundStyle(Color.textSecondary)
                        }
                        Spacer(minLength: 8)
                        Toggle("Time sensitive", isOn: $timeSensitive)
                            .labelsHidden()
                    }
                    .tint(Color.toggleTint)
                    .formRow()
                }

                FormGroup("") {
                    TextField("Walk, Breakfast…", text: $title).labeledField("Name")
                }

                FormGroup("") {
                    // A number and a unit for the kind (cups for food, pills for meds), or free text.
                    AmountField(kind: kind, amount: $amount)
                }

                FormGroup("Instructions") {
                    TextField("How should this be done?", text: $instructions, axis: .vertical)
                        .lineLimit(3...8)
                        .fieldStyle()
                }

                FormGroup("Photos") {
                    EditablePhotoGrid(photos: $photos)
                }

                if let taskID {
                    CardRows {
                        Button(role: .destructive) {
                            confirmDelete = true
                        } label: {
                            Text("Delete task")
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .formRow()
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(CardPressStyle())
                        .foregroundStyle(Color.dangerText)
                        .confirmationDialog("Delete \u{201C}\(trimmedTitle)\u{201D}?", isPresented: $confirmDelete, titleVisibility: .visible) {
                            Button("Delete task", role: .destructive) {
                                Task { await store.deleteTask(taskID) }
                                dismiss()
                                onDelete?()
                            }
                            Button("Cancel", role: .cancel) {}
                        } message: {
                            Text("It comes off the routine for everyone.")
                        }
                    }
                }
            }
            .onAppear {
                // A new task's weekday and date start on the day being looked at, if it's not past.
                if isNew, !loaded {
                    let day = max(store.day, petToday)
                    weekday = day.isoWeekday
                    onceOn = day
                    loaded = true
                }
            }
            .sheet(isPresented: $showKindPicker) {
                TaskKindPickerSheet(kind: kind) { choice in
                    if title.isEmpty || title == kind.defaultTitle {
                        title = choice.defaultTitle
                    }
                    kind = choice
                }
            }
            .navigationTitle(isNew ? "New task" : "Edit task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", icon: "cross") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", icon: "check", action: save)
                        .disabled(trimmedTitle.isEmpty)
                        // A sheet's primary action is brand orange, like PrimaryButton.
                        .tint(Color.marlowOrange)
                }
            }
        }
    }

    private var petToday: LocalDate {
        (store.pets.first { $0.id == petID } ?? store.pet).today
    }

    /// The one-time day as a Date for the picker: midnight on this phone, read back the same way.
    private var onceDate: Binding<Date> {
        Binding { onceOn.date } set: { onceOn = LocalDate($0, in: .current) }
    }

    /// No picking a past day, unless the task was already set to one.
    private var earliestOnceDate: Date { min(onceOn, petToday).date }

    /// One letter per day, in this phone's week order. Picks one day.
    private var weekdayRow: some View {
        HStack(spacing: 0) {
            ForEach(Array(Repeats.weekdaysInOrder.enumerated()), id: \.element) { offset, day in
                if offset > 0 { Spacer(minLength: 2) }
                let isSelected = weekday == day
                Button { weekday = day } label: {
                    Text(Repeats.weekdayLetter(day))
                        .font(.marlow(.subhead, .semibold))
                        .foregroundStyle(isSelected ? Color.marlowOrangeText : Color.textSecondary)
                        .frame(width: 38, height: 38)
                        .background(isSelected ? AnyShapeStyle(Color.marlowOrange.opacity(0.14)) : AnyShapeStyle(Color.fieldFill),
                                    in: Circle())
                        .overlay { Circle().strokeBorder(Color.marlowOrange, lineWidth: 1.5).opacity(isSelected ? 1 : 0) }
                        .instantSelection()
                        .contentShape(Circle())
                }
                .buttonStyle(InstantSelectStyle())
                .accessibilityLabel(Repeats.weekdayName(day))
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .marlowFeedback(.marlowSelect, trigger: weekday)
    }

    /// The task's icon, large and centered, with a pencil badge like your photo on Me. Opens the kind picker.
    private var kindHeader: some View {
        Button { showKindPicker = true } label: {
            IconTile(kind: kind, size: 84)
                .overlay(alignment: .bottomTrailing) {
                    Image("pencil")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Color.controlInk)
                        .frame(width: 34, height: 34)
                        .background(Color.fieldFill, in: Circle())
                        .overlay(Circle().strokeBorder(Color.pageBackground, lineWidth: 3))
                        .offset(x: 10, y: 10)
                }
                .animation(.marlowMoveOrFade, value: kind)
        }
        .buttonStyle(PressableStyle())
        .accessibilityLabel("Kind of task: \(kind.label)")
        .accessibilityHint("Changes the kind of task")
        .frame(maxWidth: .infinity)
        .padding(.top, 8)
    }

    private func save() {
        let task = Backend.NewTask(kind: kind, title: trimmedTitle,
                                   instructions: instructions.trimmingCharacters(in: .whitespacesAndNewlines),
                                   dueTime: TimeOfDay(time),
                                   amount: amount.trimmingCharacters(in: .whitespacesAndNewlines),
                                   timeSensitive: timeSensitive, repeats: repeats, weekday: weekday, onceOn: onceOn)
        let photos = photos
        if let old = self.task {
            Task { await store.updateTask(old, task, photos: photos) }
        } else {
            Task { await store.addTask(to: petID, task, photos: photos) }
        }
        dismiss()
    }
}

// MARK: - Task kind picker

/// The kinds of task in rows of five, the pick ringed in orange, like Change color's swatches.
/// Close leaves the task as it was; Done hands the pick back.
private struct TaskKindPickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selected: TaskKind
    /// The grid's height, measured, so the sheet hugs it.
    @State private var contentHeight: CGFloat = 220
    let onDone: (TaskKind) -> Void

    init(kind: TaskKind, onDone: @escaping (TaskKind) -> Void) {
        _selected = State(initialValue: kind)
        self.onDone = onDone
    }

    private let columnCount = 5
    private static let tileSize: CGFloat = 54
    /// Space between a tile and its selected ring, then the ring itself.
    private static let ringGap: CGFloat = 4
    private static let ringWidth: CGFloat = 2.5
    /// Added to the content's height for the sheet's: the inline nav bar, less the ~22pt the floating sheet adds below.
    private static let chromeHeight: CGFloat = 44

    var body: some View {
        NavigationStack {
            // Rows of five with the outer icons on the edges, so the side inset matches the page's.
            VStack(spacing: 18) {
                ForEach(Array(stride(from: 0, to: TaskKind.choices.count, by: columnCount)), id: \.self) { start in
                    HStack(spacing: 0) {
                        ForEach(Array(TaskKind.choices[start..<min(start + columnCount, TaskKind.choices.count)].enumerated()), id: \.element) { offset, choice in
                            if offset > 0 { Spacer(minLength: 2) }
                            kindButton(choice)
                        }
                    }
                }
            }
            .marlowFeedback(.marlowSelect, trigger: selected)
            .padding(.horizontal, 20)
            // About 32pt below the header's buttons, and about 24pt above the sheet's bottom edge.
            .padding(.top, 32)
            .padding(.bottom, 4)
            .fixedSize(horizontal: false, vertical: true)
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { contentHeight = $0 }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .navigationTitle("Kind of task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", icon: "cross") { dismiss() }
                        .tint(Color.primary)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done", icon: "check") {
                        onDone(selected)
                        dismiss()
                    }
                    .tint(Color.marlowOrange)
                }
            }
        }
        .presentationDetents([.height(contentHeight + Self.chromeHeight)])
        // Stacked on the editor sheet, a changed detent is ignored, so the height goes to the controller itself.
        .background(SheetHeight(height: (contentHeight + Self.chromeHeight).rounded()))
        .presentationDragIndicator(.hidden)
        .solidSheet()
    }

    private func kindButton(_ choice: TaskKind) -> some View {
        let isSelected = selected == choice
        let size = Self.tileSize
        let ringRadius = size * 0.3 + Self.ringGap
        return Button { selected = choice } label: {
            VStack(spacing: 6) {
                IconTile(kind: choice, size: size)
                    .padding(Self.ringGap)
                    .overlay {
                        RoundedRectangle(cornerRadius: ringRadius, style: .continuous)
                            .strokeBorder(Color.marlowOrange, lineWidth: Self.ringWidth)
                            .opacity(isSelected ? 1 : 0)
                            .instantSelection()
                    }
                    .selectionPop(isSelected)
                Text(choice.label)
                    .font(.marlow(.caption))
                    .foregroundStyle(isSelected ? Color.primary : Color.secondary)
                    .lineLimit(1)
                    .fixedSize()
            }
            // Every item is the ring's width, so the two rows line up in columns.
            .frame(width: size + Self.ringGap * 2)
        }
        .buttonStyle(InstantSelectStyle())
        .accessibilityLabel(choice.label)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

// MARK: - How a completion went

/// A quick answer, photo and note on something you completed, like "Ate it all" or "Pulled a lot today".
struct CompletionNoteSheet: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let taskID: TaskID
    let day: LocalDate

    @State private var note = ""
    @State private var answer = ""
    @State private var photos: [Photo] = []
    @State private var completedAt = Date()
    @State private var loaded = false

    private var completionTimeRange: ClosedRange<Date> {
        guard let task = store.task(taskID), let pet = store.pets.first(where: { $0.id == task.petID }) else {
            return Date.distantPast...Date()
        }
        let start = day.start(in: pet.zone)
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = pet.zone
        let nextDay = calendar.date(byAdding: .day, value: 1, to: start) ?? start.addingTimeInterval(86_400)
        let end = min(Date(), nextDay.addingTimeInterval(-60))
        return start...max(start, end)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    answerOptions
                    FormGroup("Notes") {
                        TextField("Anything worth sharing?", text: $note, axis: .vertical)
                            .lineLimit(3...8)
                            .fieldStyle()
                    }
                    FormGroup("Photos") {
                        EditablePhotoGrid(photos: $photos, emptyTitle: "Add photos")
                    }
                    if let task = store.task(taskID), let pet = store.pets.first(where: { $0.id == task.petID }) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Edit time")
                                .formHeaderStyle()
                                .foregroundStyle(Color.textTertiary)
                                .padding(.horizontal, 16)
                            CardRows {
                                HStack(spacing: 12) {
                                    Text("Completed at")
                                        .font(.marlow(.callout, .medium))
                                        .foregroundStyle(Color.ink)
                                    Spacer(minLength: 8)
                                    DatePicker("Completed at", selection: $completedAt, in: completionTimeRange, displayedComponents: .hourAndMinute)
                                        .labelsHidden()
                                        .environment(\.timeZone, pet.zone)
                                }
                                .formRow()
                            }
                        }
                        Text("The care team will see that the time has been edited.")
                            .font(.marlowSecondary(.footnote))
                            .foregroundStyle(Color.textTertiary)
                            .padding(.horizontal, 16)
                    }
                }
                .padding(20)
            }
            .navigationTitle(store.task(taskID)?.title ?? "Note")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", icon: "cross") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", icon: "check") {
                        if let task = store.task(taskID) {
                            let (note, answer, photos) = (note, answer, photos)
                            let completedAt = completedAt
                            Task {
                                let detailsSaved = await store.setDetails(note: note, answer: answer, photos: photos, on: task, day: day)
                                guard detailsSaved else { return }
                                var timeSaved = true
                                if let occurrence = store.occurrence(taskID, on: day),
                                   let pet = store.pets.first(where: { $0.id == task.petID }) {
                                    var calendar = Calendar(identifier: .gregorian)
                                    calendar.timeZone = pet.zone
                                    let old = occurrence.completedAt ?? completedAt
                                    let oldParts = calendar.dateComponents([.hour, .minute], from: old)
                                    let newParts = calendar.dateComponents([.hour, .minute], from: completedAt)
                                    if oldParts.hour != newParts.hour || oldParts.minute != newParts.minute {
                                        timeSaved = await store.setCompletionTime(completedAt, task: taskID, on: day)
                                    }
                                }
                                if timeSaved { dismiss() }
                            }
                        }
                    }
                    .tint(Color.marlowOrange)
                }
            }
            .onAppear {
                guard !loaded else { return }
                loaded = true
                guard let occurrence = store.occurrence(taskID, on: day) else { return }
                note = occurrence.note
                answer = occurrence.answer
                photos = occurrence.photoPaths.map { Photo(path: $0) }
                completedAt = occurrence.completedAt ?? Date()
            }
        }
        // The keyboard would cover the answers and photos, so the note isn't focused on open.
        .presentationDetents([.large])
    }

    /// The task's quick answers as chips.
    @ViewBuilder private var answerOptions: some View {
        if let options = store.task(taskID)?.kind.quickOptions, !options.isEmpty {
            FlowLayout {
                ForEach(options, id: \.self) { o in
                    Chip(label: o, isSelected: answer == o) { answer = answer == o ? "" : o }
                }
            }
        }
    }
}

extension TaskDetailBody {
    /// "Andrew changed the done time at 9:14 PM." Said for owners and the team, so a time that was
    /// fixed later reads as a correction rather than when the box was ticked.
    fileprivate func timeEditedMessage(_ occurrence: TaskOccurrence, by: PersonID, me: PersonID?) -> String {
        let who = by == me ? "You" : store.person(by)?.displayName ?? "Someone"
        guard let edited = occurrence.completedTimeEditedAt else { return "" }
        let when = Calendar.current.isDateInToday(edited) ? edited.timeString : "\(edited.relativeDay) at \(edited.timeString)"
        return "\(who) changed the done time at \(when). It was ticked off later than it was done."
    }
}

private struct CompletionTimeInfoSheet: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let task: CareTask
    let day: LocalDate
    let occurrence: TaskOccurrence
    let by: PersonID
    let me: PersonID?

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Text("\(by == me ? "You" : store.person(by)?.displayName ?? "Someone") set the time manually.")
                    .font(.marlow(.body, .semibold))
                    .multilineTextAlignment(.center)
                if let actual = occurrence.actualCompletedAt {
                    Text("It was actually marked as complete at \(actual.formatted(date: .omitted, time: .shortened)).")
                        .font(.marlowSecondary(.callout))
                        .foregroundStyle(Color.textSecondary)
                        .multilineTextAlignment(.center)
                } else {
                    Text("The original completion time isn't available for this older time change.")
                        .font(.marlowSecondary(.callout))
                        .foregroundStyle(Color.textSecondary)
                        .multilineTextAlignment(.center)
                }
                Spacer(minLength: 0)
                Button {
                    Task {
                        await store.resetCompletionTime(task.id, on: day)
                        dismiss()
                    }
                } label: {
                    Text("Reset to actual time")
                        .font(.marlow(.body, .semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                }
                .buttonStyle(.glass)
                .disabled(occurrence.actualCompletedAt == nil)
            }
            .padding(24)
            .navigationTitle("Time set manually")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", icon: "cross") { dismiss() }
                }
            }
        }
        .presentationDetents([.height(280)])
    }
}
