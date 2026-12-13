import SwiftUI
import WidgetKit
import PetCareCore

/// Today's tasks still to do, soonest first, each with a box that completes it.
struct UpcomingTasksWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "UpcomingTasks", provider: UpcomingTasksProvider()) { entry in
            UpcomingTasksView(entry: entry)
                .containerBackground(Color.cardFill, for: .widget)
        }
        .configurationDisplayName("Upcoming tasks")
        .description("What's left today, and a tap to mark it done.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
        // The header runs to the edges; the view pads everything else itself.
        .contentMarginsDisabled()
    }
}

/// The app's hairline (Shared/Components.swift's Hairline, which the widget target doesn't build):
/// one device pixel, black at 10% in light and white at 14% in dark.
private struct WidgetHairline: View {
    @Environment(\.displayScale) private var scale
    @Environment(\.colorScheme) private var colorScheme
    var body: some View {
        Rectangle()
            .fill(colorScheme == .dark ? Color.white.opacity(0.14) : Color.black.opacity(0.1))
            .frame(height: 1 / max(scale, 1))
    }
}

struct UpcomingTasksView: View {
    let entry: UpcomingTasksEntry
    @Environment(\.widgetFamily) private var family

    private var tasks: UpcomingTasks { entry.tasks }

    private var rowCount: Int { family == .systemLarge ? 5 : 2 }

