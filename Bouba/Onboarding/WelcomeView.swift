import SwiftUI

enum OnboardingRoute: Hashable {
    case phone, verify(PhoneNumber), name, choice, createPet, join
}

struct OnboardingBackground: View {
    var body: some View {
        Color.surface.ignoresSafeArea()
    }
}

// MARK: - Welcome / sign in

struct WelcomeView: View {
    @Environment(AppStore.self) private var store
    @State private var path: [OnboardingRoute] = []

    var body: some View {
        NavigationStack(path: $path) {
            VStack(spacing: 0) {
                Spacer()
                // The rings circle above the dog's head; the dog sits low, in front of them.
                OrbitHero {
                    SittingDog()
                        .frame(width: SittingDog.welcomeWidth)
                        .offset(y: SittingDog.welcomeDrop)
                }
                .offset(y: 40)
                Spacer()

                // Title and tagline sit right on top of the button.
                VStack(spacing: 8) {
                    // Wordmark: Black (900), 95% line height, -2% tracking.
                    Text("Bouba")
                        .font(.bouba(.display, .black))
                        .tracking(BoubaTextStyle.display.size * -0.02)
                        .lineHeight(.exact(points: AlloFont.uiFont(size: BoubaTextStyle.display.size, weight: 900).pointSize * 0.95))
                    Text("Everything your pet needs,\nin good hands.")
                        .font(.boubaSecondary(.title3))
                        .foregroundStyle(Color.textSecondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 28)

                VStack(spacing: 12) {
                    PrimaryButton(title: "Continue") {
                        path.append(store.isSignedIn ? store.nextSignUpStep : .phone)
                    }

                    Text("By continuing you agree to Bouba's Terms & Privacy Policy.")
                        .font(.boubaSecondary(.footnote))
                        .foregroundStyle(Color.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.top, 4)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 12)
            }
            // Plain background; the dog, its bowl and the button carry the brand orange.
            .background(OnboardingBackground())
            // Warm the haptic engine so the first tap doesn't pay for starting it.
            .onAppear { Haptics.prepare() }
            .navigationDestination(for: OnboardingRoute.self) { route in
                switch route {
                case .phone: PhoneEntryView(path: $path)
                case .verify(let phone): VerifyCodeView(phone: phone, path: $path)
                case .name: NameEntryView(path: $path)
                case .choice: RoleChoiceView(path: $path)
                case .createPet: CreatePetFlow()
                case .join: InvitesView()
                }
            }
        }
        // Onboarding cards don't need shadows.
        .environment(\.flatCards, true)
        // Signed in without a pet (a relaunch mid-signup, or after leaving their last pet):
        // pick up where they are instead of at the welcome screen.
        .onAppear {
            if store.isSignedIn && path.isEmpty { path = [store.nextSignUpStep] }
        }
        .onChange(of: store.isSignedIn) { _, signedIn in
            if !signedIn { path = [] }
        }
    }

}

/// Two rings of pet icons drifting in opposite directions round whatever sits in the middle.
struct OrbitHero<Center: View>: View {
    @ViewBuilder var center: Center
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private struct Orbiter {
        let symbol: String
        let color: Color
        let size: CGFloat
        let radius: CGFloat
        let phase: Double   // starting angle, radians
        let speed: Double   // radians per second; negative runs the other way
    }

    private static var purple: Color { Color(red: 0.56, green: 0.40, blue: 0.95) }

    // Inner ring drifts one way, outer ring the other.
    private let orbiters: [Orbiter] = {
        let inner: [(String, Color)] = [
            ("cat", .teal),
            ("ball", purple),
            ("fish", .blue),
            ("heart", .pink),
        ]
        let outer: [(String, Color)] = [
            ("bird", .yellow),
            ("paw", .boubaOrange),
            ("rabbit", .mint),
            ("carrot", .orange),
            ("tortoise", .green),
            ("drop", .cyan),
            ("leaf", .indigo),
        ]
        return inner.enumerated().map { i, item in
            Orbiter(symbol: item.0, color: item.1, size: 50, radius: 104,
                    phase: Double(i) / Double(inner.count) * 2 * .pi, speed: 0.22)
        } + outer.enumerated().map { i, item in
            Orbiter(symbol: item.0, color: item.1, size: 42, radius: 162,
                    phase: (Double(i) + 0.5) / Double(outer.count) * 2 * .pi, speed: -0.14)
        }
    }()

