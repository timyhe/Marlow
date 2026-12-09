import SwiftUI

/// A pet's birthday as people know it: the month and year, and the day only if they know it.
/// Saved as `born_on`; without a known day that's the first of the month.
struct BirthDate: Equatable {
    var year: Int
    var month: Int
    /// Nil when the owner doesn't know the exact day.
    var day: Int?

    /// From a saved birthday. A first of the month reads as "day unknown", since that's what's
    /// saved when no day is given.
    init(_ date: LocalDate) {
        year = date.year
        month = date.month
        day = date.day == 1 ? nil : date.day
    }

    /// This month, the given number of years ago. `knowingDay` starts the exact-day switch on,
    /// with the first of the month as the day.
    init(yearsAgo years: Int, knowingDay: Bool = false) {
        let now = Date.now
        year = Calendar.current.component(.year, from: now) - min(max(years, 0), 30)
        month = Calendar.current.component(.month, from: now)
        day = knowingDay ? 1 : nil
    }

    var daysInMonth: Int {
        let first = Calendar.current.date(from: DateComponents(year: year, month: month, day: 1)) ?? .now
        return Calendar.current.range(of: .day, in: .month, for: first)?.count ?? 31
    }

    /// What gets saved.
    var localDate: LocalDate { LocalDate(year: year, month: month, day: min(day ?? 1, daysInMonth)) }

    var isInFuture: Bool { localDate > LocalDate(Date(), in: .current) }

    /// "March 2023", or "March 14, 2023" with a known day.
    var formatted: String {
        let month = Calendar.current.monthSymbols[self.month - 1]
        return day.map { "\(month) \($0), \(year)" } ?? "\(month) \(year)"
    }
}

/// Native wheels for a birthday: month and year, with a day column once the day is known.
/// Month and day loop, so scrolling past December or the 31st carries on round.
struct BirthDateWheels: View {
    @Binding var date: BirthDate

    /// How many times each value is listed, so a wheel can be scrolled past its end and round again.
    /// Odd, so the wheel starts in the middle copy with room to scroll either way.
    private static let repeats = 41

    /// Where each wheel is in its repeated list. Stored as a row rather than the value it shows,
    /// so a wheel that scrolls past December stays on the next row instead of jumping to the top.
    @State private var monthRow: Int
    @State private var dayRow: Int

    init(date: Binding<BirthDate>) {
        _date = date
        let birth = date.wrappedValue
        _monthRow = State(initialValue: Self.middleRow(count: 12, value: birth.month))
        let days = birth.daysInMonth
        _dayRow = State(initialValue: Self.middleRow(count: days, value: min(max(birth.day ?? 1, 1), days)))
    }

    /// The last 30 years, newest first.
    private var years: [Int] {
        let year = Calendar.current.component(.year, from: .now)
        return Array((year - 30)...year).reversed()
    }

    var body: some View {
        let months = Calendar.current.monthSymbols
        let days = date.daysInMonth

        HStack(spacing: 0) {
            Picker("Month", selection: monthSelection) {
                ForEach(0..<(12 * Self.repeats), id: \.self) { row in
                    Text(months[row % 12]).tag(row)
                }
            }
            .birthWheel()

            if date.day != nil {
                Picker("Day", selection: daySelection) {
                    ForEach(0..<(days * Self.repeats), id: \.self) { row in
                        Text("\(row % days + 1)").tag(row)
                    }
                }
                .birthWheel()
                .frame(maxWidth: 72)
            }

            Picker("Year", selection: $date.year) {
                ForEach(years, id: \.self) { Text(String($0)).tag($0) }
            }
            .birthWheel()
            .frame(maxWidth: 110)
        }
        .marlowFeedback(.marlowTick, trigger: date.month)
        // Only while scrolling the day wheel; the switch's card gives the tick for turning it on or off.
        .marlowFeedback(trigger: date.day) { old, new in
            old != nil && new != nil ? .marlowTick : nil
        }
        .marlowFeedback(.marlowTick, trigger: date.year)
        // A wheel set from outside its scroll (another month changed the day count, or the day
        // switch was turned on) moves to the same value in the run of values it's already in.
        .onChange(of: date.month, initial: true) { _, month in
            if monthRow % 12 + 1 != month {
                monthRow = row(displaying: month, near: monthRow, count: 12)
            }
        }
        .onChange(of: days) { _, count in
            // A shorter month can't keep the 31st.
            if let day = date.day, day > count { date.day = count }
            if let day = date.day, dayRow % count + 1 != day {
                dayRow = row(displaying: day, near: dayRow, count: count)
            }
        }
        .onChange(of: date.day) { _, day in
            guard let day else { return }
            let count = date.daysInMonth
            if dayRow % count + 1 != day {
                dayRow = row(displaying: day, near: dayRow, count: count)
            }
        }
    }

    private var monthSelection: Binding<Int> {
        Binding(get: { monthRow }) { row in
            monthRow = row
            date.month = row % 12 + 1
        }
    }

    private var daySelection: Binding<Int> {
        Binding(get: { dayRow }) { row in
            dayRow = row
            date.day = row % date.daysInMonth + 1
        }
    }

    /// The row showing `value` in the same run of values as `row`, so the wheel moves to the new
    /// value instead of jumping to the start of the list.
    private func row(displaying value: Int, near row: Int, count: Int) -> Int {
        let next = row - row % count + value - 1
        // Back into the middle copy if the run of values has been scrolled near its end.
        let total = count * Self.repeats
        return next < total ? next : next - (Self.repeats / 2) * count
    }

    /// The row in the middle copy of the values, where a wheel starts.
    private static func middleRow(count: Int, value: Int) -> Int {
        (repeats / 2) * count + value - 1
    }
}

/// The switch that adds a day to the wheels, in its own card. The whole card toggles it,
/// not just the switch.
struct BirthDateDayToggle: View {
    @Binding var date: BirthDate

    private var isOn: Bool { date.day != nil }

    var body: some View {
        Button {
            withAnimation(.marlowMoveOrFade) { date.day = isOn ? nil : 1 }
        } label: {
            HStack(spacing: 12) {
                Text("I know the exact day")
                    .font(.marlow(.callout, .semibold))
                    .foregroundStyle(Color.primary)
                Spacer(minLength: 8)
                // The card handles every tap, so the switch itself takes none and can't toggle twice.
                Toggle("I know the exact day", isOn: Binding(get: { isOn }, set: { _ in }))
                    .labelsHidden()
                    .tint(Color.toggleTint)
                    .allowsHitTesting(false)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
            .contentShape(Rectangle())
            .staticCard(padding: 0)
        }
        .buttonStyle(CardPressStyle())
        // The switch no longer takes the tap, so the card gives the tick it would have.
        .marlowFeedback(.marlowTick, trigger: isOn)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("I know the exact day")
        .accessibilityValue(isOn ? "On" : "Off")
        .accessibilityAddTraits(.isToggle)
    }
}

private extension View {
    /// A wheel picker that shares a row with others. Clipped so each wheel only takes the touches
    /// inside its own column; side-by-side wheels otherwise overlap and steal each other's drags.
    func birthWheel() -> some View {
        self
            .pickerStyle(.wheel)
            .labelsHidden()
            .frame(maxWidth: .infinity)
            .frame(height: 160)
            .compositingGroup()
            .clipped()
            .contentShape(Rectangle())
    }
}
