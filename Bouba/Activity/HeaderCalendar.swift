import SwiftUI

/// The month calendar the Activity header's date pill opens into. Tapping a day goes to it.
struct HeaderCalendar: View {
    @Environment(AppStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var onPick: (Date) -> Void
    var onClose: () -> Void

    @State private var month: Date = Date().startOfMonth
    @State private var pagingForward = true
    @State private var didAppear = false

    private let calendar = Calendar.current
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 0), count: 7)
    /// The 32pt day circle with room around it. Rows sit flush.
    private static let rowHeight: CGFloat = 46

    var body: some View {
        VStack(spacing: 6) {
            HStack(spacing: 0) {
                Button(action: onClose) {
                    HStack(spacing: 8) {
                        Image("calendar-line")
                            .font(.system(size: 16, weight: .medium))
                        Text(month.formatted(.dateTime.month(.wide).year()))
                            .font(.bouba(.callout, .semibold))
                            .contentTransition(.identity)
                    }
                    .padding(.leading, 18)
                    .frame(height: 46)
                    .contentShape(Rectangle())
                }
                .buttonStyle(PressableStyle())
                .accessibilityLabel("Close calendar")
                Spacer()
                monthButton("chevron-left", label: "Previous month", offset: -1)
                monthButton("chevron-right", label: "Next month", offset: 1)
                    .padding(.trailing, 6)
            }
            .foregroundStyle(.primary)

            VStack(spacing: 0) {
                LazyVGrid(columns: columns, spacing: 0) {
                    ForEach(weekdaySymbols, id: \.self) { symbol in
                        Text(symbol)
                            .font(.bouba(.caption, .semibold))
                            .foregroundStyle(Color.textSecondary)
                            .frame(maxWidth: .infinity)
                            .accessibilityHidden(true)
                    }
                }
                LazyVGrid(columns: columns, spacing: 0) {
                    ForEach(Array(days.enumerated()), id: \.offset) { index, day in
                        if let day {
                            dayCell(day, column: index % 7)
                        } else {
                            Color.clear.frame(height: Self.rowHeight)
                        }
                    }
                }
                .id(month)
                .transition(monthTransition)
            }
            .padding(.horizontal, 10)
            .clipped()
        }
        .padding(.bottom, 14)
        .onAppear {
            if !didAppear { month = store.selectedDate.startOfMonth; didAppear = true }
        }
    }

    // MARK: Days

    private func dayCell(_ day: Date, column: Int) -> some View {
        let isSelected = calendar.isDate(day, inSameDayAs: store.selectedDate)
        let isToday = calendar.isDateInToday(day)

        return Button { onPick(day) } label: {
            let textColor: Color = isSelected ? Color.onInk : Color.primary
            Text(day.formatted(.dateTime.day()))
                .font(.bouba(.callout, isSelected ? .semibold : .regular))
                .monospacedDigit()
                .foregroundStyle(textColor)
                .frame(width: 32, height: 32)
                // Today is marked with a small dot under the number, in the number's color.
                .overlay(alignment: .bottom) {
                    if isToday {
                        Circle().fill(textColor).frame(width: 4, height: 4).padding(.bottom, 3)
                    }
                }
                .background { if isSelected { Circle().fill(Color.ink) } }
                .frame(maxWidth: .infinity, minHeight: Self.rowHeight)
                .contentShape(Rectangle())
        }
        // No press shrink: a scaling view inside the glass makes it draw a box behind the cell.
        .buttonStyle(.glassLabel)
        .accessibilityLabel(isToday ? "Today, \(day.formatted(date: .complete, time: .omitted))"
                                    : day.formatted(date: .complete, time: .omitted))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    // MARK: Paging

    private func monthButton(_ symbol: String, label: String, offset: Int) -> some View {
        Button { page(by: offset) } label: {
            Image(symbol)
                .font(.system(size: 15, weight: .semibold))
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(PressableStyle())
        .accessibilityLabel(label)
    }

    private var monthTransition: AnyTransition {
        if reduceMotion { return .opacity }
        return .asymmetric(
            insertion: .move(edge: pagingForward ? .trailing : .leading).combined(with: .opacity),
            removal: .move(edge: pagingForward ? .leading : .trailing).combined(with: .opacity))
    }

    private func page(by offset: Int) {
        let target = calendar.date(byAdding: .month, value: offset, to: month) ?? month
        let forward = offset > 0
        if forward == pagingForward {
            withAnimation(.boubaMove) { month = target }
        } else {
            // Set the direction first so the leaving page uses it too.
            pagingForward = forward
            Task { @MainActor in withAnimation(.boubaMove) { month = target } }
        }
    }

    // MARK: Helpers

    private var weekdaySymbols: [String] {
        let symbols = calendar.veryShortStandaloneWeekdaySymbols
        let first = calendar.firstWeekday - 1
        return Array(symbols[first...] + symbols[..<first]).enumerated().map { i, s in
            // Two days can share a letter (T, S), so keep the ids unique.
            s + String(repeating: "\u{200B}", count: i)
        }
    }

    /// The month's days, padded with blanks so the 1st lands under its weekday.
    private var days: [Date?] {
        guard let range = calendar.range(of: .day, in: .month, for: month) else { return [] }
        let weekday = calendar.component(.weekday, from: month)
        let leading = (weekday - calendar.firstWeekday + 7) % 7
        let dates: [Date?] = range.compactMap { calendar.date(byAdding: .day, value: $0 - 1, to: month) }
        return Array(repeating: nil, count: leading) + dates
    }
}

extension Date {
    var startOfMonth: Date {
        Calendar.current.date(from: Calendar.current.dateComponents([.year, .month], from: self)) ?? self
    }
}