    var body: some View {
        TimelineView(.animation(paused: reduceMotion)) { context in
            let t = context.date.timeIntervalSinceReferenceDate
            ZStack {
                ForEach([104.0, 162.0], id: \.self) { r in
                    Circle()
                        .stroke(Color.primary.opacity(0.06), lineWidth: 1)
                        .frame(width: r * 2, height: r * 2)
                }

                ForEach(orbiters.indices, id: \.self) { i in
                    let o = orbiters[i]
                    let angle = o.phase + t * o.speed
                    Self.bubble(o.symbol, color: o.color, size: o.size)
                        .offset(x: cos(angle) * o.radius, y: sin(angle) * o.radius)
                }

                // In front, so the icons pass behind it.
                center
            }
        }
        .frame(height: 370)
        .accessibilityHidden(true)
    }

    private static func bubble(_ symbol: String, color: Color, size: CGFloat) -> some View {
        Image(symbol)
            .font(.system(size: size * 0.44, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(color, in: Circle())
            .overlay(Circle().strokeBorder(.white, lineWidth: size > 60 ? 4 : 3))
    }
}

// MARK: -

extension AppStore {
    /// Where someone signed in but without a pet goes next. The choice comes before any invites,
    /// so someone invited can still add a pet of their own, or sign out.
    var nextSignUpStep: OnboardingRoute {
        myName.isEmpty ? .name : .choice
    }
}

// MARK: - Owner or caretaker?

struct RoleChoiceView: View {
    @Environment(AppStore.self) private var store
    @Binding var path: [OnboardingRoute]

    private enum Role { case owner, caretaker }
    @State private var role: Role?

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("How will you\nuse Bouba?")
                .boubaFont(.largeTitle)
                .padding(.bottom, 8)

            choice(.owner, symbol: "house", title: "I have a pet",
                   detail: "Set up a profile and then invite people to help.")
            choice(.caretaker, symbol: "heart", title: "I'm caring for a pet",
                   detail: store.invites.isEmpty
                       ? "Join a pet an owner invited your number to."
                       : "You're invited to join \(store.invites.map(\.petName).formatted(.list(type: .and))).")

            Spacer()

            PrimaryButton(title: "Continue") {
                switch role {
                case .owner: path.append(.createPet)
                case .caretaker: path.append(.join)
                case nil: break
                }
            }
            .disabled(role == nil)
        }
        .padding(24)
        .background(OnboardingBackground())
        .navigationBarTitleDisplayMode(.inline)
        // Signed in by now: there's no going back to the code, only signing out.
        .navigationBarBackButtonHidden()
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Sign out") { Task { await store.signOut() } }
                    .font(.bouba(.callout, .semibold))
                    .tint(Color.primary)
            }
        }
        .boubaFeedback(.boubaSelect, trigger: role)
    }

    private func choice(_ value: Role, symbol: String, title: String, detail: String) -> some View {
        SelectionCard(isSelected: role == value) {
            role = value
        } content: {
            // Icon, text and checkmark share one vertical center line.
            HStack(alignment: .center, spacing: 16) {
                Image(symbol)
                    .font(.system(size: 26, weight: .semibold))
                    .foregroundStyle(Color.boubaOrange)
                    .frame(width: 36)
                VStack(alignment: .leading, spacing: 4) {
                    Text(title).font(.bouba(.title3)).foregroundStyle(.primary)
                    Text(detail).font(.boubaSecondary(.callout)).foregroundStyle(Color.textSecondary)
                        .multilineTextAlignment(.leading)
                }
            }
        }
    }
}
