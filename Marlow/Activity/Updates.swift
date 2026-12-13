import SwiftUI

// MARK: - Posting an update

extension PetUpdate {
    static let moods = ["Happy", "Sleepy", "Ate well", "Playful", "Missing you", "Seems off"]

    static func moodSymbol(_ mood: String) -> String {
        switch mood {
        case "Happy": return "smiley"
        case "Sleepy": return "moon-zz"
        case "Ate well": return "bowl"
        case "Playful": return "ball"
        case "Missing you": return "heart"
        case "Seems off": return "thermometer"
        default: return "sparkles"
        }
    }
}

/// Photos, a mood and a note for everyone else on the pet's team.
struct PostUpdateSheet: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var photos: [Photo] = []
    @State private var text = ""
    @State private var mood: String?
    @State private var posting = false
    @State private var error: String?

    private var trimmed: String { text.trimmingCharacters(in: .whitespacesAndNewlines) }

    /// What the owner asked of a sitter, such as "Brian would like photos once a day."
    private var photoRequest: String? {
        let pet = store.pet
        guard !store.isOwner, let often = store.relation(store.me?.id, on: pet.id)?.photoFrequency.request else { return nil }
        return "\(store.ownerName(of: pet.id) ?? "The owner") would like photos \(often)."
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    if let photoRequest {
                        Text(photoRequest)
                            .font(.marlowSecondary(.callout))
                            .foregroundStyle(Color.textSecondary)
                    }

                    EditablePhotoGrid(photos: $photos, maxCount: 6, emptyTitle: "Add photos of \(store.pet.name)")

                    VStack(alignment: .leading, spacing: 10) {
                        Text("How's \(store.pet.name) doing?").font(.marlow(.body, .semibold))
                        FlowLayout {
                            ForEach(PetUpdate.moods, id: \.self) { m in
                                Chip(label: m, symbol: PetUpdate.moodSymbol(m), isSelected: mood == m) { mood = mood == m ? nil : m }
                            }
                        }
                    }

                    TextField("Write a quick note…", text: $text, axis: .vertical)
                        .lineLimit(3...6)
                        .fieldStyle()

                    if let error {
                        Text(error)
                            .font(.marlow(.footnote))
                            .foregroundStyle(Color.dangerText)
                    }
                }
                .padding(20)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .navigationTitle("New update")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", icon: "cross") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    if posting {
                        ProgressView()
                    } else {
                        Button("Post", icon: "paper-plane", action: post)
                            .disabled(photos.isEmpty && trimmed.isEmpty && mood == nil)
                            .tint(Color.marlowOrange)
                    }
                }
            }
        }
    }

    private func post() {
        posting = true
        error = nil
        Task {
            do {
                try await store.postUpdate(on: store.pet.id, text: text, mood: mood ?? "", photos: photos)
                store.updateSentToast += 1
                dismiss()
            } catch {
                self.error = error.localizedDescription
            }
            posting = false
        }
    }
}

// MARK: - Notifications

/// One line in the notifications sheet: a task someone completed, or an update.
struct AppNotification: Identifiable {
    let id: String
    let date: Date
    let symbol: String
    let color: Color
    let title: String
    let body: String
    let actor: Person?
    /// Your own updates are listed too, but never as new.
    let isMine: Bool
    var mood = ""
    var photos: [Photo] = []
    var update: PetUpdate? = nil

    init(completionOf task: CareTask, _ occurrence: TaskOccurrence, at date: Date, by person: Person?) {
        id = "\(occurrence.taskID)-\(occurrence.day)"
        self.date = date
        symbol = task.kind.symbol
        color = task.kind.color
        title = "\(person?.displayName ?? "Someone") did \(task.title)"
        body = [occurrence.answer, occurrence.note].filter { !$0.isEmpty }.joined(separator: " · ")
        actor = person
        isMine = false
        photos = occurrence.photoPaths.map(Photo.init(path:))
    }

    init(_ update: PetUpdate, by person: Person?, isMine: Bool) {
        id = update.id.description
        date = update.createdAt
        let name = isMine ? "You" : person?.displayName ?? "Someone"
        switch update.kind {
        case .arrived: (symbol, title) = ("door-open", "\(name) arrived")
        case .left: (symbol, title) = ("door-closed", "\(name) left")
        case .post, .unknown: (symbol, title) = ("paper-plane", "\(name) posted an update")
        }
        color = .pink
        body = update.text
        actor = person
        self.isMine = isMine
        mood = update.mood
        photos = update.photoPaths.map(Photo.init(path:))
        self.update = update
    }
}

struct NotificationsSheet: View {
    @Environment(AppStore.self) private var store
    @AppStorage(ColorIcons.key) private var colorIcons = ColorIcons.defaultOn
    @Environment(\.dismiss) private var dismiss
    @State private var lightbox: LightboxItem?
    /// When the sheet opened, so the dots stay while it's open and clear once it's closed.
    @State private var seenBefore = Date.distantPast
    /// The title's point size as Dynamic Type scales it, to find the middle of its first line.
    @ScaledMetric(relativeTo: .callout) private var titleSize: CGFloat = 16

