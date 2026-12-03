import SwiftUI
import PhotosUI

// MARK: - Task detail

extension View {
    /// Presents `TaskDetailSheet` for `task`, opened at exactly the height of its content.
    func taskDetailSheet(_ task: Binding<CareTask?>) -> some View {
        modifier(TaskDetailPresenter(task: task))
    }
}

/// A sheet only honors the detents it has when it first presents; changing them afterwards
/// (as the content measures itself) is ignored and it stays at medium. So this lays out an
/// invisible copy of the content first, then presents the sheet already sized to it.
private struct TaskDetailPresenter: ViewModifier {
    @Environment(AppStore.self) private var store
    @Binding var task: CareTask?
    @State private var measuring = false
    @State private var shown: CareTask?
    @State private var contentHeight: CGFloat?

    func body(content: Content) -> some View {
        content
            .background(alignment: .top) {
                if measuring, let task, let live = store.task(task.id) {
                    TaskDetailBody(task: live)
                        .padding(.horizontal, TaskDetailSheet.sideInset)
                        .fixedSize(horizontal: false, vertical: true)
                        .hidden()
                        .allowsHitTesting(false)
                        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height in
                            guard measuring else { return }
                            measuring = false
                            contentHeight = height
                            shown = task
                        }
                }
            }
            .onChange(of: task?.id) { _, id in measuring = id != nil && shown == nil }
            .sheet(item: $shown, onDismiss: { task = nil }) { task in
                TaskDetailSheet(taskID: task.id, contentHeight: contentHeight).solidSheet()
            }
    }
}

struct TaskDetailSheet: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let taskID: UUID
    /// The content's height, measured before presenting, so short tasks open hugging it.
    var contentHeight: CGFloat? = nil

    @State private var editing: CareTask?
    @State private var detailsFor: CompletionToast?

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
                        TaskDetailBody(task: task) { detailsFor = $0 }
                    }
                    // The content's own 20pt bottom padding is the margin, so skip the bottom safe area.
                    .ignoresSafeArea(.container, edges: .bottom)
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
                if store.isOwner, let task = store.task(taskID) {
                    ToolbarItem(placement: .primaryAction) {
                        Button { editing = task } label: { Text("Edit").font(.bouba(.body, .medium)) }
                    }
                }
            }
            .sheet(item: $editing) { task in
                TaskEditorSheet(task: task, isNew: false, onDelete: { dismiss() })
                .solidSheet()
            }
            .sheet(item: $detailsFor) { info in
                CompletionDetailsSheet(taskID: info.taskID, completionID: info.completionID)
                .solidSheet()
            }
        }
        .presentationDetents([smallDetent, .large])
        .presentationDragIndicator(.visible)
    }

    /// Opens small: hugging short content, or at half height when there's more, then drags up to full.
    private var smallDetent: PresentationDetent {
        guard let contentHeight else { return .medium }
        let fitted = (contentHeight + Self.chromeHeight).rounded()
        let screen = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.screen.bounds.height }.first ?? 874
        return fitted < screen / 2 ? .height(fitted) : .medium
    }
}

/// The detail sheet's content, also laid out invisibly beforehand to size the sheet.
private struct TaskDetailBody: View {
    @Environment(AppStore.self) private var store
    let task: CareTask
    var onDetails: (CompletionToast) -> Void = { _ in }
    @State private var lightbox: LightboxItem?

    var body: some View {
        let today = store.selectedDate
        let done = task.completion(on: today)
        let isFuture = today.startOfDay > Date().startOfDay

        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 12) {
                IconTile(kind: task.kind, size: 50)
                // The schedule is the headline; timing is a quieter note under it, in orange
                // (plus its own icon and words) only when it has to happen on time.
                VStack(alignment: .leading, spacing: 2) {
                    Text("Daily at \(task.timeString)")
                        .font(.bouba(.body, .semibold))
                    HStack(spacing: 4) {
                        Image(task.isTimeSensitive ? "clock-alert" : "clock")
                        Text(task.isTimeSensitive ? "Time sensitive" : "Flexible timing")
                    }
                    .font(.boubaSecondary(.subhead))
                    .foregroundStyle(task.isTimeSensitive ? Color.boubaOrangeText : Color.textSecondary)
                    .accessibilityElement(children: .combine)
                }
            }

