import SwiftUI
import MessageUI

/// Invites someone to a pet by phone number. They find the invite when they sign in to Marlow with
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
                if let sent, let phone = sent.phone {
                    InviteReadyView(name: sent.trimmedName, phone: phone, role: sent.role, pet: pet) { dismiss() }
                        .transition(.push(from: .trailing))
                } else {
                    // The app's own cards on the page background instead of a system Form,
                    // so the sheet looks like the rest of Marlow.
                    SheetForm {
                        InviteFormSections(form: $form, petName: pet.name, error: error)
                    }
                    .transition(.push(from: .trailing))
                }
            }
            .navigationTitle(sent == nil ? "Invite to team" : "")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if sent != nil {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Close", icon: "cross") { dismiss() }
                    }
                } else {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel", icon: "cross") { dismiss() }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        if sending {
                            ProgressView()
                        } else {
                            Button("Invite", icon: "paper-plane", action: send)
                                .disabled(!form.isComplete)
                                .tint(Color.marlowOrange)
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
                try await store.invite(to: pet.id, phone: phone, name: form.trimmedName, role: form.role, terms: form.terms)
                withAnimation(.marlowMove) { sent = form }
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
    /// What's agreed with a sitter. Doesn't apply to a co-owner.
    var terms = SitterTerms()

    var trimmedName: String { name.trimmingCharacters(in: .whitespaces) }
    var phone: PhoneNumber? { PhoneNumber(phoneText) }
    var isComplete: Bool { !trimmedName.isEmpty && phone != nil }
}

/// The invite form's fields.
struct InviteFormSections: View {
    @Binding var form: InviteForm
    let petName: String
    var error: String?

    @FocusState private var nameFocused: Bool
    @State private var phoneFocused = false

    var body: some View {
        FormGroup("", footer: footer) {
            TextField("Their name", text: $form.name)
                .textContentType(.name)
                .textInputAutocapitalization(.words)
                .focused($nameFocused)
                .submitLabel(.next)
                .onSubmit { phoneFocused = true }
                .fieldStyle()
            // The phone pad has no return key; a tap outside the fields puts it away.
            PhoneNumberField(text: $form.phoneText, isFocused: $phoneFocused)
                .fieldStyle()
        }

        FormCard("Role") {
            ForEach(Role.choices, id: \.self) { role in
                if role != Role.choices.first { FormDivider() }
                RoleRow(role: role, petName: petName, isSelected: form.role == role) {
                    // Picking a role is done with the fields, so the keyboard goes away.
                    nameFocused = false
                    phoneFocused = false
                    dismissKeyboard()
                    withAnimation(.marlowMoveOrFade) { form.role = role }
                }
            }
        }

        if form.role == .sitter {
            StayDatesCard(stay: $form.terms.stay)
            SitterSettingsCards(terms: $form.terms)
        }
    }

    private var footer: Text? {
        if let error {
            return Text(error).foregroundStyle(Color.dangerText)
        }
        if PhoneFormat.isHopeless(form.phoneText) {
            return Text("Enter a 10-digit US number, or start with + and the country code.")
        }
        return nil
    }
}

/// One role in a Role card: empty circle when off, filled check when on.
struct RoleRow: View {
    let role: Role
    let petName: String
    let isSelected: Bool
    /// Viewing your own role: it's just Owner (not Co-owner), and "same access as you" doesn't apply.
    var isMe = false
    var action: () -> Void
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(role.symbol)
                    .font(.system(size: 20))
                    .foregroundStyle(Color.marlowOrange)
                    .frame(width: 30)
                VStack(alignment: .leading, spacing: 2) {
                    Text(isMe ? role.label : role.inviteLabel).font(.marlow(.callout, .semibold)).foregroundStyle(.primary)
                    Text(isMe && role == .owner ? "Can edit \(petName)'s profile, routine and care team."
                                                : role.inviteDetail(petName: petName)).font(.marlowSecondary(.subhead)).foregroundStyle(Color.textSecondary)
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 0)
                Image(isSelected ? "check-circle" : "circle")
                    .font(.system(size: 22))
                    .foregroundStyle(isSelected ? Color.marlowOrange : Color(.systemGray3))
                    .instantSelection()
            }
            .formRow()
            .contentShape(Rectangle())
            // The colors are set explicitly, so a disabled row has to dim itself to read as unavailable.
            .opacity(isEnabled ? 1 : 0.4)
        }
        .buttonStyle(InstantSelectStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        // Only the row that becomes selected plays it, so a change gives one haptic.
        .marlowFeedback(trigger: isSelected) { _, new in new ? .marlowSelect : nil }
    }
}

