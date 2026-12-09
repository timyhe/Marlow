import SwiftUI
import Combine

// MARK: - Phone number

struct PhoneEntryView: View {
    @Environment(AppStore.self) private var store
    @Binding var path: [OnboardingRoute]

    /// The number just signed out of, after Back from the name screen, to fill in again.
    var initialNumber = ""

    @State private var text = ""
    @State private var sending = false
    @State private var error: String?
    @State private var focused = false

    private var digits: String { String(text.filter(\.isNumber).prefix(10)) }
    private var phone: PhoneNumber? { digits.count == 10 ? PhoneNumber(digits) : nil }

    private func send() {
        guard let phone, !sending else { return }
        sending = true
        error = nil
        Task {
            do {
                try await store.sendCode(to: phone)
                path.append(.verify(phone))
            } catch {
                self.error = error.localizedDescription
                Haptics.play(.marlowError)
            }
            sending = false
        }
    }

    /// Formats up to 10 digits as (555) 555-5555.
    static func format(_ digits: String) -> String {
        let d = Array(digits.prefix(10))
        switch d.count {
        case 0: return ""
        case 1...3: return "(\(String(d))"
        case 4...6: return "(\(String(d[0..<3]))) \(String(d[3...]))"
        default: return "(\(String(d[0..<3]))) \(String(d[3..<6]))-\(String(d[6...]))"
        }
    }

    var body: some View {
        OnboardingPage("What's your number?",
                       subtitle: "We'll text you a code to sign in. No passwords to remember.",
                       error: error) {
            SignInPhoneField(text: $text, focused: $focused) { error = nil }
        } footer: {
            PrimaryButton(title: "Send code", isLoading: sending, action: send)
                .disabled(phone == nil)
        }
        .onAppear {
            // This screen can already be in the stack from before the sign-out, so fill it in as it reappears.
            if text.isEmpty { text = initialNumber }
        }
        // Raise the keyboard once the push has landed. Bringing it up mid-transition stalls the push (badly on
        // first launch, when the keyboard has to load) and slides the keyboard in sideways behind the button.
        .onPushSettled { focused = true }
    }
}

// MARK: - Phone field

/// The +1 badge and a 10-digit number field shown as (555) 555-5555. Used to sign in and to change
/// the number from Edit profile. `text` holds raw digits only.
///
/// A real UIKit field showing the formatted number, so selecting, the caret and copy and paste all
/// line up with what's on screen. (It used to be a hidden SwiftUI field of raw digits with the number
/// drawn on top, which made selection highlight the wrong characters.)
struct SignInPhoneField: View {
    @Binding var text: String
    @Binding var focused: Bool
    /// Runs on every edit, e.g. to clear an error.
    var onEdit: () -> Void = {}

    var body: some View {
        HStack(spacing: 10) {
            Text("🇺🇸 +1")
                .font(.marlow(.title3))
                .fieldStyle()

            FormattedPhoneTextField(digits: $text, isFocused: $focused, onEdit: onEdit)
                // Pinned to the line height, so the field doesn't grow as editing starts.
                .frame(height: ceil(FormattedPhoneTextField.font.lineHeight))
                .fieldStyle()
                // The padding round the field focuses it too. Simultaneous, so the field's own taps
                // (placing the caret, selecting) still go through.
                .contentShape(Rectangle())
                .simultaneousGesture(TapGesture().onEnded { focused = true })
        }
    }
}

/// The phone number as typed, formatted as it goes. Keeps the caret after the same digit through
/// each reformat, so editing in the middle works. Deleting only a ")", " " or "-" deletes the digit
/// before it, so the formatting never blocks backspacing.
private struct FormattedPhoneTextField: UIViewRepresentable {
    @Binding var digits: String
    @Binding var isFocused: Bool
    var onEdit: () -> Void

    static var font: UIFont {
        AlloFont.uiFont(size: MarlowTextStyle.title3.size, weight: AlloFont.value(for: MarlowTextStyle.title3.defaultWeight))
    }

