import SwiftUI
import UIKit

// MARK: - Join with invite

struct JoinInviteView: View {
    @Environment(AppStore.self) private var store
    var onFinish: () -> Void

    @State private var code = ""
    @State private var showMeet = false
    @State private var invalid = false
    @State private var joinAttempts = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var normalizedCode: String {
        let trimmed = code.trimmingCharacters(in: .whitespacesAndNewlines)
        return (trimmed.split(separator: "/").last.map(String.init) ?? trimmed).uppercased()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Join with an invite").boubaFont(.largeTitle)
                Text("Paste the link the owner sent you, or type the 6-character code.")
                    .font(.boubaSecondary(.body))
                    .foregroundStyle(Color.textSecondary)
            }

            TextField("bouba.app/join/…", text: $code)
                .textInputAutocapitalization(.characters)
                .autocorrectionDisabled()
                .fieldStyle()
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .strokeBorder(invalid ? Color.red : Color.clear, lineWidth: 1.5)
                )
                // A wrong code shakes the field once, alongside the error haptic. Reduce Motion keeps
                // the red outline and haptic and drops the shake.
                .keyframeAnimator(initialValue: 0.0, trigger: joinAttempts) { view, x in
                    view.offset(x: invalid && !reduceMotion ? x : 0)
                } keyframes: { _ in
                    CubicKeyframe(-8, duration: 0.06)
                    CubicKeyframe(8, duration: 0.06)
                    CubicKeyframe(-5, duration: 0.06)
                    CubicKeyframe(5, duration: 0.06)
                    CubicKeyframe(0, duration: 0.06)
                }

            HStack(spacing: 10) {
                Button("Paste", icon: "paste-line") {
                    code = UIPasteboard.general.string ?? ""
                }
                .font(.bouba(.subhead, .semibold))
                .buttonStyle(.glass)
                .tint(Color.primary)

                Button("Use demo code") { code = "bouba.app/join/FX7K2Q" }
                    .font(.bouba(.subhead, .semibold))
                    .buttonStyle(.glass)
                    .tint(Color.primary)
            }

            if invalid {
                Text("Enter the 6-character code from your invite, like FX7K2Q.")
                    .font(.bouba(.footnote))
                    .foregroundStyle(Color.dangerText)
            }

            Spacer()

            PrimaryButton(title: "Join", haptic: nil) {
                joinAttempts += 1
                if normalizedCode.count == 6 {
                    invalid = false
                    // During onboarding the intro opens as a modal from the root; joining
                    // another pet later pushes it inside the join sheet.
                    if store.hasOnboarded { showMeet = true } else { store.showingMeet = true }
                } else {
                    invalid = true
                }
            }
            .disabled(code.isEmpty)
            // Joining feels like any primary step; a bad code gets the error haptic instead, never both.
            .boubaFeedback(trigger: joinAttempts) { _, _ in invalid ? .boubaError : .boubaPrimary }
        }
        .padding(24)
        .background(OnboardingBackground())
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $showMeet) {
            MeetThePetView(onFinish: onFinish)
                .navigationBarBackButtonHidden()
        }
    }
}

// MARK: - Meet the pet (a stack of cards new caretakers flip through)