/// Where invitees get Marlow. The website for now, since its link unfurls into a preview card in
/// Messages; swap in the App Store link once there is one.
let marlowDownloadURL = "https://timyhe.github.io/Marlow/"

/// The text that lets someone know they've been invited. The link goes last, on its own line,
/// so Messages shows it as a preview card under the text.
func inviteMessage(name: String, petName: String) -> String {
    "Hi \(name)! I added you to \(petName)'s care team on Marlow. Get the app and sign in with this number to see the routine.\n\n\(marlowDownloadURL)"
}

struct InviteReadyView: View {
    let name: String
    let phone: PhoneNumber
    let role: Role
    let pet: Pet
    var onDone: () -> Void

    private var petName: String { pet.name }
    private static let photoSize: CGFloat = 140
    private static let badgeSize: CGFloat = 44
    private static let ringWidth: CGFloat = 4

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            hero
            VStack(spacing: 8) {
                Text("\(name) has been invited to be a \(role.inviteLabel.lowercased())!").marlowFont(.largeTitle)
                    .multilineTextAlignment(.center)
                Text("When they sign in or sign up with \(phone.formatted), they'll be added to \(petName)'s profile and see everything you've set up.")
                    .font(.marlowSecondary(.body))
                    .foregroundStyle(Color.textSecondary)
                    .multilineTextAlignment(.center)
            }

            Spacer()

            VStack(spacing: 12) {
                TextInviteButton(name: name, phone: phone, petName: petName, title: "Send them a text")
                // Sized like the text button above, so the two read as a pair.
                Button(action: onDone) {
                    Text("Done")
                        .font(.marlow(.title3))
                        .foregroundStyle(Color.controlInk)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                }
                .buttonStyle(.glass)
                .controlSize(.large)
            }
        }
        .padding(24)
    }

    /// The pet's photo with a gray mail badge on its bottom right, sitting on the circle's edge.
    private var hero: some View {
        PetAvatar(pet: pet, size: Self.photoSize)
            // The ring is a gap cut out of the photo, like the claimer badge on task icons, so the
            // sheet behind shows through instead of a painted ring.
            .mask {
                Rectangle()
                    .overlay(alignment: .bottomTrailing) {
                        Circle()
                            .frame(width: Self.badgeSize + Self.ringWidth * 2, height: Self.badgeSize + Self.ringWidth * 2)
                            .offset(x: Self.ringWidth, y: Self.ringWidth)
                            .blendMode(.destinationOut)
                    }
                    .compositingGroup()
            }
            .overlay(alignment: .bottomTrailing) {
                Image("envelope-open")
                    .font(.system(size: 20))
                    .foregroundStyle(Color.controlInk)
                    .frame(width: Self.badgeSize, height: Self.badgeSize)
                    .background(Color.fieldFill, in: Circle())
                    .symbolEffect(.bounce, options: .nonRepeating)
            }
            .accessibilityHidden(true)
    }
}

/// Opens Messages with the invite text addressed to them, or the share sheet where Messages isn't
/// available (the simulator, an iPad without it).
struct TextInviteButton: View {
    let name: String
    let phone: PhoneNumber
    let petName: String
    /// Orange when it's the screen's main action; glass when another button is.
    var isPrimary = true
    /// The button's words; by default it names who the text goes to.
    var title: String?

    @State private var composing = false

    var body: some View {
        let message = inviteMessage(name: name, petName: petName)
        Group {
            if MFMessageComposeViewController.canSendText() {
                Button { composing = true } label: { label }
                    .sheet(isPresented: $composing) {
                        MessageComposer(recipient: phone.e164, body: message, isPresented: $composing).ignoresSafeArea()
                    }
            } else {
                ShareLink(item: message) { label }
            }
        }
        .modifier(TextInviteButtonStyle(isPrimary: isPrimary))
    }

    private var label: some View {
        Text(title ?? "Send text to \(name)")
            .font(.marlow(.title3))
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .foregroundStyle(isPrimary ? Color.white : Color.primary)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity)
    }
}

private struct TextInviteButtonStyle: ViewModifier {
    let isPrimary: Bool

    func body(content: Content) -> some View {
        if isPrimary {
            content.buttonStyle(.glassProminent).tint(Color.marlowOrange).controlSize(.large)
        } else {
            content.buttonStyle(.glass).controlSize(.large).foregroundStyle(Color.controlInk)
        }
    }
}

