import SwiftUI
import MessageUI

/// Invites someone to a pet by phone number. They find the invite when they sign in to Bouba with
/// that number; the last step offers to text them so they know to.
struct InviteCaretakerSheet: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let pet: Pet

    @State private var form = InviteForm()
    @State private var sending = false
    @State private var error: String?
    /// Set once the invite is saved; the sheet then offers to text them.
    @State private var sent: InviteForm?

    var body: some View {
        NavigationStack {
            Group {
                if let sent {
                    InviteReadyView(name: sent.trimmedName, phone: sent.phone!, petName: pet.name) { dismiss() }
                } else {
                    Form {
                        InviteFormSections(form: $form, petName: pet.name, error: error)
                    }
                }
            }
            .navigationTitle(sent == nil ? "Invite to \(pet.name)'s team" : "")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if sent == nil {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel", systemImage: "xmark") { dismiss() }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        if sending {
                            ProgressView()
                        } else {
                            Button("Invite", action: send)
                                .disabled(!form.isComplete)
                        }
                    }
                }
            }
        }
    }

    private func send() {
        guard let phone = form.phone, !sending else { return }
        sending = true
        error = nil
        Task {
            do {
                try await store.invite(to: pet.id, phone: phone, name: form.trimmedName, role: form.role)
                withAnimation { sent = form }
            } catch {
                self.error = error.localizedDescription
            }
            sending = false
        }
    }
}

/// Who to invite and as what.
struct InviteForm: Equatable {
    var name = ""
    var phoneText = ""
    var role: Role = .sitter

    var trimmedName: String { name.trimmingCharacters(in: .whitespaces) }
    var phone: PhoneNumber? { PhoneNumber(phoneText) }
    var isComplete: Bool { !trimmedName.isEmpty && phone != nil }
}

/// The invite form's fields, shared by the invite sheet and the last step of adding a pet.
struct InviteFormSections: View {
    @Binding var form: InviteForm
    let petName: String
    var error: String?

    var body: some View {
        Section {
            TextField("Their name", text: $form.name).font(.alloInput)
                .textContentType(.name)
                .textInputAutocapitalization(.words)
            TextField("Phone, like \(PhoneFormat.example)", text: $form.phoneText).font(.alloInput)
                .textContentType(.telephoneNumber)
                .keyboardType(.phonePad)
                .formatsPhoneNumber($form.phoneText)
        } header: {
            Text("Who's helping?").formHeaderStyle()
        } footer: {
            if let error {
                Text(error).font(.bouba(.footnote)).foregroundStyle(Color.dangerText)
            } else if !form.phoneText.isEmpty && form.phone == nil {
                Text("Enter a 10-digit US number, or start with + and the country code.").formFooterStyle()
            } else {
                Text("They'll join by signing in to Bouba with this number.").formFooterStyle()
            }
        }

        Section(styledHeader: "Role") {
            ForEach(Role.choices, id: \.self) { role in
                RoleRow(role: role, isSelected: form.role == role) {
                    withAnimation(.snappy) { form.role = role }
                }
            }
        }
    }
}

/// A role to pick: icon, name, what it can do, and a check when it's the one.
struct RoleRow: View {
    let role: Role
    let isSelected: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: role.symbol)
                    .font(.system(size: 20))
                    .foregroundStyle(Color.boubaOrange)
                    .frame(width: 30)
                VStack(alignment: .leading, spacing: 2) {
                    Text(role.inviteLabel).font(.bouba(.callout, .semibold))
                    Text(role.detail).font(.boubaSecondary(.subhead)).foregroundStyle(Color.textSecondary)
                }
                Spacer()
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 22))
                    .foregroundStyle(isSelected ? Color.boubaOrange : Color(.systemGray3))
                    .instantSelection()
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        // Only the row that becomes selected plays it, so a change gives one haptic.
        .boubaFeedback(trigger: isSelected) { _, new in new ? .boubaSelect : nil }
    }
}

/// The text that lets someone know they've been invited.
func inviteMessage(name: String, petName: String) -> String {
    "Hi \(name)! I added you to \(petName)'s care team on Bouba. Get the app and sign in with this number to see the routine."
}