struct MeetThePetView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var onFinish: () -> Void

    @State private var page = 0
    @State private var drag: CGFloat = 0
    /// True while the drag is far enough to flip; the haptic fires as it turns on.
    @State private var pastThreshold = false

    private let pageCount = 5
    private let threshold: CGFloat = 90
    private let flip = Animation.spring(duration: 0.4, bounce: 0)

    var body: some View {
        // The invite in this prototype always points at the sample pet.
        let pet = store.pets[0]

        VStack(spacing: 0) {
            // An invisible copy of every card sets the stack's height to the tallest one;
            // the real cards are laid over it.
            ZStack {
                ForEach(0..<pageCount, id: \.self) { cardContent($0, pet: pet) }
            }
            .environment(\.meetCardMeasuring, true)
            .hidden()
            .accessibilityHidden(true)
            .overlay {
                ZStack {
                    // Only the cards near the top of the stack are drawn.
                    ForEach(max(page - 1, 0)..<min(page + 3, pageCount), id: \.self) { index in
                        card(index, pet: pet)
                            .zIndex(Double(pageCount - index))
                    }
                }
            }
            // The two cards peeking below add 28pt. Keep that room inside the layout (rather than
            // nudging the stack with an offset) so the peeking cards never slide under the button.
            .padding(.bottom, 28)
            .padding(.horizontal, 32)
            .padding(.vertical, 12)
            .frame(maxHeight: .infinity)

            HStack(spacing: 12) {
                backButton
                PrimaryButton(title: page == pageCount - 1 ? "Done" : "Next") {
                    if page < pageCount - 1 {
                        withAnimation(flip) { page += 1 }
                    } else {
                        store.joinAsCaretaker()
                        onFinish()
                    }
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 12)
        }
        .background(Color.pageBackground.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden()
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button(role: .close) { dismiss() }
            }
            ToolbarItem(placement: .principal) {
                Text("Meet \(pet.name)").font(.bouba(.body, .semibold))
            }
        }
        .boubaFeedback(trigger: pastThreshold) { _, crossed in crossed ? .boubaSelect : nil }
    }

    /// Back one card. Stays in place on the first card (dimmed) so the Next button never changes width.
    private var backButton: some View {
        Button {
            withAnimation(flip) { page -= 1 }
        } label: {
            Text("Back")
                .font(.bouba(.title3))
                .foregroundStyle(.primary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 6)
        }
        .buttonStyle(.glass)
        .controlSize(.large)
        .disabled(page == 0)
        .accessibilityLabel("Previous card")
    }

    /// Where this card sits in the stack, e.g. "2/5".
    private func progressPill(_ index: Int) -> some View {
        Text("\(index + 1)/\(pageCount)")
            .font(.bouba(.footnote, .semibold))
            .monospacedDigit()
            .foregroundStyle(Color.textSecondary)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(Color.fieldFill, in: Capsule())
            .padding(16)
            .accessibilityLabel("Card \(index + 1) of \(pageCount)")
    }

    // MARK: Stack

    @ViewBuilder
    private func card(_ index: Int, pet: Pet) -> some View {
        let isTop = index == page
        let isGone = index < page
        // As the top card is dragged away, the cards beneath rise toward its place, so the next
        // card is already settling in when the flip lands.
        let progress = min(abs(drag) / threshold, 1)
        let depth = max(CGFloat(index - page) - (isTop || isGone ? 0 : progress), 0)

        cardContent(index, pet: pet)
        .overlay(alignment: .bottomTrailing) { progressPill(index) }
        // Cards underneath sit a little smaller and peek out below the top one.
        .scaleEffect(isGone || isTop ? 1 : 1 - 0.05 * depth, anchor: .bottom)
        .offset(y: isGone || isTop ? 0 : 14 * depth)
        .opacity(depth > 2 ? 0 : 1)
        // The top card follows the finger; flipped cards wait off to the left.
        .offset(x: isTop ? drag : (isGone && !reduceMotion ? -600 : 0))
        .rotationEffect(.degrees(isTop ? Double(drag / 22) : (isGone && !reduceMotion ? -18 : 0)), anchor: .bottom)
        .opacity(isGone ? 0 : 1)
        .allowsHitTesting(isTop)
        .accessibilityHidden(!isTop)
        .simultaneousGesture(isTop ? dragGesture : nil)
        .accessibilityAction(named: "Previous card") {
            guard page > 0 else { return }
            withAnimation(flip) { page -= 1 }
        }
    }

    @ViewBuilder
    private func cardContent(_ index: Int, pet: Pet) -> some View {
        switch index {
        case 0: introCard(pet)
        case 1: routineCard(pet)
        case 2: mustKnowCard(pet)
        case 3: homeCard(pet)
        default: emergencyCard(pet)
        }
    }

    /// Swipe left for the next card, right to go back one.
    private var dragGesture: some Gesture {
        DragGesture(minimumDistance: 12)
            .onChanged { value in
                guard abs(value.translation.width) > abs(value.translation.height) || drag != 0 else { return }
                let dx = value.translation.width
                let canGo = dx < 0 ? page < pageCount - 1 : page > 0
                // Rubber-band when there's nothing to flip to.
                drag = canGo ? dx : dx * 0.25
                pastThreshold = canGo && abs(dx) > threshold
            }
            .onEnded { value in
                let dx = value.predictedEndTranslation.width
                withAnimation(flip) {
                    if pastThreshold || (abs(dx) > threshold * 2 && abs(drag) > threshold / 2) {
                        if dx < 0, page < pageCount - 1 { page += 1 }
                        else if dx > 0, page > 0 { page -= 1 }
                    }
                    drag = 0
                }
                pastThreshold = false
            }
    }

    // MARK: Cards

    private func introCard(_ pet: Pet) -> some View {
        MeetCard(title: "Hi, I'm \(pet.name)!") {
            // A tall photo across the card's full width.
            Color.clear
                .frame(height: 280)
                .frame(maxWidth: .infinity)
                .overlay {
                    if let photo = pet.photo {
                        Image(uiImage: photo).resizable().scaledToFill()
                    } else {
                        pet.color
                            .overlay {
                                Image(pet.species.symbol)
                                    .font(.system(size: 64, weight: .semibold))
                                    .foregroundStyle(.white)
                            }
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .accessibilityLabel("Photo of \(pet.name)")
                .padding(.vertical, 4)
            VStack(alignment: .leading, spacing: 4) {
                Text(pet.subtitle)
                    .font(.bouba(.body, .semibold))
                if let personality = pet.notes.first {
                    Text(personality.body)
                        .font(.boubaSecondary(.body))
                        .foregroundStyle(Color.textSecondary)
                }
            }
        }
    }

    private func routineCard(_ pet: Pet) -> some View {
        MeetCard(title: "Here's my routine") {
            ForEach(pet.tasks.sorted { $0.minutesOfDay < $1.minutesOfDay }.prefix(7)) { task in
                HStack(spacing: 12) {
                    IconTile(kind: task.kind, size: 32)
                    Text(task.title).font(.bouba(.subhead, .semibold)).lineLimit(1)
                    Spacer(minLength: 4)
                    Text(task.timeString).font(.boubaSecondary(.subhead)).foregroundStyle(Color.textSecondary)
                }
            }
        }
    }

    private func mustKnowCard(_ pet: Pet) -> some View {
        MeetCard(title: "The important stuff") {
            ForEach(pet.tasks.filter(\.isTimeSensitive)) { task in
                HStack(alignment: .top, spacing: 12) {
                    IconTile(kind: task.kind, size: 32)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(task.title) · \(task.timeString)").font(.bouba(.subhead, .semibold))
                        if !task.instructions.isEmpty {
                            Text(task.instructions).font(.boubaSecondary(.subhead)).foregroundStyle(Color.textSecondary).lineLimit(3)
                        }
                    }
                }
            }
            if !pet.mustNotEat.isEmpty {
                Text("Never feed me").font(.bouba(.subhead, .semibold)).padding(.top, 4)
                FlowLayout {
                    ForEach(pet.mustNotEat, id: \.self) { Tag(text: $0, color: .dangerText, symbol: "cross-circle") }
                }
            }
        }
    }

    private func homeCard(_ pet: Pet) -> some View {
        let home = store.home(for: pet)
        return MeetCard(title: "Where I live") {
            KeyValueRow(symbol: "map-pin", label: "Address", value: home.address, copyable: true)
            KeyValueRow(symbol: "door-closed", label: "Entry", value: home.entry)
            KeyValueRow(symbol: "lock", label: "Lockbox code", value: home.code, secret: true)
            if !home.wifiName.isEmpty {
                KeyValueRow(symbol: "wifi", label: "Wi-Fi · \(home.wifiName)", value: home.wifiPassword, secret: true, copyable: true)
            }
        }
    }

    private func emergencyCard(_ pet: Pet) -> some View {
        MeetCard(title: "If something's wrong") {
            HStack(alignment: .top, spacing: 12) {
                Image(pet.vet.permission.symbol)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Color.onGreenTint)
                VStack(alignment: .leading, spacing: 2) {
                    Text(pet.vet.permission.label).font(.bouba(.subhead, .semibold))
                    Text(pet.vet.permission.detail).font(.boubaSecondary(.subhead))
                }
                .foregroundStyle(Color.onGreenTint)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.boubaGreen.opacity(0.1), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            KeyValueRow(symbol: "cross-box", label: "Vet", value: "\(pet.vet.clinic)\n\(pet.vet.phone)")
            if !pet.vet.address.isEmpty {
                KeyValueRow(symbol: "map-pin", label: "Clinic address", value: pet.vet.address, copyable: true)
            }
            if !pet.medical.isEmpty {
                KeyValueRow(symbol: "pill", label: "Medical notes", value: pet.medical)
            }
        }
    }
}

extension EnvironmentValues {
    /// Set on the invisible copy of the stack that only measures card heights.
    @Entry var meetCardMeasuring = false
}

private struct MeetCard<Content: View>: View {
    let title: String
    @ViewBuilder var content: Content
    @Environment(\.meetCardMeasuring) private var measuring

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 32, style: .continuous)
        let stack = VStack(alignment: .leading, spacing: 14) {
            Text(title).boubaFont(.title)
            content
        }
        .padding(22)
        // Room at the bottom for the progress pill in the corner.
        .padding(.bottom, 40)
        .frame(maxWidth: .infinity, alignment: .leading)

        if measuring {
            stack
        } else {
            chrome(stack, shape: shape)
        }
    }

    /// Scrolls only if the card is taller than the space left on screen.
    private func chrome(_ stack: some View, shape: RoundedRectangle) -> some View {
        ScrollView { stack }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
        .clipShape(shape)
        // The same lifted look as the Activity task cards.
        .layeredShadow(shape)
    }
}
