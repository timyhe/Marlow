import SwiftUI

// MARK: - Task detail

struct TaskDetailSheet: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let taskID: TaskID
    /// The day it was opened for, so a change of day underneath doesn't change what it shows.
    let day: LocalDate

    @State private var editing = false
    @State private var writingNote = false
    @State private var confirmUndo = false
    /// Full height of the scroll content plus its insets, so the sheet can hug it.
    @State private var fittedHeight: CGFloat?
    @State private var detent: PresentationDetent = .medium

    var body: some View {
        NavigationStack {
            Group {
                if let task = store.task(taskID) {
                    content(task)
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
                if let task = store.task(taskID), store.isOwner(of: task.petID) {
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
        .presentationDetents([smallDetent, .large], selection: $detent)
        .presentationDragIndicator(.visible)
    }

    /// Half the screen, the system's medium height.
    private var halfScreen: CGFloat {
        let screen = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.screen.bounds.height }.first
        return (screen ?? 874) / 2
    }

    /// Opens small: hugging short content, or at half height when there's more, then drags up to full.
    private var smallDetent: PresentationDetent {
        guard let fittedHeight, fittedHeight < halfScreen else { return .medium }
        return .height(fittedHeight)
    }

    private func content(_ task: CareTask) -> some View {
        let pet = store.pets.first { $0.id == task.petID } ?? store.pet
        let occurrence = store.occurrence(task.id, on: day)
        let isFuture = store.isFuture(day, for: pet)
        let history = store.completions(of: task.id).filter { $0.day != day }.prefix(8)

        return ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack(spacing: 12) {
                    IconTile(kind: task.kind, size: 50)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Daily at \(task.timeString)")
                            .font(.bouba(.body, .semibold))
                        Text(Calendar.current.isDateInToday(day.date) ? "Today" : day.date.relativeDay)
                            .font(.boubaSecondary(.subhead))
                            .foregroundStyle(Color.textSecondary)
                    }
                }

                if !task.instructions.isEmpty {
                    KeyValueRow(symbol: "quote", label: "How to", value: task.instructions)
                        .staticCard()
                }

                status(task, pet: pet, occurrence: occurrence, isFuture: isFuture)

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
        // The content's own 20pt bottom padding is the margin; adding the bottom safe area on top
        // of it left a band of empty space under short content (e.g. just "Mark complete").
        .ignoresSafeArea(.container, edges: .bottom)
        // Measure the content so short tasks can open at exactly their height.
        .onScrollGeometryChange(for: CGFloat.self) { geo in
            geo.contentSize.height + geo.contentInsets.top
        } action: { _, height in
            let height = height.rounded()
            guard height != fittedHeight else { return }
            fittedHeight = height
            // Follow the content while small, but leave it alone once someone drags it up.
            if detent != .large { detent = smallDetent }
        }
        .confirmationDialog("Mark \(task.title) as not done?", isPresented: $confirmUndo, titleVisibility: .visible) {
            Button("Mark as not done", role: .destructive) {
                Task { await store.undoCompletion(task.id, on: day) }
            }
        }
    }

    /// Who did it, or who's on it, and what you can do about it.
    @ViewBuilder
    private func status(_ task: CareTask, pet: Pet, occurrence: TaskOccurrence?, isFuture: Bool) -> some View {
        let me = store.me?.id
        if let occurrence, let by = occurrence.completedBy {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 10) {
                    Image("check-circle").foregroundStyle(Color.boubaGreen)
                    Text("Done by \(by == me ? "you" : store.person(by)?.displayName ?? "someone")\(occurrence.completedAt.map { " at \($0.timeString)" } ?? "")")
                        .font(.bouba(.subhead, .semibold))
                        .foregroundStyle(Color.onGreenTint)
                    Spacer(minLength: 0)
                }
                if !occurrence.note.isEmpty {
                    Text(occurrence.note)
                        .font(.boubaSecondary(.callout))
                        .foregroundStyle(Color.onGreenTint)
                }
                HStack(spacing: 8) {
                    if by == me {
                        Button(occurrence.note.isEmpty ? "Add a note" : "Edit note") { writingNote = true }
                    }
                    if store.canUndo(occurrence, petID: pet.id) {
                        Button("Mark as not done") { confirmUndo = true }
                    }
                }
                .font(.bouba(.footnote, .semibold))
                .buttonStyle(.glass)
            }
            .padding(14)
            .background(Color.boubaGreen.opacity(0.1), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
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
                            .buttonStyle(.glass)
                        }
                    }
                    .padding(14)
                    .background(Color.fieldFill, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                } else {
                    // Claiming says "I'll do it", so nobody doubles up. Works for days ahead too.
                    Button {
                        Task { await store.claim(task.id, on: day) }
                    } label: {
                        Label("I'll do it", image: "person-plus")
                    }
                    .buttonStyle(CardButtonStyle())
                }
                if !isFuture {
                    PrimaryButton(title: "Mark complete", icon: "check-circle") {
                        Task { await store.complete(task.id, on: day) }
                    }
                }
            }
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
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

