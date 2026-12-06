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

    /// This month, the given number of years ago, with no exact day.
    init(yearsAgo years: Int) {
        let now = Date.now
        year = Calendar.current.component(.year, from: now) - min(max(years, 0), 30)
        month = Calendar.current.component(.month, from: now)
        day = nil
    }

    var daysInMonth: Int {
        let first = Calendar.current.date(from: DateComponents(year: year, month: month, day: 1)) ?? .now
        return Calendar.current.range(of: .day, in: .month, for: first)?.count ?? 31
    }

    /// What gets saved.
    var localDate: LocalDate { LocalDate(year: year, month: month, day: min(day ?? 1, daysInMonth)) }

    var isInFuture: Bool { localDate > LocalDate(Date(), in: .current) }

    /// Whole months old today, counting the day only when it's known.
    private var months: Int {
        let today = LocalDate(Date(), in: .current)
        var months = (today.year - year) * 12 + (today.month - month)
        if let day, today.day < day { months -= 1 }
        return max(months, 0)
    }

    /// "3 years, 2 months", or "4 months" for a young pet.
    var ageText: String {
        let years = months / 12, rest = months % 12
        let yearPart = years == 0 ? nil : "\(years) year\(years == 1 ? "" : "s")"
        let monthPart = rest == 0 && years > 0 ? nil : "\(rest) month\(rest == 1 ? "" : "s")"
        return [yearPart, monthPart].compactMap { $0 }.joined(separator: ", ")
    }

    /// "March 2023", or "March 14, 2023" with a known day.
    var formatted: String {
        let month = Calendar.current.monthSymbols[self.month - 1]
        return day.map { "\(month) \($0), \(year)" } ?? "\(month) \(year)"
    }
}

/// Native wheels for a birthday: month and year, with a switch that adds the day.
/// On the age step of adding a pet and in Edit pet.
struct BirthDatePicker: View {
    @Binding var date: BirthDate

    /// The last 30 years, newest first.
    private var years: [Int] {
        let year = Calendar.current.component(.year, from: .now)
        return Array((year - 30)...year).reversed()
    }

    var body: some View {
        VStack(spacing: 4) {
            HStack(spacing: 0) {
                Picker("Month", selection: $date.month) {
                    ForEach(1...12, id: \.self) { month in
                        Text(Calendar.current.monthSymbols[month - 1]).tag(month)
                    }
                }
                .birthWheel()

                if date.day != nil {
                    Picker("Day", selection: Binding(get: { date.day ?? 1 }, set: { date.day = $0 })) {
                        ForEach(1...date.daysInMonth, id: \.self) { Text("\($0)").tag($0) }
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

            Toggle("I know the exact day", isOn: Binding(
                get: { date.day != nil },
                set: { known in withAnimation(.boubaMoveOrFade) { date.day = known ? 1 : nil } }))
                .font(.bouba(.callout, .semibold))
                .tint(Color.boubaOrange)
                .padding(.horizontal, 4)
                .padding(.top, 4)
        }
        .boubaFeedback(.boubaTick, trigger: date.month)
        .boubaFeedback(.boubaTick, trigger: date.year)
        // A shorter month can't keep the 31st.
        .onChange(of: date.daysInMonth) { _, days in
            if let day = date.day, day > days { date.day = days }
        }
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
