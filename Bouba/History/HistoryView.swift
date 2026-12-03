import SwiftUI
import PhotosUI

enum HistoryItem: Identifiable {
    case completion(CareTask, Completion)
    case update(PetUpdate)

    var id: UUID {
        switch self {
        case .completion(_, let c): return c.id
        case .update(let u): return u.id
        }
    }

    var date: Date {
        switch self {
        case .completion(_, let c): return c.date
        case .update(let u): return u.date
        }
    }

    var hasPhoto: Bool {
        switch self {
        case .completion(_, let c): return c.photo != nil
        case .update(let u): return !u.photos.isEmpty
        }
    }
}

enum HistoryFilter: String, CaseIterable, Identifiable {
    case all, photos, tasks, visits
    var id: String { rawValue }
    var label: String {
        switch self {
        case .all: return "All"
        case .photos: return "Photos"
        case .tasks: return "Tasks"
        case .visits: return "Visits"
        }
    }
}

private struct DayGroup: Identifiable {
    let day: Date
    let items: [HistoryItem]
    var id: Date { day }
}

/// A timeline of everything that happened: completed tasks, photo updates, visits.
/// Answers the owner's "is my pet OK?" at a glance.
struct HistoryView: View {
    @Environment(AppStore.self) private var store
    @State private var filter: HistoryFilter = .all
    @State private var showPost = false