// MARK: - Task editor

/// Adds a task to a pet's routine, or edits one. Owners only.
struct TaskEditorSheet: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    private let taskID: TaskID?
    private let petID: PetID
    var onDelete: (() -> Void)? = nil

    @State private var kind: TaskKind
    @State private var title: String
    @State private var instructions: String
    @State private var time: Date
    @State private var confirmDelete = false

    init(task: CareTask?, petID: PetID, onDelete: (() -> Void)? = nil) {
        taskID = task?.id
        self.petID = petID
        self.onDelete = onDelete
        let kind = task?.kind ?? .food
        _kind = State(initialValue: kind == .unknown ? .custom : kind)
        _title = State(initialValue: task?.title ?? TaskKind.food.defaultTitle)
        _instructions = State(initialValue: task?.instructions ?? "")
        _time = State(initialValue: (task?.dueTime ?? TimeOfDay(hour: 9, minute: 0)).date)
    }

    private var isNew: Bool { taskID == nil }
    private var trimmedTitle: String { title.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        NavigationStack {
            SheetForm {
                FormCard("What kind of task?") {
                    // Rows of five with the outer icons on the card's edges, so the side inset
                    // matches the 14pt above and below (grid columns centered them further in).
                    VStack(spacing: 14) {
                        ForEach(Array(stride(from: 0, to: TaskKind.choices.count, by: 5)), id: \.self) { start in
                            HStack(spacing: 0) {
                                ForEach(Array(TaskKind.choices[start..<min(start + 5, TaskKind.choices.count)].enumerated()), id: \.element) { offset, choice in
                                    if offset > 0 { Spacer(minLength: 4) }
                                    kindButton(choice)
                                }
                            }
                        }
                    }
                    .padding(14)
                    .boubaFeedback(.boubaSelect, trigger: kind)
                }

                FormGroup("") {
                    TextField("Walk, Breakfast…", text: $title).labeledField("Name")
                }

                FormCard("Time") {
                    DatePicker("Daily at", selection: $time, displayedComponents: .hourAndMinute)
                        .formRow()
                }

                FormGroup("Instructions") {
                    TextField("How should this be done?", text: $instructions, axis: .vertical)
                        .lineLimit(3...8)
                        .fieldStyle()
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
                        .foregroundStyle(.red)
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

    private func kindButton(_ choice: TaskKind) -> some View {
        Button {
            if title.isEmpty || title == kind.defaultTitle {
                title = choice.defaultTitle
            }
            kind = choice
        } label: {
            VStack(spacing: 6) {
                IconTile(kind: choice, size: 44)
                    .opacity(kind == choice ? 1 : 0.35)
                    // The selected type gets a small black check, ringed in white
                    // so it stands off the colored tile.
                    .overlay(alignment: .bottomTrailing) {
                        if kind == choice {
                            Image("check-circle")
                                .font(.system(size: 13))
                                .foregroundStyle(Color.ink)
                                .padding(1.5)
                                .background(Color(.systemBackground), in: Circle())
                                .offset(x: 5, y: 5)
                                .instantSelection()
                        }
                    }
                    .scaleEffect(kind == choice ? 1.08 : 1)
                Text(choice.label)
                    .font(.bouba(.caption))
                    .foregroundStyle(kind == choice ? Color.primary : Color.secondary)
                    .lineLimit(1)
                    .fixedSize()
            }
            // Every item is the icon's width, so the two rows line up in columns.
            .frame(width: 44)
        }
        .buttonStyle(InstantSelectStyle())
    }

    private func save() {
        let task = Backend.NewTask(kind: kind, title: trimmedTitle,
                                   instructions: instructions.trimmingCharacters(in: .whitespacesAndNewlines),
                                   dueTime: TimeOfDay(time))
        if let taskID {
            Task { await store.updateTask(taskID, task) }
        } else {
            Task { await store.addTask(to: petID, task) }
        }
        dismiss()
    }
}

// MARK: - Note on a completion

/// A note on something you completed, like "Ate it all" or "Pulled a lot today".
struct CompletionNoteSheet: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let taskID: TaskID
    let day: LocalDate

    @State private var note = ""
    @State private var loaded = false
    @FocusState private var focused: Bool

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 10) {
                Text("How did it go?").font(.bouba(.body, .semibold))
                TextField("Anything worth sharing?", text: $note, axis: .vertical).font(.alloInput)
                    .lineLimit(3...8)
                    .focused($focused)
                    .fieldStyle()
                Spacer()
            }
            .padding(20)
            .navigationTitle(store.task(taskID)?.title ?? "Note")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", icon: "cross") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", icon: "check") {
                        Task { await store.setNote(note, on: taskID, day: day) }
                        dismiss()
                    }
                    .tint(Color.boubaOrange)
                }
            }
            .onAppear {
                guard !loaded else { return }
                note = store.occurrence(taskID, on: day)?.note ?? ""
                loaded = true
                focused = true
            }
        }
        .presentationDetents([.medium])
    }
}
