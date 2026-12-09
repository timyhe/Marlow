import SwiftUI

// MARK: - Date range calendar

/// A month calendar for picking a stay: tap the first day, then the last.
/// Tapping again starts a new range. Past days are unavailable.
struct RangeCalendar: View {
    @Binding var start: Date
    @Binding var end: Date
    /// Draws its own gray card. Off when it sits inside another card, such as a `FormCard`.
    var filled = true

    @State private var month: Date
    /// True after the first tap, while waiting for the last day.
    @State private var pickingEnd = false
    /// Which way the month grid slides: true when paging forward.
    @State private var pagingForward = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let calendar = Calendar.current

    init(start: Binding<Date>, end: Binding<Date>, filled: Bool = true) {
        _start = start
        _end = end
        self.filled = filled
        // Open on the month of the chosen start, or this month if that's past.
        _month = State(initialValue: max(start.wrappedValue, Date()).startOfMonth)
    }
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 0), count: 7)

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text(month.formatted(.dateTime.month(.wide).year()))
                    .font(.marlow(.body, .semibold))
                Spacer()
                monthButton("chevron-left", label: "Previous month", offset: -1)
                    .disabled(month <= Date().startOfMonth)
                monthButton("chevron-right", label: "Next month", offset: 1)
            }

            VStack(spacing: 4) {
                LazyVGrid(columns: columns, spacing: 0) {
                    ForEach(weekdaySymbols, id: \.self) { symbol in
                        Text(symbol)
                            .font(.marlow(.footnote, .semibold))
                            .foregroundStyle(Color.textSecondary)
                            .frame(maxWidth: .infinity)
                            .accessibilityHidden(true)
                    }
                }
                // Keyed by month so each page slides in from the side you paged toward.
                LazyVGrid(columns: columns, spacing: 4) {
                    ForEach(Array(days.enumerated()), id: \.offset) { _, day in
                        if let day { dayCell(day) } else { Color.clear.frame(height: 44) }
                    }
                }
                .id(month)
                .transition(monthTransition)
            }
            .clipped()
        }
        .padding(.horizontal, 16)
        .padding(.top, 4)
        .padding(.bottom, 16)
        .background(filled ? Color.fieldFill : Color.clear, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .marlowFeedback(.marlowTick, trigger: [start, end])
    }

    private func monthButton(_ symbol: String, label: String, offset: Int) -> some View {
        Button {
            page(by: offset)
        } label: {
            Image(symbol)
                .font(.system(size: 15, weight: .semibold))
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(PressableStyle())
        .foregroundStyle(.primary)
        .accessibilityLabel(label)
    }

    private var monthTransition: AnyTransition {
        if reduceMotion { return .opacity }
        return .asymmetric(
            insertion: .move(edge: pagingForward ? .trailing : .leading).combined(with: .opacity),
            removal: .move(edge: pagingForward ? .leading : .trailing).combined(with: .opacity)
        )
    }

    private func page(by offset: Int) {
        let target = calendar.date(byAdding: .month, value: offset, to: month) ?? month
        let forward = offset > 0
        let animation = Animation.marlowMove
        if forward == pagingForward {
            withAnimation(animation) { month = target }
        } else {
            // Set the direction first so the leaving page uses it too.
            pagingForward = forward
            Task { @MainActor in withAnimation(animation) { month = target } }
        }
    }

    private func dayCell(_ day: Date) -> some View {
        let isStart = calendar.isDate(day, inSameDayAs: start)
        let isEnd = calendar.isDate(day, inSameDayAs: end)
        let isEndpoint = isStart || isEnd
        let inRange = day > start.startOfDay && day < end.startOfDay
        let isPast = day < Date().startOfDay

        return Button {
            select(day)
        } label: {
            Text(day.formatted(.dateTime.day()))
                .font(.marlow(.callout, isEndpoint ? .semibold : .regular))
                .monospacedDigit()
                .foregroundStyle(isEndpoint ? Color.white : isPast ? Color(.systemGray3) : Color.primary)
                .frame(width: 40, height: 40)
                .background {
                    if isEndpoint {
                        Circle().fill(Color.marlowOrange)
                    }
                }
                .frame(maxWidth: .infinity, minHeight: 44)
                // A band joins the days in between, and runs halfway into each end.
                .background(alignment: .center) {
                    rangeBand(isStart: isStart, isEnd: isEnd, inRange: inRange)
                }
                .contentShape(Rectangle())
                // Selection snaps in: the circle, band and text all change in the same frame, even when
                // a surrounding form or sheet animates. The press shrink sits outside, so it still animates.
                .transaction { $0.animation = nil }
        }
        .buttonStyle(InstantSelectStyle())
        .disabled(isPast)
        .accessibilityLabel(day.formatted(date: .complete, time: .omitted))
        .accessibilityAddTraits(isEndpoint || inRange ? .isSelected : [])
    }

    @ViewBuilder
    private func rangeBand(isStart: Bool, isEnd: Bool, inRange: Bool) -> some View {
        let band = Color.marlowOrange.opacity(0.12)
        let hasRange = !calendar.isDate(start, inSameDayAs: end)
        if inRange {
            band.frame(height: 40)
        } else if hasRange && isStart {
            HStack(spacing: 0) { Color.clear; band }.frame(height: 40)
        } else if hasRange && isEnd {
            HStack(spacing: 0) { band; Color.clear }.frame(height: 40)
        }
    }

    private func select(_ day: Date) {
        if pickingEnd && day >= start.startOfDay {
            end = day
            pickingEnd = false
        } else {
            start = day
            end = day
            pickingEnd = true
        }
    }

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
