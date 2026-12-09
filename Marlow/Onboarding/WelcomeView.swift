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
    @State private var swipeBack = OnboardingSwipeBack()
    /// The number just signed out of from the name screen, to fill in again on the phone screen.
    @State private var lastNumber = ""
    /// Set while Back on the name screen signs out, so the sign-out lands on the phone screen, not the welcome screen.
    @State private var changingNumber = false

    var body: some View {
        NavigationStack(path: $path) {
            WelcomeLayout {
                if store.isSignedIn { path = store.signUpPath } else { path.append(.phone) }
            }
            // Warm the haptic engine so the first tap doesn't pay for starting it.
            .onAppear { Haptics.prepare() }
            .navigationDestination(for: OnboardingRoute.self) { route in
                switch route {
                case .phone: PhoneEntryView(path: $path, initialNumber: lastNumber)
                case .verify(let phone): VerifyCodeView(phone: phone, path: $path)
                case .name: NameEntryView(path: $path, onBack: changeNumber)
                case .choice: RoleChoiceView(path: $path)
                case .createPet: CreatePetFlow()
                case .join: InvitesView()
                }
            }
        }
        // Onboarding cards don't need shadows.
        .environment(\.flatCards, true)
        .environment(\.onboardingSwipeBack, swipeBack)
        // Signed in without a pet (a relaunch mid-signup, or after leaving their last pet):
        // pick up where they are instead of at the welcome screen.
        .onAppear {
            if store.isSignedIn && path.isEmpty { path = store.signUpPath }
        }
        .onChange(of: store.isSignedIn) { _, signedIn in
            guard !signedIn else { return }
            path = changingNumber ? [.phone] : []
            changingNumber = false
        }
        .onChange(of: path, initial: true) { _, path in
            // Back on the name screen signs out, so the edge swipe mustn't just pop it.
            swipeBack.routeAllows = path.last != .name
        }
    }

    /// Back from the name screen: signs out and returns to the phone screen with the number still in,
    /// for someone who typed the wrong one.
    private func changeNumber() {
        lastNumber = String((store.accountPhone ?? "").filter(\.isNumber).suffix(10))
        changingNumber = true
        if let phone = path.firstIndex(of: .phone) { path = Array(path[...phone]) }
        Task { await store.signOut() }
    }
}

/// The welcome screen's layout: the dog in its rings, then the wordmark, tagline and Continue button over a fade.
struct WelcomeLayout: View {
    var onContinue: () -> Void = {}
    /// The clock the rings and the dog run on. It stops while another onboarding screen covers this one: they redraw
    /// every frame, and left running underneath they stole the main thread from typing on the screens above.
    @State private var clock = AmbientClock()

    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            // The rings circle wide of the dog and run on down behind the text, fading out under it.
            // An overlay, so the rings, wider than the screen, don't widen the layout.
            Color.clear
                .frame(height: 370)
                .overlay {
                    OrbitHero {
                        SittingDog()
                            .frame(width: SittingDog.welcomeWidth)
                    }
                    .offset(y: SittingDog.welcomeDrop)
                }
            Spacer()

            VStack(spacing: 0) {
                // Title and tagline sit right on top of the button.
                VStack(spacing: 8) {
                    // Wordmark: Black (900), 100% line height, -2% tracking.
                    Text("Marlow")
                        .font(.marlow(.display, .black))
                        .tracking(MarlowTextStyle.display.size * -0.02)
                        .lineHeight(.exact(points: AlloFont.uiFont(size: MarlowTextStyle.display.size, weight: 900).pointSize))
                        // The orange of the dog's ears: 3.3:1 on white, enough for text this large.
                        .foregroundStyle(Color.marlowOrangeShade)
                    Text("Your pet's routine,\nshared with everyone who helps.")
                        .font(.marlowSecondary(.title3))
                        .foregroundStyle(Color.textSecondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 28)

                VStack(spacing: 12) {
                    PrimaryButton(title: "Continue", action: onContinue)

                    Text("By continuing you agree to Marlow's Terms & Privacy Policy.")
                        .font(.marlowSecondary(.footnote))
                        .foregroundStyle(Color.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.top, 4)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 12)
            }
            .background { WelcomeFade() }
        }
        // Plain background; the dog, its rings and the button carry the colour.
        .background(OnboardingBackground())
        // The phone screen's keyboard is still up as a swipe back starts; without this the layout squeezed
        // above it and sprang back as it went.
        .ignoresSafeArea(.keyboard)
        .environment(\.ambientClock, clock)
        .onAppear { clock.resume() }
        .onDisappear { clock.pause() }
    }
}