struct InviteReadyView: View {
    let name: String
    let phone: PhoneNumber
    let petName: String
    var onDone: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            ZStack {
                Circle().fill(Color.boubaOrange.opacity(0.15)).frame(width: 140, height: 140)
                Image(systemName: "envelope.open.fill")
                    .font(.system(size: 56))
                    .foregroundStyle(Color.boubaOrange)
                    .symbolEffect(.bounce, options: .nonRepeating)
            }
            VStack(spacing: 8) {
                Text("\(name) is invited!").boubaFont(.largeTitle)
                    .multilineTextAlignment(.center)
                Text("When they sign in to Bouba with \(phone.formatted), they'll meet \(petName) and see everything you've set up.")
                    .font(.boubaSecondary(.body))
                    .foregroundStyle(Color.textSecondary)
                    .multilineTextAlignment(.center)
            }

            Spacer()

            VStack(spacing: 12) {
                TextInviteButton(name: name, phone: phone, petName: petName)
                Button("Done", action: onDone)
                    .font(.bouba(.callout, .semibold))
                    .buttonStyle(.glass)
                    .controlSize(.large)
            }
        }
        .padding(24)
    }
}

/// Opens Messages with the invite text addressed to them, or the share sheet where Messages isn't
/// available (the simulator, an iPad without it).
struct TextInviteButton: View {
    let name: String
    let phone: PhoneNumber
    let petName: String

    @State private var composing = false

    var body: some View {
        let message = inviteMessage(name: name, petName: petName)
        Group {
            if MFMessageComposeViewController.canSendText() {
                Button { composing = true } label: { label }
                    .sheet(isPresented: $composing) {
                        MessageComposer(recipient: phone.e164, body: message).ignoresSafeArea()
                    }
            } else {
                ShareLink(item: message) { label }
            }
        }
        .buttonStyle(.glassProminent)
        .tint(Color.ink)
        .controlSize(.large)
    }

    private var label: some View {
        Label("Text \(name)", systemImage: "message.fill")
            .font(.bouba(.title3))
            .foregroundStyle(Color.onInk)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 6)
    }
}

private struct MessageComposer: UIViewControllerRepresentable {
    let recipient: String
    let body: String
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> MFMessageComposeViewController {
        let controller = MFMessageComposeViewController()
        controller.recipients = [recipient]
        controller.body = body
        controller.messageComposeDelegate = context.coordinator
        return controller
    }

    func updateUIViewController(_ controller: MFMessageComposeViewController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(dismiss: dismiss) }

    final class Coordinator: NSObject, MFMessageComposeViewControllerDelegate {
        let dismiss: DismissAction
        init(dismiss: DismissAction) { self.dismiss = dismiss }

        func messageComposeViewController(_ controller: MFMessageComposeViewController,
                                          didFinishWith result: MessageComposeResult) {
            dismiss()
        }
    }
}

// MARK: - Someone on the team