    func makeUIView(context: Context) -> UITextField {
        let field = UITextField()
        field.delegate = context.coordinator
        // The number pad, the same keyboard as the code screen, so the code field can take over during
        // the push without the keyboard swapping layouts. The +1 sits beside the field, so no + key.
        field.keyboardType = .numberPad
        field.textContentType = .telephoneNumber
        field.font = Self.font
        field.adjustsFontForContentSizeCategory = false
        field.textColor = UIColor(Color.ink)
        field.tintColor = UIColor(Color.ink)
        field.attributedPlaceholder = NSAttributedString(string: "(555) 555-5555", attributes: [
            .foregroundColor: UIColor(Color.textSecondary),
            .font: Self.font,
        ])
        field.setContentHuggingPriority(.defaultLow, for: .horizontal)
        field.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        field.text = PhoneEntryView.format(digits)
        return field
    }

    func updateUIView(_ field: UITextField, context: Context) {
        context.coordinator.parent = self
        let shown = PhoneEntryView.format(String(digits.filter(\.isNumber).prefix(10)))
        if field.text != shown { field.text = shown }
        if isFocused, !field.isFirstResponder, field.window != nil {
            field.becomeFirstResponder()
        } else if !isFocused, field.isFirstResponder {
            field.resignFirstResponder()
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator(parent: self) }

    final class Coordinator: NSObject, UITextFieldDelegate {
        var parent: FormattedPhoneTextField
        init(parent: FormattedPhoneTextField) { self.parent = parent }

        func textFieldDidBeginEditing(_ field: UITextField) {
            if !parent.isFocused { parent.isFocused = true }
        }

        func textFieldDidEndEditing(_ field: UITextField) {
            if parent.isFocused { parent.isFocused = false }
        }

        func textField(_ field: UITextField, shouldChangeCharactersIn range: NSRange,
                       replacementString string: String) -> Bool {
            let current = field.text ?? ""
            guard let swiftRange = Range(range, in: current) else { return false }
            let isDigit = { (c: Character) in ("0"..."9").contains(c) }

            var before = String(current[..<swiftRange.lowerBound]).filter(isDigit)
            let after = String(current[swiftRange.upperBound...]).filter(isDigit)
            let removed = String(current[swiftRange]).filter(isDigit)
            let inserted = string.filter(isDigit)

            // Backspacing over only formatting deletes the digit before it instead.
            if string.isEmpty, removed.isEmpty, !before.isEmpty { before.removeLast() }

            var all = before + inserted + after
            var caretDigits = before.count + inserted.count
            // Autofill or paste drops in a whole number at once, often with its country code
            // ("+1 (555) 555-5555"). The +1 sits beside the field, so keep the last 10 digits.
            // Typed one at a time, an 11th digit is just ignored.
            if all.count > 10 {
                if inserted.count > 1 {
                    let drop = all.count - 10
                    all = String(all.suffix(10))
                    caretDigits = max(caretDigits - drop, 0)
                } else {
                    return false
                }
            }
            caretDigits = min(caretDigits, all.count)

            let formatted = PhoneEntryView.format(all)
            field.text = formatted
            parent.digits = all
            parent.onEdit()

            // The caret goes after the same number of digits as before, past any formatting there.
            var offset = 0, seen = 0
            for c in formatted {
                if seen == caretDigits { break }
                offset += 1
                if isDigit(c) { seen += 1 }
            }
            if let position = field.position(from: field.beginningOfDocument, offset: offset) {
                field.selectedTextRange = field.textRange(from: position, to: position)
            }
            return false
        }
    }
}

// MARK: - Verification code

struct VerifyCodeView: View {
    @Environment(AppStore.self) private var store
    let phone: PhoneNumber
    @Binding var path: [OnboardingRoute]
    /// Set when confirming a new number from Edit profile instead of signing in; runs once it's changed.
    var changingPhone: (() -> Void)? = nil

