import SwiftUI

// What an owner sets for a sitter, when inviting them or from their sheet.

/// "Only for certain dates" with a range calendar under it, for a sitter's invite or their sheet.
/// A sitter with dates sees the pet until their last day.
struct StayDatesCard: View {
    @Binding var stay: Stay?

    var body: some View {
        FormGroup("When") {
            CardRows {
                Toggle("Only for certain dates", isOn: Binding(
                    get: { stay != nil },
                    set: { on in withAnimation(.marlowMoveOrFade) { stay = on ? (stay ?? .default) : nil } }))
                    .font(.marlow(.callout, .semibold))
                    .tint(Color.toggleTint)
                    .formRow()
                if stay != nil {
                    FormDivider()
                    RangeCalendar(start: Binding(get: { stay?.start.date ?? Date() }, set: { stay?.start = Pet.day(for: $0) }),
                                  end: Binding(get: { stay?.end.date ?? Date() }, set: { stay?.end = Pet.day(for: $0) }),
                                  filled: false)
                        // RangeCalendar insets itself 16pt; only the gap under the divider is added here.
                        .padding(.top, 4)
                }
            }
        }
    }
}

/// "Updates you'd like" and "Permissions" for a sitter's invite or their sheet.
struct SitterSettingsCards: View {
    @Binding var terms: SitterTerms

    var body: some View {
        FormCard("Updates you'd like") {
            Toggle("Notify me when tasks are done", isOn: $terms.notifyOnComplete)
                .tint(Color.toggleTint).formRow()
            FormDivider()
            MenuRow("Photo updates", selection: $terms.photoFrequency) {
                ForEach(PhotoFrequency.choices, id: \.self) { Text($0.label).tag($0) }
            }
            FormDivider()
            // Says what the owner gets and what it asks of the sitter, using the same words as their
            // Check in / Check out button.
            Toggle(isOn: $terms.checkInOut) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Tell me when they arrive & leave")
                    Text("They'll tap Check in when they arrive and Check out when they leave")
                        .font(.marlowSecondary(.subhead))
                        .foregroundStyle(Color.textSecondary)
                }
            }
            .tint(Color.toggleTint).formRow()
        }
        FormGroup("Permissions") {
            CardRows {
                Toggle("Can add & edit tasks", isOn: $terms.canEditTasks)
                    .tint(Color.toggleTint).formRow()
                FormDivider()
                Toggle("Show home access details", isOn: $terms.seesHome)
                    .tint(Color.toggleTint).formRow()
            }
        }
    }
}