/// The time the welcome screen's always-running animations are drawn at. It stops while the screen is out of sight
/// and picks up from the same moment when it comes back, so nothing jumps ahead. A jump used to land in the same
/// update as the keyboard closing on a swipe back, whose animation then glided the rings' icons into place.
struct AmbientClock: Equatable {
    private(set) var isPaused = false
    /// Time spent paused, taken off the real clock.
    private var pausedFor: TimeInterval = 0
    private var pausedAt: Date?

    /// Seconds to draw at, for a timeline date.
    func time(at date: Date) -> TimeInterval {
        date.timeIntervalSinceReferenceDate - pausedFor
    }

    mutating func pause() {
        guard !isPaused else { return }
        isPaused = true
        pausedAt = .now
    }

    mutating func resume() {
        guard isPaused else { return }
        if let pausedAt { pausedFor += Date.now.timeIntervalSince(pausedAt) }
        pausedAt = nil
        isPaused = false
    }
}

extension EnvironmentValues {
    @Entry var ambientClock = AmbientClock()
}

/// Two rings of pet icons drifting in opposite directions round whatever sits in the middle.
struct OrbitHero<Center: View>: View {
    @ViewBuilder var center: Center
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.ambientClock) private var clock
    @AppStorage(ColorIcons.key) private var colorIcons = ColorIcons.defaultOn

    private struct Orbiter {
        let symbol: String
        let color: Color
        let size: CGFloat
        let radius: CGFloat
        let phase: Double   // starting angle, radians
        let speed: Double   // radians per second; negative runs the other way
    }

    /// Wide enough that the inner ring's icons clear the sitting dog's paws and ears.
    private static var innerRadius: CGFloat { 168 }
    private static var outerRadius: CGFloat { 268 }

    // Inner ring drifts one way, outer ring the other, both icons moving about 23 points a second.
    private let orbiters: [Orbiter] = {
        // About 140 points apart round each ring. Task icons wear their task's color, as on the
        // Activity tiles; the rest take the nearest palette color, spread so neighbours differ.
        let inner: [(String, Color)] = [
            ("cat", MarlowPalette.teal),
            ("bone", TaskKind.treat.color),
            ("ball", TaskKind.play.color),
            ("walk", TaskKind.walk.color),
            ("fish", MarlowPalette.blue),
            ("bowl", TaskKind.food.color),
            ("heart", MarlowPalette.pink),
        ]
        let outer: [(String, Color)] = [
            ("bird", MarlowPalette.yellow),
            ("paw", .marlowOrange),
            ("rabbit", MarlowPalette.teal),
            ("pill", TaskKind.medication.color),
            ("tortoise", MarlowPalette.green),
            ("comb", TaskKind.grooming.color),
            ("carrot", .marlowOrange),
            ("drop", TaskKind.water.color),
            ("star", MarlowPalette.yellow),
            ("leaf", MarlowPalette.green),
            ("house", MarlowPalette.indigo),
        ]
        return inner.enumerated().map { i, item in
            Orbiter(symbol: item.0, color: item.1, size: 50, radius: Self.innerRadius,
                    phase: Double(i) / Double(inner.count) * 2 * .pi, speed: 23 / Self.innerRadius)
        } + outer.enumerated().map { i, item in
            Orbiter(symbol: item.0, color: item.1, size: 42, radius: Self.outerRadius,
                    phase: (Double(i) + 0.5) / Double(outer.count) * 2 * .pi, speed: -23 / Self.outerRadius)
        }
    }()

    var body: some View {
        TimelineView(.animation(paused: reduceMotion || clock.isPaused)) { context in
            let t = clock.time(at: context.date)
            ZStack {
                // 2pt rings: the inner one a shade darker, the outer one a shade lighter.
                ForEach([(Self.innerRadius, 0.09), (Self.outerRadius, 0.045)], id: \.0) { r, opacity in
                    Circle()
                        .stroke(Color.primary.opacity(opacity), lineWidth: 2)
                        .frame(width: r * 2, height: r * 2)
                }

                ForEach(orbiters.indices, id: \.self) { i in
                    let o = orbiters[i]
                    let angle = o.phase + t * o.speed
                    Self.bubble(o.symbol, color: o.color, size: o.size, colored: colorIcons)
                        .offset(x: cos(angle) * o.radius, y: sin(angle) * o.radius)
                }

                // In front, so the icons pass behind it.
                center
            }
            // The icons follow the clock alone, never an animation from outside, like the keyboard's.
            .transaction { $0.animation = nil }
        }
        .frame(height: 370)
        .accessibilityHidden(true)
    }

    /// A plain disc with a solid icon in its color.
    /// With `colored`, the icon is drawn in its own colors instead (see `ColorIcons`).
    private static func bubble(_ symbol: String, color: Color, size: CGFloat, colored: Bool) -> some View {
        Group {
            if colored {
                ColorIcon(name: symbol, fallback: color)
                    .frame(width: size * 0.66, height: size * 0.66)
            } else {
                Image(symbol)
                    .foregroundStyle(color)
                    .font(.system(size: size * 0.44, weight: .semibold))
            }
        }
            .frame(width: size, height: size)
            .background(Color.bubbleFill, in: Circle())
            // The same soft shadow and hairline the cards use.
            .layeredShadow(Circle())
    }
}