    private var groups: [DayGroup] {
        let pet = store.pet
        var items: [HistoryItem] = []
        for task in pet.tasks {
            for c in task.completions where c.date <= Date() {
                items.append(.completion(task, c))
            }
        }
        items += pet.updates.map { HistoryItem.update($0) }

        items = items.filter { item in
            switch filter {
            case .all: return true
            case .photos: return item.hasPhoto
            case .tasks:
                if case .completion = item { return true }
                return false
            case .visits:
                if case .update(let u) = item { return u.kind != .post }
                return false
            }
        }

        let byDay = Dictionary(grouping: items) { $0.date.startOfDay }
        return byDay.keys.sorted(by: >).map { day in
            DayGroup(day: day, items: (byDay[day] ?? []).sorted { $0.date > $1.date })
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 12) {
                    SegmentedPicker(selection: $filter, options: HistoryFilter.allCases.map { ($0.label, $0) })
                    .padding(.bottom, 4)

                    if groups.isEmpty {
                        ContentUnavailableView("Nothing here yet", image: "clock",
                                               description: Text("Completed tasks and photo updates will show up here."))
                            .padding(.top, 40)
                    }

                    ForEach(groups) { group in
                        Text(group.day.relativeDay)
                            .font(.bouba(.title2))
                            .padding(.top, 12)
                        ForEach(group.items) { item in
                            switch item {
                            case .completion(let task, let c):
                                HistoryCompletionRow(task: task, completion: c)
                            case .update(let u):
                                if u.kind == .post {
                                    UpdateCard(update: u)
                                } else {
                                    VisitRow(update: u)
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
            .navigationTitle("History")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Post update", icon: "camera-line") { showPost = true }
                }
            }
            .sheet(isPresented: $showPost) { PostUpdateSheet().solidSheet() }
        }
    }
}

private struct HistoryCompletionRow: View {
    let task: CareTask
    let completion: Completion
    @State private var lightbox: LightboxItem?

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            IconTile(kind: task.kind, size: 40)
            VStack(alignment: .leading, spacing: 4) {
                Text("\(Text(completion.by).font(.bouba(.callout, .semibold))) completed \(Text(task.title).font(.bouba(.callout, .semibold)))")
                    .font(.bouba(.callout))
                HStack(spacing: 6) {
                    Text(completion.date.timeString)
                    if let option = completion.option {
                        Text("·")
                        Text(option)
                    }
                }
                .font(.boubaSecondary(.callout))
                .foregroundStyle(Color.textSecondary)
                if !completion.note.isEmpty {
                    Text(completion.note).font(.bouba(.subhead))
                }
                if let photo = completion.photo {
                    Button {
                        lightbox = LightboxItem(photos: [photo], index: 0)
                    } label: {
                        PhotoView(photo: photo)
                            .frame(height: 180)
                            .frame(maxWidth: .infinity)
                            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    }
                    .buttonStyle(PressableStyle())
                    .accessibilityLabel("Photo")
                    .padding(.top, 4)
                    .photoLightbox($lightbox)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 4)
    }
}

private struct VisitRow: View {
    let update: PetUpdate

    var body: some View {
        HStack(spacing: 12) {
            Image(update.kind == .arrived ? "door-open" : "door-closed")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 40, height: 40)
                .background(Color.blue, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            Text("\(Text(update.by).font(.bouba(.callout, .semibold))) \(update.kind == .arrived ? "arrived" : "left")")
                .font(.bouba(.callout))
            Spacer()
            Text(update.date.timeString).font(.boubaSecondary(.callout)).foregroundStyle(Color.textSecondary)
        }
        .padding(.vertical, 4)
    }
}

struct UpdateCard: View {
    let update: PetUpdate
    @State private var lightbox: LightboxItem?
    private let grid = [GridItem(.flexible(), spacing: 6), GridItem(.flexible(), spacing: 6)]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                InitialsAvatar(name: update.by, color: .purple, size: 36)
                VStack(alignment: .leading, spacing: 1) {
                    Text(update.by).font(.bouba(.callout, .semibold))
                    Text(update.date.timeString).font(.boubaSecondary(.subhead)).foregroundStyle(Color.textSecondary)
                }
                Spacer()
                if let mood = update.mood {
                    Tag(text: mood, color: .ink, symbol: PetUpdate.moodSymbol(mood))
                }
            }

            if update.photos.count == 1, let photo = update.photos.first {
                photoButton(photo, index: 0) {
                    PhotoView(photo: photo)
                        .frame(height: 240)
                        .frame(maxWidth: .infinity)
                        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                }
            } else if update.photos.count > 1 {
                LazyVGrid(columns: grid, spacing: 6) {
                    ForEach(Array(update.photos.enumerated()), id: \.element.id) { i, photo in
                        photoButton(photo, index: i) {
                            PhotoView(photo: photo)
                                .frame(height: 160)
                                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        }
                    }
                }
            }

            if !update.text.isEmpty {
                Text(update.text).font(.bouba(.callout))
            }
        }
        .staticCard()
        .photoLightbox($lightbox)
    }

    private func photoButton<L: View>(_ photo: Photo, index: Int, @ViewBuilder label: () -> L) -> some View {
        Button {
            lightbox = LightboxItem(photos: update.photos, index: index)
        } label: { label() }
        .buttonStyle(PressableStyle())
        .accessibilityLabel("Photo \(index + 1) of \(update.photos.count)")
    }
}

// MARK: - Post an update

struct PostUpdateSheet: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var photos: [Photo] = []
    @State private var text = ""
    @State private var mood: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    EditablePhotoGrid(photos: $photos, maxCount: 6, emptyTitle: "Add photos of \(store.pet.name)")

                    VStack(alignment: .leading, spacing: 10) {
                        Text("How's \(store.pet.name) doing?").font(.bouba(.body, .semibold))
                        FlowLayout {
                            ForEach(PetUpdate.moods, id: \.self) { m in
                                Chip(label: m, symbol: PetUpdate.moodSymbol(m), isSelected: mood == m) { mood = mood == m ? nil : m }
                            }
                        }
                    }

                    TextField("Write a quick note…", text: $text, axis: .vertical)
                        .lineLimit(3...6)
                        .fieldStyle()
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
                    Button("Post", icon: "paper-plane") {
                        store.post(PetUpdate(date: Date(), by: store.currentUserName, text: text, mood: mood,
                                             photos: photos))
                        dismiss()
                    }
                    .disabled(photos.isEmpty && text.isEmpty && mood == nil)
                    .tint(Color.boubaOrange)
                }
            }
        }
    }
}