/// One person on a pet's team. Owners change their role or remove them (or withdraw an invite);
/// you can leave.
struct MemberSheet: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let petID: PetID
    let personID: PersonID

    @State private var confirmRemove = false

    var body: some View {
        NavigationStack {
            Group {
                if let member = store.team(of: petID).first(where: { $0.id == personID }),
                   let pet = store.pets.first(where: { $0.id == petID }) {
                    form(member, pet: pet)
                } else {
                    ContentUnavailableView("No longer on the team", systemImage: "person.slash")
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", systemImage: "xmark") { dismiss() }
                }
            }
        }
    }

    private func form(_ member: Member, pet: Pet) -> some View {
        let isMe = member.id == store.me?.id
        let isOwner = store.isOwner(of: petID)
        // The last joined owner can't step down or leave; the pet always needs one.
        let isLastOwner = member.role == .owner && member.isJoined
            && !store.team(of: petID).contains { $0.id != member.id && $0.role == .owner && $0.isJoined }

        return Form {
            Section {
                HStack(spacing: 14) {
                    InitialsAvatar(person: member.person, size: 58)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(isMe ? "\(member.person.displayName) (you)" : member.person.displayName)
                            .font(.bouba(.title3))
                        if let phone = member.person.phone {
                            Text(phone.formatted)
                                .font(.boubaSecondary(.body))
                                .foregroundStyle(Color.textSecondary)
                        }
                    }
                    Spacer()
                    if !member.isJoined { StatusBadge(text: "Invited") }
                }
            }
            .listRowBackground(Color.clear)

            if isOwner {
                Section {
                    ForEach(Role.choices, id: \.self) { role in
                        RoleRow(role: role, isSelected: member.role == role) {
                            guard role != member.role else { return }
                            Task { await store.setRole(role, of: member.id, on: petID) }
                        }
                        .disabled(isLastOwner && role != .owner)
                    }
                } header: {
                    Text("Role").formHeaderStyle()
                } footer: {
                    if isLastOwner {
                        Text("\(pet.name) always needs an owner. Make someone else an owner first.").formFooterStyle()
                    }
                }
            }

            if !member.isJoined, isOwner, let phone = member.person.phone {
                Section {
                    TextInviteButton(name: member.person.displayName, phone: phone, petName: pet.name)
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets())
                } footer: {
                    Text("They'll see the invite when they sign in to Bouba with this number.").formFooterStyle()
                }
            }

            if !isLastOwner {
                Section {
                    Button(removeTitle(member, isMe: isMe, pet: pet), role: .destructive) { confirmRemove = true }
                }
            }
        }
        .confirmationDialog(removeTitle(member, isMe: isMe, pet: pet) + "?", isPresented: $confirmRemove, titleVisibility: .visible) {
            Button(removeTitle(member, isMe: isMe, pet: pet), role: .destructive) {
                dismiss()
                Task { await store.remove(member.id, from: petID) }
            }
        } message: {
            Text(isMe ? "You'll stop seeing \(pet.name)'s routine. An owner can invite you back."
                      : "They'll stop seeing \(pet.name)'s routine. You can invite them again anytime.")
        }
    }

    private func removeTitle(_ member: Member, isMe: Bool, pet: Pet) -> String {
        if isMe { return "Leave \(pet.name)'s team" }
        return member.isJoined ? "Remove \(member.person.displayName)" : "Withdraw invite"
    }
}

// MARK: - Phone number formatting

/// Shows a US number the way it's written, "(917) 555-0101", while it's typed or pasted.
enum PhoneFormat {
    /// The placeholder's example number (555 numbers are never real).
    static let example = "(555) 555-0101"

    /// `text` with a US number written out: "(917) 555-0101", or "1 (917) 555-0101" with the
    /// country code. A number starting with "+" (another country) and anything that isn't a
    /// phone number are left as typed, so the hint below the field can say what's wrong.
    static func asTyped(_ text: String) -> String {
        let plain = PhoneNumber.plain(text).trimmingCharacters(in: .whitespaces)
        let separators: Set<Character> = [" ", "-", ".", "(", ")"]
        guard !plain.hasPrefix("+"),
              plain.allSatisfy({ ("0"..."9").contains($0) || separators.contains($0) }) else { return text }
        var digits = plain.filter { ("0"..."9").contains($0) }
        // US area codes never start with 1, so a leading 1 is the country code.
        var prefix = ""
        if digits.first == "1" {
            prefix = digits.count > 1 ? "1 " : "1"
            digits.removeFirst()
        }
        let national = String(digits.prefix(10))
        let extra = String(digits.dropFirst(10))   // too long: shown so the hint can flag it
        return prefix + PhoneEntryView.format(national) + extra
    }
}

extension View {
    /// Rewrites the field's text in US format as it changes. Deleting a ")" or "-" deletes the
    /// digit before it, so the formatting never gets in the way of backspacing.
    func formatsPhoneNumber(_ text: Binding<String>) -> some View {
        onChange(of: text.wrappedValue) { old, new in
            var input = new
            let digits = { (s: String) in s.filter { ("0"..."9").contains($0) } }
            if new.count < old.count, !new.hasPrefix("+"), digits(new) == digits(old), !digits(new).isEmpty {
                // Only formatting was deleted: take the digit before it too.
                var d = digits(new)
                d.removeLast()
                input = d
            }
            let formatted = PhoneFormat.asTyped(input)
            if formatted != new { text.wrappedValue = formatted }
        }
    }
}