    @State private var code = ""
    @State private var verifying = false
    @State private var error: String?
    @State private var secondsLeft = 30
    @State private var resent = false
    /// True from the start: the code field takes the keyboard over from the phone field as the screen is
    /// pushed, so it stays up the whole way instead of dropping and popping back in.
    @State private var focused = true
    @Namespace private var cursor
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let length = 6
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        OnboardingPage(title: Text("Enter the code"), subtitle: Text("Sent to \(phone.formatted)"),
                       back: changingPhone == nil ? .pop : .system, error: error) {
            ZStack {
                // Hidden field drives the boxes and supports SMS autofill. UIKit underneath: a
                // SwiftUI field fed six digits in a burst (as autofill does) sometimes never
                // reported the last one, and the code sat complete without submitting.
                OneTimeCodeField(code: $code, length: length, isFocused: $focused) { complete in
                    error = nil
                    verify(complete)
                }
                .frame(height: 1)
                .opacity(0.01)

                HStack(spacing: 10) {
                    ForEach(0..<length, id: \.self) { index in
                        digitBox(index)
                    }
                }
                // The outline slides to the next box as each digit lands.
                .animation(reduceMotion ? nil : .spring(duration: 0.25, bounce: 0), value: code.count)
                .contentShape(Rectangle())
                .onTapGesture { focused = true }
            }

            Group {
                if secondsLeft > 0 {
                    Text(resent ? "New code sent. Resend again in \(secondsLeft)s" : "Resend code in \(secondsLeft)s")
                        .monospacedDigit()
                        .foregroundStyle(Color.textSecondary)
                } else {
                    Button("Resend code") {
                        resent = true
                        secondsLeft = 30
                        code = ""
                        error = nil
                        Task {
                            do {
                                if changingPhone == nil { try await store.sendCode(to: phone) }
                                else { try await store.requestPhoneChange(to: phone) }
                            }
                            catch { self.error = error.localizedDescription }
                        }
                    }
                    .font(.marlow(.subhead, .semibold))
                    .foregroundStyle(Color.marlowOrangeText)
                }
            }
            .font(.marlowSecondary(.body))
        } footer: {
            // Stays above the keyboard. The code verifies itself once all digits are in,
            // so the button only shows progress and never needs a tap.
            PrimaryButton(title: verifying ? "Verifying…" : "Continue", isLoading: verifying, haptic: nil) {
                verify(code)
            }
            .disabled(code.count < length || verifying)
        }
        .onReceive(timer) { _ in
            if secondsLeft > 0 { secondsLeft -= 1 }
        }
        // The code submits itself on the last digit, so that moment carries the primary haptic.
        .marlowFeedback(trigger: verifying) { _, new in new ? .marlowPrimary : nil }
    }

    private func digitBox(_ index: Int) -> some View {
        let chars = Array(code)
        let char = index < chars.count ? String(chars[index]) : ""
        let isCurrent = focused && index == min(chars.count, length - 1) && !verifying
        let shape = RoundedRectangle(cornerRadius: 16, style: .continuous)
        return ZStack {
            if !char.isEmpty {
                // Each digit flicks in: up from a little below, from small to full size, with a touch of overshoot.
                Text(char)
                    .marlowFont(.title)
                    .transition(reduceMotion ? .opacity : .asymmetric(
                        insertion: .scale(scale: 0.4).combined(with: .offset(y: 10)).combined(with: .opacity),
                        removal: .identity))
            }
        }
        .animation(reduceMotion ? nil : .spring(duration: 0.28, bounce: 0.35), value: char)
        .frame(maxWidth: .infinity)
        .frame(height: 64)
        .background(Color.fieldFill, in: shape)
        .overlay {
            // One outline shared by all the boxes, so it slides between them instead of jumping.
            if isCurrent {
                shape.strokeBorder(Color.marlowOrange, lineWidth: 2)
                    .matchedGeometryEffect(id: "cursor", in: cursor)
            }
        }
    }

    private func verify(_ code: String) {
        guard !verifying, code.count == length else { return }
        verifying = true
        error = nil
        Task {
            do {
                if let changingPhone {
                    try await store.confirmPhoneChange(to: phone, code: code)
                    changingPhone()
                    return   // stays verifying through the pop, so the button doesn't flash orange
                }
                try await store.verify(phone, code: code)
                Haptics.play(.marlowPrimary)
                // Someone with pets goes straight in; everyone else confirms their name first.
                if store.canSkipOnboarding {
                    // "Signed in" only for someone returning to their pets; a new account carries on into setup without it.
                    store.announceSignIn()
                    // Let go of the keyboard before the whole onboarding stack slides away. Swapping the
                    // root out while the code field was still first responder froze the slide halfway,
                    // with the number pad stuck over the app.
                    focused = false
                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder),
                                                    to: nil, from: nil, for: nil)
                    store.finishedOnboarding = true
                } else {
                    path.append(.name)
                }
            } catch {
                self.error = error.localizedDescription
                self.code = ""
                Haptics.play(.marlowError)
            }
            verifying = false
        }
    }
}

