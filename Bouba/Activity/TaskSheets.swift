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
                        Button { editing = true } label: { Text("Edit").font(.bouba(.body, .medium)) }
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
        .presentationDragIndicator(.visible)
    }

    /// Without history there's nothing more to show, so the sheet stays at its content's own height, however tall
    /// (long notes included), instead of dragging up to empty space. Only content too tall for the screen opens full.
    /// With history it opens small and drags up to full for the history below. Read once as it presents; the sheet
    /// ignores later changes to its detents.
    private var detents: Set<PresentationDetent> {
        let hasHistory = store.completions(of: taskID).contains { $0.day != day }
        guard let fitted = fittedHeight, !hasHistory else { return [smallDetent, .large] }
        return fitted < Self.screenHeight * Self.maxFittedFraction ? [.height(fitted)] : [.large]
    }

    /// The tallest a hugging sheet gets, as a share of the screen, before it opens full height instead: about where
    /// the full-height sheet's top sits, below the status bar.
    private static let maxFittedFraction: CGFloat = 0.9

    private var fittedHeight: CGFloat? { contentHeight.map { ($0 + Self.chromeHeight).rounded() } }

    private static var screenHeight: CGFloat {
        UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.screen.bounds.height }.first ?? 874
    }

    /// Opens small: hugging short content, or at half height when there's more, then drags up to full.
    private var smallDetent: PresentationDetent {
        guard let fitted = fittedHeight else { return .medium }
        return fitted < Self.screenHeight / 2 ? .height(fitted) : .medium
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
    @State private var editingTime = false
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
                        .font(.bouba(.body, .semibold))
                    HStack(spacing: 6) {
                        // In orange, with its own icon, only when it has to happen on time. Leads the line.
                        if task.timeSensitive {
                            HStack(spacing: 4) {
                                Image("clock-alert")
                                Text("Time sensitive")
                            }
                            .foregroundStyle(Color.boubaOrangeText)
                            Text("·")
                                .foregroundStyle(Color.textSecondary)
                                .accessibilityHidden(true)
                        }
                        Text(Calendar.current.isDateInToday(day.date) ? "Today" : day.date.relativeDay)
                            .foregroundStyle(Color.textSecondary)
                    }
                    .font(.boubaSecondary(.subhead))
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
                Text("Recent").font(.bouba(.title3)).padding(.top, 4)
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
                            .foregroundStyle(Color.boubaGreen)
                            .symbolEffect(.bounce, options: .nonRepeating, value: completedPop)
                        HStack(spacing: 6) {
                            Text("Done by \(by == me ? "you" : store.person(by)?.displayName ?? "someone")\(occurrence.completedAt.map { " at \($0.timeString)" } ?? "")")
                                .font(.bouba(.subhead, .semibold))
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
                            .font(.boubaSecondary(.callout))
                            .foregroundStyle(Color.onGreenTint)
                    }
                    CompletionDetailView(occurrence: occurrence)
                    FlowLayout(spacing: 4, verticalSpacing: 6) {
                        if by == me {
                            Button { onWriteNote() } label: {
                                Text(occurrence.hasDetails ? "Edit details" : "Add details")
                                    .fixedSize(horizontal: true, vertical: false)
                            }
                        }
                        if by == me && !occurrence.isTimeEdited {
                            Button { editingTime = true } label: {
                                Text("Edit time")
                                    .fixedSize(horizontal: true, vertical: false)
                            }
                        }
                        if store.canUndo(occurrence, petID: pet.id) {
                            Button { confirmUndo = true } label: {
                                Text("Not done")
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
                    .font(.bouba(.footnote, .semibold))
                    .foregroundStyle(Color.controlInk)
                    .buttonStyle(.glass)
                }
                .padding(14)
                .background(Color.boubaGreen.opacity(0.1), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                .sheet(isPresented: $editingTime) {
                    CompletionTimeSheet(task: task, day: day, pet: pet, current: occurrence.completedAt ?? Date())
                        .solidSheet()
                }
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
                                .font(.bouba(.subhead, .semibold))
                            Spacer(minLength: 0)
                            if by == me || store.isOwner(of: pet.id) {
                                Button(by == me ? "I can't anymore" : "Free it up") {
                                    Task { await store.release(task.id, on: day) }
                                }
                                .font(.bouba(.footnote, .semibold))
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
                            Haptics.play(.boubaPrimary)
                            Task { await store.claim(task.id, on: day) }
                        } label: {
                            Label("I'll do it", image: "hand")
                        }
                        // As tall as Mark complete below it, with its text and icon size.
                        .buttonStyle(CardButtonStyle(minHeight: 67, font: .bouba(.title3)))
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
                .animation(reduceMotion ? .boubaFade : .spring(duration: 0.35, bounce: 0), value: occurrence?.claimedBy)
            }
        }
        // Completing grows Mark complete into the green banner; Mark as not done shrinks it back.
        // Like claiming, the change lands before the server answers, so animate on the state itself.
        .animation(reduceMotion ? .boubaFade : .spring(duration: 0.4, bounce: 0), value: occurrence?.completedBy)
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
                Text("\(Text(name).font(.bouba(.callout, .semibold))) \(Text(when.shortAgo).font(.boubaSecondary(.callout)).foregroundStyle(Color.textTertiary))")
                    .accessibilityLabel("\(name), \(when.relativeDay) at \(when.timeString)")
                // Always two lines, so rows without a note don't leave a gap beside the avatar.
                Text(occurrence.note.isEmpty ? "\(when.relativeDay) at \(when.timeString)" : occurrence.note)
                    .font(.boubaSecondary(.callout))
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
                            Text("Must be done within 30 minutes of the scheduled time")
                                .font(.boubaSecondary(.subhead))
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
                        .tint(Color.boubaOrange)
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
                        .font(.bouba(.subhead, .semibold))
                        .foregroundStyle(isSelected ? Color.boubaOrangeText : Color.textSecondary)
                        .frame(width: 38, height: 38)
                        .background(isSelected ? AnyShapeStyle(Color.boubaOrange.opacity(0.14)) : AnyShapeStyle(Color.fieldFill),
                                    in: Circle())
                        .overlay { Circle().strokeBorder(Color.boubaOrange, lineWidth: 1.5).opacity(isSelected ? 1 : 0) }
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
        .boubaFeedback(.boubaSelect, trigger: weekday)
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
                .animation(.boubaMoveOrFade, value: kind)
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
            .boubaFeedback(.boubaSelect, trigger: selected)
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
                    .tint(Color.boubaOrange)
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
                            .strokeBorder(Color.boubaOrange, lineWidth: Self.ringWidth)
                            .opacity(isSelected ? 1 : 0)
                            .instantSelection()
                    }
                    .selectionPop(isSelected)
                Text(choice.label)
                    .font(.bouba(.caption))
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
    @State private var loaded = false

    var body: some View {
        NavigationStack {
            ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                Text("How did it go?").font(.bouba(.body, .semibold))
                answerAndPhotos
                TextField("Anything worth sharing?", text: $note, axis: .vertical).font(.alloInput)
                    .lineLimit(3...8)
                    .fieldStyle()
                Spacer()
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
                            Task { await store.setDetails(note: note, answer: answer, photos: photos, on: task, day: day) }
                        }
                        dismiss()
                    }
                    .tint(Color.boubaOrange)
                }
            }
            .onAppear {
                guard !loaded else { return }
                loaded = true
                guard let occurrence = store.occurrence(taskID, on: day) else { return }
                note = occurrence.note
                answer = occurrence.answer
                photos = occurrence.photoPaths.map { Photo(path: $0) }
            }
        }
        // The keyboard would cover the answers and photos, so the note isn't focused on open.
        .presentationDetents([.large])
    }

    /// The task's quick answers as chips, then up to three photos.
    @ViewBuilder private var answerAndPhotos: some View {
        if let options = store.task(taskID)?.kind.quickOptions, !options.isEmpty {
            FlowLayout {
                ForEach(options, id: \.self) { o in
                    Chip(label: o, isSelected: answer == o) { answer = answer == o ? "" : o }
                }
            }
        }
        // Up to three, like task photos: a one-photo picker closes the moment a photo is tapped,
        // with no Add button, which felt abrupt next to the update sheet's picker.
        EditablePhotoGrid(photos: $photos, emptyTitle: "Add photos")
            .padding(.vertical, 6)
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

// MARK: - Completion time sheets

/// For a task ticked off late: when it was actually done, on the task's day and not in the future.
/// Saved as set by hand, so the team can see the time was changed.
private struct CompletionTimeSheet: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let task: CareTask
    let day: LocalDate
    let pet: Pet
    @State private var time: Date
    @State private var isSaving = false

    init(task: CareTask, day: LocalDate, pet: Pet, current: Date) {
        self.task = task
        self.day = day
        self.pet = pet
        _time = State(initialValue: current)
    }

    /// The task's day in the pet's time zone, up to now if that's today.
    private var range: ClosedRange<Date> {
        let start = day.start(in: pet.zone)
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = pet.zone
        let nextDay = calendar.date(byAdding: .day, value: 1, to: start) ?? start.addingTimeInterval(86_400)
        let end = min(Date(), nextDay.addingTimeInterval(-60))
        return start...max(start, end)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 4) {
                DatePicker("Done at", selection: $time, in: range, displayedComponents: .hourAndMinute)
                    .datePickerStyle(.wheel)
                    .labelsHidden()
                    .environment(\.timeZone, pet.zone)
                Text("Everyone on \(pet.name)'s team will see that the time was changed.")
                    .font(.boubaSecondary(.footnote))
                    .foregroundStyle(Color.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
            }
            .padding(.top, 12)
            .padding(.bottom, 4)
            .navigationTitle("When was it done?")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", icon: "cross") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", icon: "check") {
                        guard !isSaving else { return }
                        let boundedTime = min(max(time, range.lowerBound), range.upperBound)
                        Task {
                            isSaving = true
                            let saved = await store.setCompletionTime(boundedTime, task: task.id, on: day)
                            isSaving = false
                            if saved { dismiss() }
                        }
                    }
                    .tint(Color.boubaOrange)
                    .disabled(isSaving)
                }
            }
        }
        .presentationDetents([.height(340)])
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
                    .font(.bouba(.body, .semibold))
                    .multilineTextAlignment(.center)
                if let actual = occurrence.actualCompletedAt {
                    Text("It was actually marked as complete at \(actual.formatted(date: .omitted, time: .shortened)).")
                        .font(.boubaSecondary(.callout))
                        .foregroundStyle(Color.textSecondary)
                        .multilineTextAlignment(.center)
                } else {
                    Text("The original completion time isn't available for this older time change.")
                        .font(.boubaSecondary(.callout))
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
                        .font(.bouba(.body, .semibold))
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