    var body: some View {
        VStack(spacing: 0) {
            header
            content
                .padding(.horizontal, 16)
                .padding(.vertical, family == .systemSmall ? 10 : 12)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    /// The brand row: the dog and the name in brand orange on the widget's card fill, a hairline under it.
    private var header: some View {
        HStack(spacing: 6) {
            Image("dog-fill")
                .font(.system(size: 18))
            Text("Marlow")
                // Black, like the wordmark on the website's nav.
                .font(.marlow(.callout, .black))
            Spacer(minLength: 4)
            if tasks.state == .ready, tasks.totalCount > 0 {
                // Today's progress across every pet: done out of the whole routine.
                Text("\(tasks.doneCount)/\(tasks.totalCount)")
                    .font(.marlow(.footnote, .semibold))
                    .monospacedDigit()
                    // The done count rolls up as the box fills.
                    .contentTransition(.numericText(value: Double(tasks.doneCount)))
                    .animation(.marlowMove, value: tasks.doneCount)
                    .foregroundStyle(Color.textSecondary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color.fieldFill, in: Capsule())
                    .accessibilityLabel("\(tasks.doneCount) of \(tasks.totalCount) done today")
            }
        }
        // The logo in brand orange; the pill sets its own gray.
        .foregroundStyle(Color.marlowOrange)
        // The dog's drawing starts 2px (at 3x) inside its symbol box; pulled in so its edge lines up
        // with the task icon tiles below, which sit at 16.
        .padding(.leading, 16 - 2.0 / 3)
        // The pill ends where the checkboxes do: 16 of padding plus the 5 between each box and its tap area.
        .padding(.trailing, 16 + 5)
        .frame(height: family == .systemSmall ? 36 : 40)
        .overlay(alignment: .bottom) { WidgetHairline() }
    }

    @ViewBuilder private var content: some View {
        switch tasks.state {
        case .signedOut:
            message(icon: "lock", title: "Signed out", subtitle: "Sign in to see today's tasks.")
        case .noPets:
            message(icon: "paw", title: "No pets yet", subtitle: "Add a pet to see their tasks.")
        case .ready where tasks.tasks.isEmpty:
            message(icon: "check-circle", title: allSetTitle, subtitle: "Nothing left today.", tint: .marlowGreen)
        case .ready:
            list
        }
    }

    // MARK: List

    private var list: some View {
        // Rows spread over the space below the header, so two of them fill a small or medium widget.
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(tasks.tasks.prefix(rowCount).enumerated()), id: \.element.id) { index, task in
                if index > 0 { Spacer(minLength: 8) }
                row(task)
            }
            if tasks.tasks.count < rowCount { Spacer(minLength: 0) }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .invalidatableContent()
    }

    private func row(_ task: UpcomingTask) -> some View {
        let isDone = task.doneAt != nil
        let late = !isDone && task.isLate(at: entry.date)
        return HStack(spacing: 12) {
            if family != .systemSmall {
                // Activity's list-row size.
                WidgetIconTile(kind: task.kind, size: 44)
            }
            VStack(alignment: .leading, spacing: 1) {
                Text(task.title)
                    .font(.marlow(family == .systemSmall ? .callout : .body, .semibold))
                    .foregroundStyle(Color.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                HStack(spacing: 4) {
                    if isDone {
                        Image("check-circle")
                            .font(.system(size: 13))
                            .foregroundStyle(Color.marlowGreen)
                    }
                    Text(detail(task, late: late))
                        .font(.marlowSecondary(family == .systemSmall ? .footnote : .subhead))
                        .foregroundStyle(late ? Color.dangerText : Color.textSecondary)
                        .lineLimit(1)
                        .contentTransition(.interpolate)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            // One button in both states, so the box keeps its identity and completing animates it
            // (see WidgetCheckbox). Not disabled once done, which would gray the box; a second tap
            // just finds it already completed. Done shows for this refresh only, with no undo from here.
            Button(intent: CompleteTaskIntent(task)) {
                WidgetCheckbox(checked: isDone)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isDone ? "\(task.title) done" : "Complete \(task.title)")
        }
        // The status line swaps to "Done at …" with the box, in step rather than as a fade.
        .animation(.marlowMove, value: isDone)
    }

    /// "8:00 AM", "Late · 8:00 AM", "Done at 9:12 PM", with the pet's name when there's more than one.
    private func detail(_ task: UpcomingTask, late: Bool) -> String {
        var parts = [task.due.formatted(date: .omitted, time: .shortened)]
        if let doneAt = task.doneAt { parts = ["Done at \(doneAt.formatted(date: .omitted, time: .shortened))"] }
        if late { parts.insert("Late", at: 0) }
        if tasks.showsPetNames, family != .systemSmall { parts.append(task.petName) }
        return parts.joined(separator: " · ")
    }

    // MARK: Messages

    private var allSetTitle: String {
        tasks.petNames.count == 1 ? "\(tasks.petNames[0])'s all set" : "Everyone's all set"
    }

    private func message(icon: String, title: String, subtitle: String, tint: Color = .controlInk) -> some View {
        VStack(spacing: 4) {
            Image(icon)
                .font(.system(size: 22))
                .foregroundStyle(tint)
            Text(title)
                .font(.marlow(.subhead, .semibold))
                .foregroundStyle(Color.ink)
                .multilineTextAlignment(.center)
            Text(subtitle)
                .font(.marlowSecondary(.footnote))
                .foregroundStyle(Color.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

/// The task's colored icon on a white tile, as on Activity's cards.
private struct WidgetIconTile: View {
    let kind: TaskKind
    let size: CGFloat

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: size * 0.3, style: .continuous)
        ColorIcon(name: kind.symbol, fallback: kind.color)
            .frame(width: size * 0.66, height: size * 0.66)
            .frame(width: size, height: size)
            .background {
                shape.fill(Color.bubbleFill)
                    .overlay(shape.strokeBorder(Color.primary.opacity(0.12), lineWidth: 0.5))
            }
    }
}

/// The box from Activity's list rows: empty, or filled ink with the check once done.
private struct WidgetCheckbox: View {
    let checked: Bool

    /// Activity's CheckboxMark motion: the fill pops in, then the check draws itself.
    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 8, style: .continuous)
        ZStack {
            shape.strokeBorder(Color(.systemGray3), lineWidth: 1.5)
            shape.fill(Color.ink)
                .scaleEffect(checked ? 1 : 0.5)
                .opacity(checked ? 1 : 0)
                .animation(.marlowPress, value: checked)
            // The `check` icon's centerline at its 2.25-unit stroke.
            CheckStroke()
                .trim(from: 0, to: checked ? 1 : 0)
                .stroke(Color.onInk, style: StrokeStyle(lineWidth: 2.25 * 18.2 / 24, lineCap: .round, lineJoin: .round))
                .frame(width: 18.2, height: 18.2)
                .animation(.marlowMove.delay(0.1), value: checked)
        }
        .frame(width: 26, height: 26)
        .frame(width: 36, height: 36)
        .contentShape(Rectangle())
    }
}

/// The `check` icon's centerline (icons.mjs: M5 12.5 L9.6 17 L19 7.5 on a 24-unit canvas).
private struct CheckStroke: Shape {
    func path(in rect: CGRect) -> Path {
        let s = rect.width / 24
        var p = Path()
        p.move(to: CGPoint(x: 5 * s, y: 12.5 * s))
        p.addLine(to: CGPoint(x: 9.6 * s, y: 17 * s))
        p.addLine(to: CGPoint(x: 19 * s, y: 7.5 * s))
        return p
    }
}

@main
struct MarlowWidgets: WidgetBundle {
    var body: some Widget {
        UpcomingTasksWidget()
    }
}

#Preview(as: .systemMedium) {
    UpcomingTasksWidget()
} timeline: {
    UpcomingTasksEntry(date: .now, tasks: .preview)
}
