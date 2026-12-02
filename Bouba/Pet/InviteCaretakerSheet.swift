import SwiftUI
import UIKit

/// Invite someone (or edit an existing caretaker's access & update preferences).
struct InviteCaretakerSheet: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var draft: Caretaker
    @State private var created = false
    @State private var confirmRemove = false
    let isNew: Bool

    private static let colors: [Color] = [.purple, .pink, .teal, .indigo, .mint, .blue]

    init(existing: Caretaker? = nil) {
        _draft = State(initialValue: existing ?? Caretaker(
            name: "", role: .temporary,
            color: InviteCaretakerSheet.colors.randomElement() ?? .purple,
            notifyOnComplete: true, isPending: true))
        isNew = existing == nil
    }

    var body: some View {
        NavigationStack {
            Group {
                if created {
                    InviteReadyView(caretaker: draft, petName: store.pet.name, ownerName: store.ownerName) { dismiss() }
                        .transition(.push(from: .trailing))
                } else {
                    form
                        .transition(.push(from: .trailing))
                }
            }
            .navigationTitle(created ? "" : (isNew ? "Invite a caretaker" : draft.name))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if !created {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel", icon: "cross") { dismiss() }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button(isNew ? "Create link" : "Save") {
                            store.saveCaretaker(draft)
                            if isNew {
                                withAnimation(.boubaMove) { created = true }
                            } else {
                                dismiss()
                            }
                        }
                        .disabled(draft.name.trimmingCharacters(in: .whitespaces).isEmpty)
                        .tint(Color.boubaOrange)
                    }
                }
            }
        }
    }

    // Built from the app's own outlined cards on the page background instead of a system Form,
    // so the sheet looks like the rest of Bouba.
    private var form: some View {
        SheetForm {
                FormGroup("Who's helping?") {
                    TextField("Their name", text: $draft.name)
                        .textContentType(.name)
                        .textInputAutocapitalization(.words)
                        .fieldStyle()
                }

                FormCard("Role") {
                    // Pet sitter first, as in onboarding, so the default is the first option.
                    let roles: [CaretakerRole] = [.temporary, .coOwner, .regular]
                    ForEach(roles) { role in
                        if role != roles.first { FormDivider() }
                        roleRow(role)
                    }
                }

                if draft.role == .temporary {
                    FormCard("When", footer: Text("They can review \(store.pet.name)'s instructions from \(draft.start.adding(days: -draft.earlyAccessDays).shortDay). Access ends automatically after \(draft.end.shortDay).")) {
                        RangeCalendar(start: $draft.start, end: $draft.end, filled: false)
                            .padding(.top, 8)
                        FormDivider()
                        Stepper("Early access: \(draft.earlyAccessDays) day\(draft.earlyAccessDays == 1 ? "" : "s") before",
                                value: $draft.earlyAccessDays, in: 0...7)
                            .formRow()
                    }
                }

                FormCard("Updates you'd like") {
                    Toggle("Notify me when tasks are done", isOn: $draft.notifyOnComplete)
                        .tint(Color.toggleTint).formRow()
                    FormDivider()
                    MenuRow("Photo updates", selection: $draft.photoFrequency) {
                        ForEach(PhotoFrequency.allCases) { Text($0.label).tag($0) }
                    }
                    FormDivider()
                    Toggle("Check in & out of visits", isOn: $draft.checkInOut)
                        .tint(Color.toggleTint).formRow()
                }

                FormCard("Permissions") {
                    Toggle("Can add & edit tasks", isOn: $draft.canEditTasks)
                        .tint(Color.toggleTint).formRow()
                    FormDivider()
                    Toggle("Show home access details", isOn: $draft.showHomeAccess)
                        .tint(Color.toggleTint).formRow()
                }

                if !isNew {
                    FormCard("Invite") {
                        ShareLink(item: draft.inviteURL,
                                  subject: Text("Help care for \(store.pet.name)"),
                                  message: Text(inviteMessage)) {
                            Label("Share invite link again", image: "share")
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .formRow()
                        }
                        FormDivider()
                        Button(role: .destructive) { confirmRemove = true } label: {
                            Label("Remove access", image: "cross-circle")
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .formRow()
                        }
                        .buttonStyle(CardPressStyle())
                        .foregroundStyle(.red)
                    }
                }
        }
        .confirmationDialog("Remove \(draft.name)'s access to \(store.pet.name)?",
                            isPresented: $confirmRemove, titleVisibility: .visible) {
            Button("Remove access", role: .destructive) {
                store.removeCaretaker(draft.id)
                dismiss()
            }
        }
    }

    /// One role in the combined Role card: empty circle when off, filled check when on.
    private func roleRow(_ role: CaretakerRole) -> some View {
        let isSelected = draft.role == role
        return Button {
            withAnimation(.snappy) {
                draft.role = role
                if role == .coOwner { draft.canEditTasks = true }
            }
        } label: {
            HStack(spacing: 14) {
                Image(role.symbol)
                    .font(.system(size: 20))
                    .foregroundStyle(Color.boubaOrange)
                    .frame(width: 30)
                VStack(alignment: .leading, spacing: 2) {
                    Text(role.label).font(.bouba(.callout, .semibold)).foregroundStyle(.primary)
                    Text(role.detail).font(.boubaSecondary(.subhead)).foregroundStyle(Color.textSecondary)
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 0)
                Image(isSelected ? "check-circle" : "circle")
                    .font(.system(size: 22))
                    .foregroundStyle(isSelected ? Color.boubaOrange : Color(.systemGray3))
                    .instantSelection()
            }
            .formRow()
            .contentShape(Rectangle())
        }
        .buttonStyle(InstantSelectStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        // Only the row that becomes selected plays it, so a change gives one haptic.
        .boubaFeedback(trigger: draft.role) { _, new in new == role ? .boubaSelect : nil }
    }

    private var inviteMessage: String {
        "Hi \(draft.name)! I'm using Bouba to share everything about caring for \(store.pet.name). Tap to join: \(draft.inviteURL.absoluteString)"
    }
}