private struct MessageComposer: UIViewControllerRepresentable {
    let recipient: String
    let body: String
    /// Closed through the button's own state: Messages can't close itself, and the environment's
    /// dismiss didn't reach it on a real phone, which left the box stuck on screen.
    @Binding var isPresented: Bool

    func makeUIViewController(context: Context) -> MFMessageComposeViewController {
        let controller = MFMessageComposeViewController()
        controller.recipients = [recipient]
        controller.body = body
        controller.messageComposeDelegate = context.coordinator
        return controller
    }

    func updateUIViewController(_ controller: MFMessageComposeViewController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(isPresented: $isPresented) }

    final class Coordinator: NSObject, MFMessageComposeViewControllerDelegate {
        @Binding var isPresented: Bool
        init(isPresented: Binding<Bool>) { _isPresented = isPresented }

        func messageComposeViewController(_ controller: MFMessageComposeViewController,
                                          didFinishWith result: MessageComposeResult) {
            isPresented = false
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
    /// Changes to a sitter's terms, saved together when the sheet closes.
    @State private var terms: SitterTerms?

    var body: some View {
        NavigationStack {
            Group {
                if let member = store.team(of: petID).first(where: { $0.id == personID }),
                   let pet = store.pets.first(where: { $0.id == petID }) {
                    form(member, pet: pet)
                } else {
                    ContentUnavailableView("No longer on the team", image: "people")
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", icon: "cross") { dismiss() }
                }
            }
            .onDisappear(perform: saveTerms)
        }
    }

    private func saveTerms() {
        guard let terms, let saved = store.relation(personID, on: petID), saved.role == .sitter,
              saved.terms != terms else { return }
        Task { await store.setTerms(terms, of: personID, on: petID) }
    }

    private func form(_ member: Member, pet: Pet) -> some View {
        let isMe = member.id == store.me?.id
        let isOwner = store.isOwner(of: petID)
        // The last joined owner can't step down or leave; the pet always needs one.
        let isLastOwner = member.role == .owner && member.isJoined
            && !store.team(of: petID).contains { $0.id != member.id && $0.role == .owner && $0.isJoined }

        return SheetForm {
            VStack(spacing: 10) {
                InitialsAvatar(person: member.person, size: 88)
                VStack(spacing: 2) {
                    Text(isMe ? "\(member.person.displayName) (you)" : member.person.displayName)
                        .font(.marlow(.title3))
                    if let phone = member.person.phone {
                        Text(phone.formatted)
                            .font(.marlowSecondary(.body))
                            .foregroundStyle(Color.textSecondary)
                    }
                }
                if !member.isJoined { StatusBadge(text: "Invited") }
            }
            .frame(maxWidth: .infinity)

            if isOwner {
                FormCard("", footer: isLastOwner
                         ? Text("\(pet.name) always needs an owner. Make someone else an owner first.") : nil) {
                    ForEach(Role.choices, id: \.self) { role in
                        if role != Role.choices.first { FormDivider() }
                        RoleRow(role: role, petName: pet.name, isSelected: member.role == role, isMe: isMe) {
                            guard role != member.role else { return }
                            Task { await store.setRole(role, of: member.id, on: petID) }
                        }
                        .disabled(isLastOwner && role != .owner)
                    }
                }
            }

            if isOwner, member.role == .sitter {
                let terms = Binding(get: { self.terms ?? member.relation.terms }, set: { self.terms = $0 })
                StayDatesCard(stay: terms.stay)
                SitterSettingsCards(terms: terms)
            }

            if !member.isJoined, isOwner {
                VStack(spacing: 12) {
                    if let phone = member.person.phone {
                        // Same size as Mark complete, with Withdraw invite matching it below.
                        TextInviteButton(name: member.person.displayName, phone: phone, petName: pet.name)
                    }

                    if !isLastOwner {
                        Button { confirmRemove = true } label: {
                            HStack(spacing: 8) {
                                Image("cross-circle").foregroundStyle(Color.dangerText)
                                Text("Withdraw invite").foregroundStyle(Color.dangerText)
                            }
                            .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(CardButtonStyle(minHeight: 67, font: .marlow(.title3)))
                        .confirmationDialog("Withdraw invite?", isPresented: $confirmRemove, titleVisibility: .visible) {
                            Button("Withdraw invite", role: .destructive) {
                                dismiss()
                                Task { await store.remove(member.id, from: petID) }
                            }
                        } message: {
                            Text("They'll stop seeing \(pet.name)'s routine. You can invite them again anytime.")
                        }
                    }
                }
            } else if !isLastOwner {
                CardRows {
                    Button(role: .destructive) { confirmRemove = true } label: {
                        Label(removeTitle(member, isMe: isMe, pet: pet), image: isMe ? "sign-out" : "cross-circle")
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .formRow()
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(CardPressStyle())
                    .foregroundStyle(Color.dangerText)
                    // On the button, so the confirmation points at it rather than at the sheet.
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
            }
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

/// A phone number field that writes a US number out as it's typed: "(917) 555-0101".
/// UIKit underneath, because rewriting a SwiftUI field's text from `onChange` drops keystrokes when
/// typing quickly; here each keystroke is formatted in the same step it's applied.
struct PhoneNumberField: UIViewRepresentable {
    @Binding var text: String
    /// Optional: follows the field's focus, and setting it true gives the field the keyboard.
    var isFocused: Binding<Bool>? = nil
    var placeholder = "Phone number"

    func makeUIView(context: Context) -> UITextField {
        let field = UITextField()
        field.delegate = context.coordinator
        field.keyboardType = .phonePad
        field.textContentType = .telephoneNumber
        field.font = AlloFont.uiFont(size: MarlowTextStyle.body.size, weight: AlloFont.value(for: .medium))
        field.adjustsFontForContentSizeCategory = false
        field.attributedPlaceholder = NSAttributedString(string: placeholder, attributes: [
            .foregroundColor: UIColor.placeholderText,
            .font: AlloFont.uiFont(size: MarlowTextStyle.body.size, weight: AlloFont.value(for: .medium)),
        ])
        field.setContentHuggingPriority(.defaultLow, for: .horizontal)
        field.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        field.text = text
        return field
    }

    func updateUIView(_ field: UITextField, context: Context) {
        context.coordinator.text = $text
        context.coordinator.isFocused = isFocused
        if field.text != text { field.text = text }
        if let isFocused, isFocused.wrappedValue, !field.isFirstResponder, field.window != nil {
            field.becomeFirstResponder()
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator(text: $text) }

    final class Coordinator: NSObject, UITextFieldDelegate {
        var text: Binding<String>
        var isFocused: Binding<Bool>?
        init(text: Binding<String>) { self.text = text }

        func textFieldDidBeginEditing(_ field: UITextField) {
            if isFocused?.wrappedValue == false { isFocused?.wrappedValue = true }
        }

        func textFieldDidEndEditing(_ field: UITextField) {
            if isFocused?.wrappedValue == true { isFocused?.wrappedValue = false }
        }

        func textField(_ field: UITextField, shouldChangeCharactersIn range: NSRange,
                       replacementString string: String) -> Bool {
            let current = field.text ?? ""
            guard let swiftRange = Range(range, in: current) else { return true }
            let proposed = current.replacingCharacters(in: swiftRange, with: string)
            let formatted = PhoneFormat.afterEdit(from: current, to: proposed, deleting: string.isEmpty)
            field.text = formatted
            text.wrappedValue = formatted
            // The cursor goes to the end, where a phone number is typed.
            let end = field.endOfDocument
            field.selectedTextRange = field.textRange(from: end, to: end)
            return false
        }
    }
}

extension PhoneFormat {
    /// The text after an edit, formatted. Deleting only a ")" or "-" deletes the digit before it
    /// too, so the formatting never gets in the way of backspacing.
    static func afterEdit(from old: String, to new: String, deleting: Bool) -> String {
        let digits = { (s: String) in s.filter { ("0"..."9").contains($0) } }
        var input = new
        if deleting, !new.hasPrefix("+"), digits(new) == digits(old), !digits(new).isEmpty {
            input = String(digits(new).dropLast())
        }
        return asTyped(input)
    }

    /// Whether to show the "enter a 10-digit number" hint: only once the text can't become a
    /// number by typing more (too many digits, or letters), not while it's still being typed.
    static func isHopeless(_ text: String) -> Bool {
        guard PhoneNumber(text) == nil else { return false }
        let plain = PhoneNumber.plain(text).trimmingCharacters(in: .whitespaces)
        if plain.hasPrefix("+") { return plain.dropFirst().filter(\.isNumber).count > 15 }
        let allowed: Set<Character> = [" ", "-", ".", "(", ")"]
        guard plain.allSatisfy({ ("0"..."9").contains($0) || allowed.contains($0) }) else { return true }
        let digits = plain.filter { ("0"..."9").contains($0) }
        // A full-length number that still isn't valid (an area code starting with 0 or 1), or too long.
        return digits.count >= (digits.first == "1" ? 11 : 10)
    }
}