/// Behind the welcome text and button: the page colour, blurring and fading in from above,
/// so the rings run down into it instead of crossing the words.
private struct WelcomeFade: View {
    private let reach: CGFloat = 80   // how far above the text the fade starts

    var body: some View {
        ZStack {
            Rectangle().fill(.ultraThinMaterial)
                .mask(LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .black, location: 0.3)],
                                     startPoint: .top, endPoint: .bottom))
            LinearGradient(stops: [.init(color: Color.surface.opacity(0), location: 0),
                                   .init(color: Color.surface.opacity(0.9), location: 0.35),
                                   .init(color: Color.surface, location: 0.55)],
                           startPoint: .top, endPoint: .bottom)
        }
        .padding(.top, -reach)
        .ignoresSafeArea(edges: .bottom)
        .allowsHitTesting(false)
    }
}

// MARK: -

extension AppStore {
    /// Where someone signed in but without a pet picks up, with the screens before it in place so Back
    /// still works: Back from the name screen signs out to the phone screen, and the choice steps back to the name.
    /// The choice comes before any invites, so someone invited can still add a pet of their own.
    var signUpPath: [OnboardingRoute] {
        myName.isEmpty ? [.phone, .name] : [.phone, .name, .choice]
    }
}

// MARK: - Owner or caretaker?

struct RoleChoiceView: View {
    @Environment(AppStore.self) private var store
    @Binding var path: [OnboardingRoute]

    private enum Role { case owner, caretaker }
    @State private var role: Role?

    var body: some View {
        OnboardingPage("How will you\nuse Marlow?") {
            VStack(spacing: 16) {
                if store.hasEndedStay {
                    Text("Your dates as a pet sitter are over, so you no longer see that pet. Its owner can add more days.")
                        .font(.marlowSecondary(.callout))
                        .foregroundStyle(Color.textSecondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                choice(.owner, symbol: "house", title: "I have a pet",
                       detail: "Set up a profile and then invite people to help.")
                choice(.caretaker, symbol: "heart", title: "I'm caring for a pet",
                       detail: store.invites.isEmpty
                           ? "Join a pet an owner invited your number to."
                           : "You're invited to join \(store.invites.map(\.petName).formatted(.list(type: .and))).")
            }
        } footer: {
            PrimaryButton(title: "Continue") {
                switch role {
                case .owner: path.append(.createPet)
                case .caretaker: path.append(.join)
                case nil: break
                }
            }
            .disabled(role == nil)
        }
        .marlowFeedback(.marlowSelect, trigger: role)
    }

    private func choice(_ value: Role, symbol: String, title: String, detail: String) -> some View {
        SelectionCard(isSelected: role == value) {
            role = value
        } content: {
            // Icon, text and checkmark share one vertical center line.
            HStack(alignment: .center, spacing: 16) {
                Image(symbol)
                    .font(.system(size: 26, weight: .semibold))
                    .foregroundStyle(Color.marlowOrange)
                    .frame(width: 36)
                VStack(alignment: .leading, spacing: 4) {
                    Text(title).font(.marlow(.title3)).foregroundStyle(.primary)
                    Text(detail).font(.marlowSecondary(.callout)).foregroundStyle(Color.textSecondary)
                        .multilineTextAlignment(.leading)
                }
            }
        }
    }
}