struct InviteReadyView: View {
    let caretaker: Caretaker
    let petName: String
    let ownerName: String
    var onDone: () -> Void

    @State private var copied = false

    private var message: String {
        "Hi \(caretaker.name)! I'm using Bouba to share everything about caring for \(petName). Tap to join: \(caretaker.inviteURL.absoluteString)"
    }

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            ZStack {
                Circle().fill(Color.boubaOrange.opacity(0.15)).frame(width: 140, height: 140)
                Image("envelope-open")
                    .font(.system(size: 56))
                    .foregroundStyle(Color.boubaOrange)
                    .symbolEffect(.bounce, options: .nonRepeating)
            }
            VStack(spacing: 8) {
                Text("Invite ready!").boubaFont(.largeTitle)
                Text("Send this link to \(caretaker.name). They'll meet \(petName) and see everything you've set up.")
                    .font(.boubaSecondary(.body))
                    .foregroundStyle(Color.textSecondary)
                    .multilineTextAlignment(.center)
            }

            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("bouba.app/join/\(caretaker.inviteCode)")
                        .font(.bouba(.body, .semibold))
                    Text(caretaker.role == .temporary ? "\(caretaker.role.label) · \(caretaker.accessSummary)" : caretaker.role.label)
                        .font(.boubaSecondary(.subhead))
                        .foregroundStyle(Color.textSecondary)
                }
                Spacer()
                Button {
                    UIPasteboard.general.string = caretaker.inviteURL.absoluteString
                    withAnimation { copied = true }
                } label: {
                    Image(copied ? "check-circle-line" : "copy-line")
                        .font(.system(size: 16, weight: .semibold))
                        // The copy icon swaps to a check as one symbol, not two overlapping images.
                        .contentTransition(.symbolEffect(.replace, options: .speed(2)))
                        .frame(width: 40, height: 40)
                }
                .buttonStyle(.glass)
                .accessibilityLabel(copied ? "Invite link copied" : "Copy invite link")
                .copiedFeedback($copied)
            }
            .fieldStyle()

            Spacer()

            VStack(spacing: 12) {
                ShareLink(item: caretaker.inviteURL,
                          subject: Text("Help care for \(petName)"),
                          message: Text(message)) {
                    Label("Share invite", image: "share-line")
                        .font(.bouba(.title3))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                }
                .buttonStyle(.glassProminent)
                .tint(Color.boubaOrange)
                .controlSize(.large)

                Button("Done", action: onDone)
                    .font(.bouba(.callout, .semibold))
                    .buttonStyle(.glass)
                    .controlSize(.large)
            }
        }
        .padding(24)
    }
}
