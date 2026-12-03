import SwiftUI

// MARK: - Phone number

struct PhoneEntryView: View {
    @Binding var path: [OnboardingRoute]

    @State private var text = ""
    @FocusState private var focused: Bool

    private var digits: String { String(text.filter(\.isNumber).prefix(10)) }
    private var isValid: Bool { digits.count == 10 }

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
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 6) {
                Text("What's your number?").boubaFont(.largeTitle)
                Text("We'll text you a code to sign in. No passwords to remember.")
                    .font(.boubaSecondary(.body))
                    .foregroundStyle(Color.textSecondary)
            }

            PhoneNumberField(text: $text, focused: $focused)

            Spacer()

            PrimaryButton(title: "Send code") {
                path.append(.verify(digits))
            }
            .disabled(!isValid)
        }
        .padding(24)
        .background(OnboardingBackground())
        .navigationBarTitleDisplayMode(.inline)
        .task {
            // Raise the keyboard once the push has landed. Bringing it up mid-transition
            // stalls the push, badly on first launch when the keyboard has to load.
            try? await Task.sleep(for: .milliseconds(400))
            focused = true
        }
    }
}

// MARK: - Phone field

/// The +1 badge and a 10-digit number field drawn as (555) 555-5555. Used to sign in and to change
/// the number from Edit profile. `text` holds raw digits only.
struct PhoneNumberField: View {
    @Binding var text: String
    var focused: FocusState<Bool>.Binding

    private var digits: String { String(text.filter(\.isNumber).prefix(10)) }

    var body: some View {
        HStack(spacing: 10) {
            Text("🇺🇸 +1")
                .font(.bouba(.title3))
                .fieldStyle()

            // The field holds raw digits (rewriting it while typing drops keystrokes);
            // the formatted number is drawn on top.
            ZStack(alignment: .leading) {
                TextField("", text: $text)
                    .keyboardType(.phonePad)
                    .textContentType(.telephoneNumber)
                    .focused(focused)
                    .foregroundStyle(.clear)
                    .tint(.clear)
                    .onChange(of: text) { oldValue, newValue in
                        // Only rewrite on overflow, so normal typing is never interrupted.
                        let all = newValue.filter(\.isNumber)
                        // Autofill or paste drops in a whole number at once, often with its
                        // country code ("+1 (555) 555-5555"). The +1 sits beside the field, so keep
                        // the last 10 digits. Typed one at a time, an 11th digit is just ignored.
                        let pasted = newValue.count - oldValue.count > 1
                        let clean = String(pasted && all.count > 10 ? all.suffix(10) : all.prefix(10))
                        if clean != newValue { text = clean }
                    }
                HStack(spacing: 1) {
                    Text(digits.isEmpty ? "" : PhoneEntryView.format(digits))
                    if focused.wrappedValue {
                        Capsule().fill(Color.ink).frame(width: 2, height: 24)
                            .phaseAnimator([1.0, 0.0]) { view, phase in view.opacity(phase) }
                                animation: { _ in .easeInOut(duration: 0.5) }
                    }
                    if digits.isEmpty {
                        Text("(555) 555-5555").foregroundStyle(Color.textSecondary)
                    }
                }
                .allowsHitTesting(false)
            }
            .font(.bouba(.title3))
            .contentShape(Rectangle())
            .onTapGesture { focused.wrappedValue = true }
            .fieldStyle()
        }
    }
}

// MARK: - Verification code

struct VerifyCodeView: View {
    /// The number the code went to, as 10 digits.
    let phone: String
    /// Runs once the code is accepted.
    let onVerified: () -> Void

    @State private var code = ""
    @State private var verifying = false
    @State private var secondsLeft = 30
    @State private var resent = false
    @FocusState private var focused: Bool
    @Namespace private var cursor
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let length = 6
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Enter the code").boubaFont(.largeTitle)
                Text("Sent to +1 \(PhoneEntryView.format(phone))")
                    .font(.boubaSecondary(.body))
                    .foregroundStyle(Color.textSecondary)
            }

            ZStack {
                // Hidden field drives the boxes and supports SMS autofill.
                TextField("", text: $code)
                    .keyboardType(.numberPad)
                    .textContentType(.oneTimeCode)
                    .focused($focused)
                    .opacity(0.01)
                    .onChange(of: code) { _, newValue in
                        let clean = String(newValue.filter(\.isNumber).prefix(length))
                        if clean != newValue { code = clean }
                        if clean.count == length { verify() }
                    }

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
                    }
                    .font(.bouba(.subhead, .semibold))
                    .foregroundStyle(Color.boubaOrangeText)
                }
            }
            .font(.boubaSecondary(.body))

            Spacer()

            // Stays above the keyboard. The code verifies itself once all digits are in,
            // so the button only shows progress and never needs a tap.
            PrimaryButton(title: verifying ? "Verifying…" : "Continue", isLoading: verifying, haptic: nil) {
                verify()
            }
            .disabled(code.count < length || verifying)
        }
        .padding(24)
        .background(OnboardingBackground())
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            // Coming back from the next screen: start over with a fresh code.
            if verifying { verifying = false; code = "" }
            focused = true
        }
        .onReceive(timer) { _ in
            if secondsLeft > 0 { secondsLeft -= 1 }
        }
        // The code submits itself on the last digit, so that moment carries the primary haptic.
        .boubaFeedback(trigger: verifying) { _, new in new ? .boubaPrimary : nil }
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
                    .boubaFont(.title)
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
                shape.strokeBorder(Color.boubaOrange, lineWidth: 2)
                    .matchedGeometryEffect(id: "cursor", in: cursor)
            }
        }
    }

    private func verify() {
        guard !verifying else { return }
        verifying = true
        Task {
            try? await Task.sleep(for: .seconds(0.8))
            // Stay in the verifying state through the push. Clearing it first re-enabled the
            // button (the code is complete), flashing it orange for a frame. Reset in onAppear instead.
            onVerified()
        }
    }
}

// MARK: - Your name

/// Asked right after sign-in, before anything about the pet, so the app can greet and credit them.
struct NameEntryView: View {
    @Binding var path: [OnboardingRoute]

    @State private var name = ""
    @FocusState private var focused: Bool

    private var trimmed: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 6) {
                Text("What's your name?").boubaFont(.largeTitle)
                Text("It's how owners and sitters will see you.")
                    .font(.boubaSecondary(.body))
                    .foregroundStyle(Color.textSecondary)
            }

            TextField("Your name", text: $name)
                .textContentType(.givenName)
                .textInputAutocapitalization(.words)
                .autocorrectionDisabled()
                .focused($focused)
                .submitLabel(.continue)
                .onSubmit(next)
                .font(.bouba(.title3))
                .fieldStyle()

            Spacer()

            PrimaryButton(title: "Continue", action: next)
                .disabled(trimmed.isEmpty)
        }
        .padding(24)
        .background(OnboardingBackground())
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { focused = true }
    }

    private func next() {
        guard !trimmed.isEmpty else { return }
        // Not saved yet: the next step decides whether this is the owner's or the sitter's name.
        path.append(.choice(name: trimmed))
    }
}
