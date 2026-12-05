import SwiftUI

/// The month calendar the Activity header's date pill opens into. Pet sitters' stays show as
/// bands in their color, with a key underneath (MOCK DATA: the dates live on this phone only, in
/// `AppStore.mockStays`). Tapping a day goes to it.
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
    /// The 32pt day circle sits in a 40pt stay band (4pt of band above and below it), and the band
    /// leaves 3pt to the row's edge. Rows sit flush, so weeks of a stay are 6pt apart.
    private static let rowHeight: CGFloat = 46
    private static let bandHeight: CGFloat = 40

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

            if !staysThisMonth.isEmpty {
                staysKey
                    .padding(.horizontal, 18)
                    .padding(.top, 4)
            }
        }
        .padding(.top, 6)
        .padding(.bottom, 8)
        .onAppear {
            if !didAppear { month = store.selectedDate.startOfMonth; didAppear = true }
        }
    }

    // MARK: Days

    private func dayCell(_ day: Date, column: Int) -> some View {
        let isSelected = calendar.isDate(day, inSameDayAs: store.selectedDate)
        let isToday = calendar.isDateInToday(day)
        let stay = stay(on: day)

        return Button {
            // A different day is a selection change; the same day just closes the calendar.
            if !isSelected { Haptics.play(.boubaTick) }
            onPick(day)
        } label: {
            let textColor: Color = isSelected ? (stay == nil ? Color.onInk : .white) : Color.primary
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
                // Inside a stay, the selected day takes a deeper shade of the stay's color.
                .background { if isSelected { Circle().fill(stay.map { Self.deepShade($0.color) } ?? Color.ink) } }
                .frame(maxWidth: .infinity, minHeight: Self.rowHeight)
                .background { if let stay { band(for: stay, day: day, column: column) } }
                .contentShape(Rectangle())
        }
        // No press shrink: a scaling view inside the glass makes it draw a box behind the cell.
        .buttonStyle(.glassLabel)
        .accessibilityLabel(accessibilityLabel(day, stay: stay))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    /// The stay's band, rounded where the stay starts or ends and where a week row breaks it.
    private func band(for stay: Stay, day: Date, column: Int) -> some View {
        let roundsLeading = calendar.isDate(day, inSameDayAs: stay.dates.start) || column == 0 || isFirstOfMonth(day)
        let roundsTrailing = calendar.isDate(day, inSameDayAs: stay.dates.end) || column == 6 || isLastOfMonth(day)
        let r = Self.bandHeight / 2
        return UnevenRoundedRectangle(topLeadingRadius: roundsLeading ? r : 0,
                                      bottomLeadingRadius: roundsLeading ? r : 0,
                                      bottomTrailingRadius: roundsTrailing ? r : 0,
                                      topTrailingRadius: roundsTrailing ? r : 0,
                                      style: .continuous)
            .fill(stay.color.opacity(0.2))
            .frame(height: Self.bandHeight)
            // Pulled in at the stay's ends so the band hugs the end days' circles (about 5pt of band each side).
            .padding(.leading, roundsLeading ? 4 : 0)
            .padding(.trailing, roundsTrailing ? 4 : 0)
    }

    /// The stay's color, darkened a little so white text on it stays readable.
    private static func deepShade(_ color: Color) -> Color {
        Color(UIColor(color).resolvedColor(with: .current).darkened(by: 0.18))
    }

    // MARK: Stays (MOCK DATA)

    private struct Stay: Identifiable {
        let member: Member
        let dates: MockStay
        var id: PersonID { member.id }
        var color: Color { member.person.color }
    }

    /// Sitters given dates on this phone. Owners and sitters without dates are always on, so they don't band the month.
    private var stays: [Stay] {
        let pet = store.pet.id
        return store.team(of: pet)
            .compactMap { m in store.mockStay(of: m, on: pet).map { Stay(member: m, dates: $0) } }
            .sorted { $0.dates.start < $1.dates.start }
    }

    private func stay(on day: Date) -> Stay? {
        stays.first { $0.dates.contains(day) }
    }

    private var staysThisMonth: [Stay] {
        guard let interval = calendar.dateInterval(of: .month, for: month) else { return [] }
        return stays.filter { $0.dates.start < interval.end && $0.dates.end.startOfDay >= interval.start }
    }

    private var staysKey: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(staysThisMonth) { stay in
                HStack(spacing: 8) {
                    InitialsAvatar(person: stay.member.person, size: 22)
                    Text(stay.member.person.displayName)
                        .font(.bouba(.footnote, .semibold))
                    Text(stay.dates.summary)
                        .font(.boubaSecondary(.footnote))
                        .foregroundStyle(Color.textSecondary)
                    Spacer(minLength: 0)
                    Capsule()
                        .fill(stay.color.opacity(0.2))
                        .frame(width: 22, height: 12)
                        .accessibilityHidden(true)
                }
                .accessibilityElement(children: .combine)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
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

    private func isFirstOfMonth(_ day: Date) -> Bool { calendar.component(.day, from: day) == 1 }

    private func isLastOfMonth(_ day: Date) -> Bool {
        calendar.component(.month, from: day.adding(days: 1)) != calendar.component(.month, from: day)
    }

    private func accessibilityLabel(_ day: Date, stay: Stay?) -> String {
        let formatted = day.formatted(date: .complete, time: .omitted)
        let date = calendar.isDateInToday(day) ? "Today, \(formatted)" : formatted
        guard let stay else { return date }
        return "\(date), \(stay.member.person.displayName) caring"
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

extension Date {
    var startOfMonth: Date {
        Calendar.current.date(from: Calendar.current.dateComponents([.year, .month], from: self)) ?? self
    }
}

private extension UIColor {
    func darkened(by amount: CGFloat) -> UIColor {
        var h: CGFloat = 0, sat: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        guard getHue(&h, saturation: &sat, brightness: &b, alpha: &a) else { return self }
        return UIColor(hue: h, saturation: sat, brightness: max(b - amount, 0), alpha: a)
    }
}