            if !task.amount.isEmpty || !task.instructions.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    if !task.amount.isEmpty {
                        KeyValueRow(symbol: "weight", label: "Amount", value: task.amount)
                    }
                    if !task.instructions.isEmpty {
                        KeyValueRow(symbol: "quote", label: "How to", value: task.instructions)
                    }
                }
                .staticCard()
            }

            if !task.photos.isEmpty {
                ScrollView(.horizontal) {
                    HStack(spacing: 8) {
                        ForEach(Array(task.photos.enumerated()), id: \.element.id) { i, photo in
                            Button {
                                lightbox = LightboxItem(photos: task.photos, index: i)
                            } label: {
                                PhotoView(photo: photo)
                                    .frame(width: 110, height: 110)
                                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                            }
                            .buttonStyle(PressableStyle())
                            .accessibilityLabel("Photo \(i + 1) of \(task.photos.count)")
                        }
                    }
                }
                .scrollIndicators(.hidden)
                .scrollClipDisabled()
                .photoLightbox($lightbox)
            }

            if let done {
                HStack(spacing: 10) {
                    Image("check-circle").foregroundStyle(Color.boubaGreen)
                    Text("Done by \(done.by) at \(done.date.timeString)")
                        .font(.bouba(.subhead, .semibold))
                        .foregroundStyle(Color.onGreenTint)
                    Spacer()
                    Button("Add details") {
                        onDetails(CompletionToast(taskID: task.id, completionID: done.id, title: task.title))
                    }
                    .font(.bouba(.footnote, .semibold))
                    .buttonStyle(.glass)
                }
                .padding(14)
                .background(Color.boubaGreen.opacity(0.1), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            } else if !isFuture {
                PrimaryButton(title: "Mark complete", icon: "check-circle") {
                    withAnimation {
                        if let id = store.complete(task.id) {
                            onDetails(CompletionToast(taskID: task.id, completionID: id, title: task.title))
                        }
                    }
                }
            }

            let history = task.completions.filter { $0.date <= Date() }.sorted { $0.date > $1.date }.prefix(8)
            if !history.isEmpty {
                Text("Recent").font(.bouba(.title3)).padding(.top, 4)
                // Laid out like the notifications list: plain rows split by hairlines, no card.
                VStack(spacing: 0) {
                    ForEach(Array(history)) { c in
                        if c.id != history.first?.id { Hairline() }
                        CompletionRow(completion: c)
                            .padding(.vertical, 12)
                    }
                }
                .padding(.top, -8)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct CompletionRow: View {
    let completion: Completion
    @Environment(AppStore.self) private var store

    /// The option picked and any note, as the row's secondary line.
    private var detail: String? {
        let parts = [completion.option, completion.note.isEmpty ? nil : completion.note].compactMap { $0 }
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }

    var body: some View {
        // Styled like a notification row, minus the action circle, with the text beside the avatar.
        HStack(alignment: .top, spacing: 12) {
            InitialsAvatar(name: completion.by, color: completion.by == store.ownerName ? .boubaOrange : .purple, size: 36)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text("\(Text(completion.by).font(.bouba(.callout, .semibold))) \(Text(completion.date.shortAgo).font(.boubaSecondary(.callout)).foregroundStyle(Color.textTertiary))")
                    .accessibilityLabel("\(completion.by), \(completion.date.relativeDay) at \(completion.date.timeString)")
                // Always two lines, so rows without an option or note don't leave a gap beside the avatar.
                Text(detail ?? "No details").font(.boubaSecondary(.callout)).foregroundStyle(Color.textSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if let photo = completion.photo {
                PhotoView(photo: photo)
                    .frame(width: 52, height: 52)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
        }
    }
}

// MARK: - Task editor

struct TaskEditorSheet: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var task: CareTask
    @State private var time: Date
    @State private var confirmDelete = false
    let isNew: Bool
    var onDelete: (() -> Void)? = nil

    init(task: CareTask, isNew: Bool, onDelete: (() -> Void)? = nil) {
        _task = State(initialValue: task)
        _time = State(initialValue: Date().at(hour: task.hour, minute: task.minute))
        self.isNew = isNew
        self.onDelete = onDelete
    }

    var body: some View {
        NavigationStack {
            SheetForm {
                FormCard("What kind of task?") {
                    // Rows of five with the outer icons on the card's edges, so the side inset
                    // matches the 14pt above and below (grid columns centered them further in).
                    VStack(spacing: 14) {
                        ForEach(Array(stride(from: 0, to: TaskKind.allCases.count, by: 5)), id: \.self) { start in
                            HStack(spacing: 0) {
                                ForEach(Array(TaskKind.allCases[start..<min(start + 5, TaskKind.allCases.count)].enumerated()), id: \.element) { offset, kind in
                                    if offset > 0 { Spacer(minLength: 4) }
                                    Button {
                                        if task.title.isEmpty || task.title == task.kind.defaultTitle {
                                            task.title = kind.defaultTitle
                                        }
                                        task.kind = kind
                                    } label: {
                                        VStack(spacing: 6) {
                                            IconTile(kind: kind, size: 44)
                                                .opacity(task.kind == kind ? 1 : 0.35)
                                                // The selected type gets a small black check, ringed in white
                                                // so it stands off the colored tile.
                                                .overlay(alignment: .bottomTrailing) {
                                                    if task.kind == kind {
                                                        Image("check-circle")
                                                            .font(.system(size: 13))
                                                            .foregroundStyle(Color.ink)
                                                            .padding(1.5)
                                                            .background(Color(.systemBackground), in: Circle())
                                                            .offset(x: 5, y: 5)
                                                            .instantSelection()
                                                    }
                                                }
                                                .scaleEffect(task.kind == kind ? 1.08 : 1)
                                            Text(kind.label)
                                                .font(.bouba(.caption))
                                                .foregroundStyle(task.kind == kind ? Color.primary : Color.secondary)
                                                .lineLimit(1)
                                                .fixedSize()
                                        }
                                        // Every item is the icon's width, so the two rows line up in columns.
                                        .frame(width: 44)
                                    }
                                    .buttonStyle(InstantSelectStyle())
                                }
                            }
                        }
                    }
                    .padding(14)
                    .boubaFeedback(.boubaSelect, trigger: task.kind)
                }

                FormGroup("") {
                    TextField("Walk, Breakfast…", text: $task.title).labeledField("Name")
                    TextField("1 cup, 30 min…", text: $task.amount).labeledField("Amount")
                }

                FormCard("Time controls") {
                        DatePicker("Time", selection: $time, displayedComponents: .hourAndMinute)
                            .formRow()
                        FormDivider()
                        Toggle(isOn: $task.isTimeSensitive) {
                            Label("Time sensitive", image: "clock-alert")
                        }
                        .tint(Color.toggleTint)
                        .formRow()
                }

                FormGroup("Instructions") {
                    TextField("How should this be done?", text: $task.instructions, axis: .vertical)
                        .lineLimit(3...8)
                        .fieldStyle()
                }

                FormGroup("Photos") {
                    EditablePhotoGrid(photos: $task.photos, maxCount: 6, emptyTitle: "Add photos", emptyHeight: 140)
                }

                if !isNew {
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
                        .confirmationDialog("Delete \u{201C}\(task.title)\u{201D}?", isPresented: $confirmDelete, titleVisibility: .visible) {
                            Button("Delete task", role: .destructive) {
                                store.deleteTask(task.id)
                                dismiss()
                                onDelete?()
                            }
                            Button("Cancel", role: .cancel) {}
                        } message: {
                            Text("Its history will be removed too. This can\u{2019}t be undone.")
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
                    Button("Save", icon: "check") {
                        let comps = Calendar.current.dateComponents([.hour, .minute], from: time)
                        task.hour = comps.hour ?? task.hour
                        task.minute = comps.minute ?? task.minute
                        store.saveTask(task)
                        dismiss()
                    }
                    .disabled(task.title.trimmingCharacters(in: .whitespaces).isEmpty)
                    // A sheet's primary action is brand orange, like PrimaryButton.
                    .tint(Color.boubaOrange)
                }
            }
        }
    }
}

// MARK: - Add photo / note to a completion

struct CompletionDetailsSheet: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let taskID: UUID
    let completionID: UUID

    @State private var option: String?
    @State private var note = ""
    @State private var pickerItem: PhotosPickerItem?
    @State private var image: UIImage?
    @State private var loaded = false

    var body: some View {
        let task = store.task(taskID)

        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    if let task, !task.kind.quickOptions.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("How did it go?").font(.bouba(.body, .semibold))
                            FlowLayout {
                                ForEach(task.kind.quickOptions, id: \.self) { o in
                                    Chip(label: o, isSelected: option == o) {
                                        option = option == o ? nil : o
                                    }
                                }
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Photo").font(.bouba(.body, .semibold))
                        PhotosPicker(selection: $pickerItem, matching: .images) {
                            if let image {
                                // A fixed frame the photo fills, so a wide photo can't widen the layout.
                                Color.clear
                                    .frame(height: 220)
                                    .frame(maxWidth: .infinity)
                                    .overlay { Image(uiImage: image).resizable().scaledToFill() }
                                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                            } else {
                                VStack(spacing: 8) {
                                    Image("camera").font(.system(size: 28))
                                    Text("Add a photo").font(.bouba(.subhead, .semibold))
                                }
                                .foregroundStyle(Color.textSecondary)
                                .frame(maxWidth: .infinity)
                                .frame(height: 140)
                                .contentShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                                .overlay {
                                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                                        .strokeBorder(Color(.systemGray3),
                                                      style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [10, 8]))
                                }
                            }
                        }
                        .buttonStyle(PressableStyle())
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Note").font(.bouba(.body, .semibold))
                        TextField("Anything worth sharing?", text: $note, axis: .vertical).font(.alloInput)
                            .lineLimit(2...5)
                            .fieldStyle()
                    }
                }
                .padding(20)
            }
            .navigationTitle(task?.title ?? "Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", icon: "cross") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", icon: "check") {
                        store.modifyCompletion(taskID: taskID, completionID: completionID) { c in
                            c.option = option
                            c.note = note
                            if let image { c.photo = Photo(image: image) }
                        }
                        dismiss()
                    }
                    .tint(Color.boubaOrange)
                }
            }
            .onChange(of: pickerItem) { _, item in
                guard let item else { return }
                Task {
                    if let data = try? await item.loadTransferable(type: Data.self),
                       let ui = UIImage(data: data) {
                        image = ui
                    }
                }
            }
            .onAppear {
                guard !loaded, let c = task?.completions.first(where: { $0.id == completionID }) else { return }
                option = c.option
                note = c.note
                image = c.photo?.image
                loaded = true
            }
        }
    }
}