/// The code screen's hidden input: a number pad that accepts up to `length` digits, offers the
/// texted code above the keyboard, and calls `onComplete` with the code in the same step the last
/// digit lands.
private struct OneTimeCodeField: UIViewRepresentable {
    @Binding var code: String
    let length: Int
    @Binding var isFocused: Bool
    var onComplete: (String) -> Void

    func makeUIView(context: Context) -> CodeTextField {
        let field = CodeTextField()
        field.wantsFocus = isFocused
        field.keyboardType = .numberPad
        field.textContentType = .oneTimeCode
        field.delegate = context.coordinator
        field.tintColor = .clear
        field.textColor = .clear
        return field
    }

    func updateUIView(_ field: CodeTextField, context: Context) {
        context.coordinator.parent = self
        if field.text != code { field.text = code }
        field.wantsFocus = isFocused
        if isFocused && !field.isFirstResponder {
            if field.window != nil { field.becomeFirstResponder() }
        } else if !isFocused && field.isFirstResponder {
            field.resignFirstResponder()
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator(parent: self) }

    /// Takes the keyboard the moment it joins the window, as the push starts. The phone field's
    /// number pad then passes straight to this one. Waiting a run loop let it drop and rise again mid-push.
    final class CodeTextField: UITextField {
        var wantsFocus = false
        override func didMoveToWindow() {
            super.didMoveToWindow()
            if wantsFocus, window != nil, !isFirstResponder { becomeFirstResponder() }
        }
    }

    final class Coordinator: NSObject, UITextFieldDelegate {
        var parent: OneTimeCodeField
        init(parent: OneTimeCodeField) { self.parent = parent }

        func textField(_ field: UITextField, shouldChangeCharactersIn range: NSRange,
                       replacementString string: String) -> Bool {
            let current = field.text ?? ""
            guard let swiftRange = Range(range, in: current) else { return false }
            let proposed = current.replacingCharacters(in: swiftRange, with: string)
            let clean = String(proposed.filter { ("0"..."9").contains($0) }.prefix(parent.length))
            field.text = clean
            parent.code = clean
            if clean.count == parent.length { parent.onComplete(clean) }
            return false
        }

        func textFieldDidBeginEditing(_ field: UITextField) { parent.isFocused = true }
        // Without this, focus stayed true after the keyboard went away, and the next update raised it again.
        func textFieldDidEndEditing(_ field: UITextField) {
            if parent.isFocused { parent.isFocused = false }
        }
    }
}

// MARK: - Your name

/// Asked right after sign-in, before anything about the pet, so the app can greet and credit them.
/// Someone invited by an owner sees the name the owner typed, to confirm or fix.
struct NameEntryView: View {
    @Environment(AppStore.self) private var store
    @Binding var path: [OnboardingRoute]
    /// Back from here. Signed in by now, so there's no going back to the code: it signs out to the phone screen.
    var onBack: () -> Void

    @State private var name = ""
    @State private var saving = false
    @State private var error: String?
    @FocusState private var focused: Bool

    private var trimmed: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        OnboardingPage("What's your name?", subtitle: "It's how owners and sitters will see you.",
                       back: .action { focused = false; onBack() }, error: error) {
            TextField("", text: $name)
                .textContentType(.givenName)
                .textInputAutocapitalization(.words)
                .autocorrectionDisabled()
                .focused($focused)
                .submitLabel(.continue)
                .onSubmit(save)
                .steadyField("Your name", isEmpty: name.isEmpty, style: .title3)
                .fieldStyle()
        } footer: {
            PrimaryButton(title: "Continue", isLoading: saving, action: save)
                .disabled(trimmed.isEmpty)
        }
        .onAppear {
            if name.isEmpty { name = store.myName }
        }
        // Once the push or pop has landed, as on the phone screen: a keyboard raised mid-transition stalls it,
        // slides in sideways behind the button, and coming back from the choice it left Continue hidden behind it.
        .onPushSettled { focused = true }
    }

    private func save() {
        guard !trimmed.isEmpty, !saving else { return }
        saving = true
        error = nil
        Task {
            do {
                try await store.updateProfile(name: trimmed, photo: nil)
                focused = false
                if store.pets.isEmpty {
                    path.append(.choice)
                } else {
                    store.finishedOnboarding = true
                }
            } catch {
                self.error = error.localizedDescription
            }
            saving = false
        }
    }
}
