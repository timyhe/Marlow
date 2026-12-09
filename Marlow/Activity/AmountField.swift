import SwiftUI

// MARK: - Units by kind of task

/// A unit an amount can be given in, such as cups for food or pills for medication.
struct AmountUnit: Hashable {
    let singular: String
    let plural: String

    /// Abbreviations read the same for one or many ("1 g", "2 g").
    init(_ singular: String, _ plural: String? = nil) {
        self.singular = singular
        self.plural = plural ?? singular
    }

    func label(for number: Double?) -> String { number == 1 ? singular : plural }
}

extension TaskKind {
    /// The units offered for this kind of task, first one picked by default.
    /// Empty for kinds whose amount isn't a number (potty, litter, other), which keep a free-text field.
    var amountUnits: [AmountUnit] {
        switch self {
        case .food: [.init("cup", "cups"), .init("g"), .init("oz"), .init("can", "cans"),
                     .init("scoop", "scoops"), .init("pouch", "pouches")]
        case .water: [.init("cup", "cups"), .init("ml"), .init("oz")]
        case .medication: [.init("pill", "pills"), .init("tablet", "tablets"), .init("ml"), .init("mg"),
                           .init("drop", "drops"), .init("puff", "puffs"), .init("chew", "chews")]
        case .treat: [.init("treat", "treats"), .init("piece", "pieces")]
        case .walk, .play, .grooming: [.init("min"), .init("hr")]
        case .bathroom, .litter, .custom, .unknown: []
        }
    }

    /// Placeholder for the free-text amount on kinds without units.
    var amountPlaceholder: String {
        switch self {
        case .bathroom: "Pee and poop…"
        case .litter: "Scoop, or full change…"
        default: "1 cup, 30 min…"
        }
    }

    /// The icon beside a task's amount, matching what's measured: a bowl for food, a pill for meds,
    /// a clock for time.
    var amountSymbol: String {
        switch self {
        case .food: "bowl"
        case .water: "drop"
        case .medication: "pill"
        case .treat: "bone"
        case .walk, .play, .grooming: "clock"
        case .bathroom, .litter, .custom, .unknown: "weight"
        }
    }
}

// MARK: - Field

/// The amount on a task: a number and a unit picked from the kind's units ("1.5 cups"), or free text
/// for kinds without units. Saved as plain text in `amount`, so the backend doesn't change, and an amount
/// that doesn't read as number and unit (typed before this, or "Other") stays as typed.
struct AmountField: View {
    let kind: TaskKind
    @Binding var amount: String

    @State private var number = ""
    /// Nil: "Other", a free-text amount.
    @State private var unit: AmountUnit?
    @State private var other = ""
    @State private var loaded = false

    private var units: [AmountUnit] { kind.amountUnits }

    var body: some View {
        Group {
            if units.isEmpty {
                TextField(kind.amountPlaceholder, text: $amount)
                    .labeledField("Amount")
            } else {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Amount")
                        .formHeaderStyle()
                        .foregroundStyle(Color.textTertiary)
                        .padding(.leading, 16)
                    HStack(spacing: 10) {
                        Image(kind.amountSymbol)
                            .font(.system(size: 18))
                            .foregroundStyle(kind.color)
                            .accessibilityHidden(true)
                        if unit != nil {
                            TextField("1", text: $number)
                                .keyboardType(.decimalPad)
                                .accessibilityLabel("Amount")
                        } else {
                            TextField(kind.amountPlaceholder, text: $other)
                                .accessibilityLabel("Amount")
                        }
                        Spacer(minLength: 8)
                        unitMenu
                    }
                    .fieldStyle()
                }
            }
        }
        .onAppear(perform: load)
        .onChange(of: kind) { _, _ in
            // Keep the number; move to the new kind's first unit unless the current one fits it too.
            if let current = unit, !units.contains(current) { unit = units.first }
            if unit == nil, other.isEmpty { unit = units.first }
            write()
        }
        .onChange(of: number) { _, _ in write() }
        .onChange(of: unit) { _, _ in write() }
        .onChange(of: other) { _, _ in write() }
    }

    private var unitMenu: some View {
        Menu {
            Picker("Unit", selection: $unit) {
                ForEach(units, id: \.self) { u in
                    Text(u.label(for: Self.value(number))).tag(Optional(u))
                }
                Text("Other").tag(AmountUnit?.none)
            }
        } label: {
            HStack(spacing: 6) {
                Text(unit?.label(for: Self.value(number)) ?? "Other")
                    .font(.marlowSecondary(.body))
                    .foregroundStyle(Color.textSecondary)
                Image("chevron-up-down")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.tertiary)
            }
            .contentShape(Rectangle())
        }
        .accessibilityLabel("Unit")
        .accessibilityValue(unit?.plural ?? "Other")
    }

    /// Reads the saved amount back into a number and a unit, once.
    private func load() {
        guard !loaded else { return }
        loaded = true
        guard !units.isEmpty else { return }
        let text = amount.trimmingCharacters(in: .whitespaces)
        if text.isEmpty {
            unit = units.first
            return
        }
        if let (n, u) = Self.parse(text, units: units) {
            number = n
            unit = u
        } else {
            unit = nil
            other = text
        }
    }

    private func write() {
        guard loaded, !units.isEmpty else { return }
        if let unit {
            let n = number.trimmingCharacters(in: .whitespaces)
            amount = n.isEmpty ? "" : "\(n) \(unit.label(for: Self.value(n)))"
        } else {
            amount = other
        }
    }

    private static func value(_ text: String) -> Double? {
        Double(text.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: ",", with: "."))
    }

    /// "1.5 cups" → ("1.5", cup). Nil when the text isn't a number followed by one of the units.
    static func parse(_ text: String, units: [AmountUnit]) -> (String, AmountUnit)? {
        let parts = text.split(separator: " ", maxSplits: 1).map(String.init)
        guard parts.count == 2, value(parts[0]) != nil else { return nil }
        let word = parts[1].lowercased()
        guard let unit = units.first(where: { $0.singular.lowercased() == word || $0.plural.lowercased() == word })
        else { return nil }
        return (parts[0], unit)
    }
}