    var body: some View {
        let notifications = store.notifications
        NavigationStack {
            Group {
                if notifications.isEmpty {
                    // Built by hand: ContentUnavailableView restyles its icon and drops the badge.
                    VStack(spacing: 16) {
                        // A bell with a green check in its bottom right corner, cut out of the
                        // bell by a ring in the sheet's color.
                        Image("bell")
                            .font(.system(size: 52))
                            .foregroundStyle(Color.textTertiary)
                            .overlay(alignment: .bottomTrailing) {
                                Image("check-circle")
                                    .font(.system(size: 22))
                                    .foregroundStyle(Color.marlowGreen)
                                    .padding(3)
                                    .background(Color.surface, in: Circle())
                                    .offset(x: 8, y: 5)
                            }
                            .accessibilityHidden(true)
                        Text("You're all caught up")
                            .font(.marlow(.title3, .semibold))
                            .multilineTextAlignment(.center)
                    }
                    .padding(.horizontal, 32)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List(notifications) { n in
                        row(n, isNew: !n.isMine && n.date > seenBefore)
                            .padding(.vertical, 2)
                            .listRowSeparator(n.id == notifications.first?.id ? .hidden : .automatic, edges: .top)
                            .listRowSeparator(n.id == notifications.last?.id ? .hidden : .automatic, edges: .bottom)
                            .swipeActions {
                                if let update = n.update, n.isMine || store.isOwner {
                                    Button("Delete", role: .destructive) {
                                        Task { await store.deleteUpdate(update) }
                                    }
                                }
                            }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Updates")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", icon: "cross") { dismiss() }
                }
            }
            .photoLightbox($lightbox)
            .onAppear { seenBefore = store.notificationsSeenAt(on: store.pet.id) }
            .onDisappear {
                guard store.hasUnreadNotifications else { return }
                let pet = store.pet.id
                Task { await store.markNotificationsSeen(on: pet) }
            }
        }
        .presentationDetents([.large])
    }

    /// A large action icon with the person's avatar badged on its bottom right; the text sits beside it.
    /// The bubble's middle lines up with the middle of the title's first line, and so does the new dot.
    private func row(_ n: AppNotification, isNew: Bool) -> some View {
        HStack(alignment: .titleLine, spacing: 12) {
            Group {
                if colorIcons {
                    ColorIcon(name: n.symbol, fallback: n.color)
                        .frame(width: 28, height: 28)
                        .frame(width: 46, height: 46)
                        .background(Color.fieldFill, in: Circle())
                } else {
                    Image(n.symbol)
                        .font(.system(size: 19, weight: .semibold))
                        .foregroundStyle(n.color)
                        .frame(width: 46, height: 46)
                        .background(n.color.opacity(0.14), in: Circle())
                }
            }
            .overlay(alignment: .bottomTrailing) {
                if let actor = n.actor {
                    // Cut out of the bubble by a ring in the sheet's color.
                    InitialsAvatar(person: actor, size: 22)
                        .padding(2)
                        .background(Color.surface, in: Circle())
                        .offset(x: 5, y: 4)
                }
            }
            .padding(.trailing, 4)
            .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .titleLine, spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(Text(n.title).font(.marlow(.callout, .semibold))) \(Text(n.date.shortAgo).font(.marlowSecondary(.callout)).foregroundStyle(Color.textTertiary))")
                            .accessibilityLabel("\(isNew ? "New, " : "")\(n.title), \(n.date.relativeDay) at \(n.date.timeString)")
                            // Half the cap height above the first baseline: the line's visual middle.
                            .alignmentGuide(.titleLine) { $0[.firstTextBaseline] - titleSize * 0.36 }
                        if !n.body.isEmpty {
                            Text(n.body).font(.marlowSecondary(.callout)).foregroundStyle(Color.textSecondary)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    if isNew {
                        Circle()
                            .fill(Color.marlowOrange)
                            .frame(width: 8, height: 8)
                            .accessibilityHidden(true)
                    }
                }
                if !n.mood.isEmpty {
                    Tag(text: n.mood, color: .ink, symbol: PetUpdate.moodSymbol(n.mood), fillOpacity: 0.06)
                        .accessibilityLabel("Mood: \(n.mood)")
                }
                if !n.photos.isEmpty {
                    ScrollView(.horizontal) {
                        HStack(spacing: 6) {
                            ForEach(Array(n.photos.enumerated()), id: \.element.id) { i, photo in
                                Button { lightbox = LightboxItem(photos: n.photos, index: i) } label: {
                                    PhotoView(photo: photo)
                                        .frame(width: 96, height: 96)
                                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                }
                                .buttonStyle(PressableStyle())
                                .accessibilityLabel("Photo \(i + 1) of \(n.photos.count)")
                            }
                        }
                    }
                    .scrollIndicators(.hidden)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

private extension VerticalAlignment {
    /// The middle of a notification title's first line.
    enum TitleLine: AlignmentID {
        static func defaultValue(in d: ViewDimensions) -> CGFloat { d[VerticalAlignment.center] }
    }
    static let titleLine = VerticalAlignment(TitleLine.self)
}
