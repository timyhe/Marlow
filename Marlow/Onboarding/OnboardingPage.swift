import SwiftUI
import UIKit

// MARK: - Page

/// What an onboarding screen's Back button does.
enum OnboardingBack {
    /// Back to the previous screen.
    case pop
    /// Something other than a plain pop, like signing out from the name screen.
    case action(() -> Void)
    /// No Back button.
    case none
    /// The system back button, for a screen reused outside onboarding (confirming a new number from Edit profile).
    case system
}

/// The one layout every onboarding screen shares, so they all line up as you move through:
/// Back at the top left, a large title with an optional subtitle, the screen's content 24pt below,
/// any error under it, and the main button pinned to the bottom, where the pet flow pins its own. The top right is left for
/// a screen's own way out, like Skip.
struct OnboardingPage<Content: View, Footer: View>: View {
    let title: Text
    var subtitle: Text?
    var back: OnboardingBack = .pop
    var error: String?
    /// For content that can run past the screen: it always bounces, with the footer floating over it. Otherwise the
    /// page only scrolls once it doesn't fit.
    var scrolls = false
    @ViewBuilder var content: () -> Content
    @ViewBuilder var footer: () -> Footer

    var body: some View {
        // Always in a scroll view, anchored to the top, so the keyboard coming up only lifts the button: laid out in a
        // plain frame, the whole page shifted up with it. Content that fits doesn't bounce.
        ScrollView {
            stack
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(24)
        }
        .scrollBounceBehavior(scrolls ? .automatic : .basedOnSize)
        .onboardingFooter(footer)
        .background(OnboardingBackground())
        .onboardingBar(back: back)
    }

    private var stack: some View {
        VStack(alignment: .leading, spacing: OnboardingMetrics.spacing) {
            OnboardingTitle(title, subtitle: subtitle)
            content()
            if let error { OnboardingError(error) }
        }
    }
}

extension OnboardingPage {
    init(_ title: LocalizedStringKey, subtitle: LocalizedStringKey? = nil, back: OnboardingBack = .pop,
         error: String? = nil, scrolls: Bool = false,
         @ViewBuilder content: @escaping () -> Content, @ViewBuilder footer: @escaping () -> Footer) {
        self.init(title: Text(title), subtitle: subtitle.map { Text($0) }, back: back, error: error,
                  scrolls: scrolls, content: content, footer: footer)
    }
}

extension OnboardingPage where Footer == EmptyView {
    init(title: Text, subtitle: Text? = nil, back: OnboardingBack = .pop, error: String? = nil,
         scrolls: Bool = false, @ViewBuilder content: @escaping () -> Content) {
        self.init(title: title, subtitle: subtitle, back: back, error: error, scrolls: scrolls,
                  content: content, footer: { EmptyView() })
    }
}

extension View {
    /// Pins an onboarding screen's main button to the bottom, 24pt in from the sides, riding on top of the keyboard
    /// whenever it's up. Content scrolls beneath it. Every onboarding screen pins its button with this, so it sits in
    /// the same place on each.
    func onboardingFooter<Footer: View>(@ViewBuilder _ footer: () -> Footer) -> some View {
        modifier(OnboardingFooter(footer: footer()))
    }
}

private struct OnboardingFooter<Footer: View>: ViewModifier {
    let footer: Footer
    @State private var keyboard = KeyboardFrame.shared
    /// The screen's bottom safe area (the home indicator), which the keyboard covers along with the screen.
    @State private var bottomInset: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .safeAreaInset(edge: .bottom, spacing: 0) {
                footer
                    .padding(.horizontal, 24)
                    .padding(.bottom, 12 + max(keyboard.height - bottomInset, 0))
            }
            // Measured inside the part that ignores the keyboard, so it's only the home indicator. Read from outside,
            // some screens got the keyboard's height too and left the button behind it.
            .onGeometryChange(for: CGFloat.self) { $0.safeAreaInsets.bottom } action: { bottomInset = $0 }
            // The button is lifted over the keyboard here rather than by the system's keyboard inset, which went
            // stale once another screen had been pushed over this one: coming back left the button behind the keyboard.
            .ignoresSafeArea(.keyboard)
    }
}

enum OnboardingMetrics {
    /// Between the title, the content and the button on every onboarding screen.
    static let spacing: CGFloat = 24
}

/// How much of the screen the keyboard covers, from the system's keyboard notifications, for the whole app.
@MainActor @Observable
final class KeyboardFrame {
    static let shared = KeyboardFrame()
    private(set) var height: CGFloat = 0

    private init() {
        NotificationCenter.default.addObserver(forName: UIResponder.keyboardWillChangeFrameNotification,
                                               object: nil, queue: .main) { note in
            guard let end = note.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
            MainActor.assumeIsolated {
                // The frame is in screen coordinates; a hiding keyboard ends just below the screen.
                let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
                let screen = (note.object as? UIScreen)?.bounds.height ?? scene?.screen.bounds.height ?? end.maxY
                let height = max(screen - end.minY, 0)
                // Close to the keyboard's own curve, so the button moves with it.
                withAnimation(.interpolatingSpring(mass: 3, stiffness: 1000, damping: 500)) { self.height = height }
            }
        }
    }
}

extension View {
    /// Runs each time this screen lands, once its push or pop has finished, or right away if it isn't in one. Use it to raise
    /// the keyboard: raised mid-transition, the keyboard slid in sideways with the page while the button,
    /// following the keyboard's notification, had already risen. Raised after, it comes up from the bottom
    /// with the button riding on top.
    func onPushSettled(_ action: @escaping () -> Void) -> some View {
        background(PushSettledProbe(action: action).frame(width: 0, height: 0).accessibilityHidden(true))
    }
}

private struct PushSettledProbe: UIViewRepresentable {
    let action: () -> Void

    func makeUIView(context: Context) -> Probe { Probe() }
    func updateUIView(_ view: Probe, context: Context) { view.action = action }

    final class Probe: UIView {
        var action: (() -> Void)?

        override func didMoveToWindow() {
            super.didMoveToWindow()
            guard window != nil else { return }
            // The coordinator only exists once the push has started, a run loop after this view joins the window.
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                if let coordinator = self.hostingController?.transitionCoordinator {
                    coordinator.animate(alongsideTransition: nil) { [weak self] context in
                        if !context.isCancelled { self?.action?() }
                    }
                } else {
                    self.action?()
                }
            }
        }

        private var hostingController: UIViewController? {
            var responder: UIResponder? = self
            while let next = responder?.next {
                if let vc = next as? UIViewController { return vc.navigationController ?? vc }
                responder = next
            }
            return nil
        }
    }
}

// MARK: - Pieces

/// The large title and optional subtitle at the top of every onboarding screen.
struct OnboardingTitle: View {
    let title: Text
    var subtitle: Text?

    init(_ title: Text, subtitle: Text? = nil) {
        self.title = title
        self.subtitle = subtitle
    }

    init(_ title: LocalizedStringKey, subtitle: LocalizedStringKey? = nil) {
        self.init(Text(title), subtitle: subtitle.map { Text($0) })
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            title
                .marlowFont(.largeTitle)
                .accessibilityAddTraits(.isHeader)
            if let subtitle {
                subtitle
                    // 1pt over body, the secondary weight; no role on the type scale sits at 18.
                    .font(Font(AlloFont.uiFont(size: 18, weight: 470) as CTFont))
                    .foregroundStyle(Color.textSecondary)
            }
        }
    }
}

/// An error under an onboarding screen's content.
struct OnboardingError: View {
    let message: String
    init(_ message: String) { self.message = message }

    var body: some View {
        Text(message)
            .font(.marlow(.footnote))
            .foregroundStyle(Color.dangerText)
    }
}

// MARK: - Top bar

extension View {
    /// The onboarding top bar: an inline bar with the app's own Back button in place of the system one,
    /// so every screen shows the same control whether it pops the stack, steps back inside a flow, or signs out.
    func onboardingBar(back: OnboardingBack) -> some View {
        modifier(OnboardingBar(back: back))
    }
}

private struct OnboardingBar: ViewModifier {
    let back: OnboardingBack
    @Environment(\.dismiss) private var dismiss
    @Environment(\.onboardingSwipeBack) private var swipeBack

    func body(content: Content) -> some View {
        content
            .background {
                // Each onboarding screen takes the stack's edge swipe back as it appears.
                if let swipeBack { OnboardingSwipeBackInstaller(gate: swipeBack) }
            }
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(!isSystem)
            .toolbar {
                if let action {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("Back", icon: "chevron-left", action: action)
                            .tint(Color.primary)
                    }
                }
            }
    }

    private var isSystem: Bool {
        if case .system = back { true } else { false }
    }

    private var action: (() -> Void)? {
        switch back {
        case .pop: { dismiss() }
        case .action(let run): run
        case .none, .system: nil
        }
    }
}

// MARK: - Swipe back

/// Hiding the system back button also turns off the swipe from the left edge. This decides when the
/// onboarding stack gets it back: on every screen whose Back is a plain pop, and not on the name screen
/// (Back there signs out) or inside a flow that pages its own steps.
final class OnboardingSwipeBack: NSObject, UIGestureRecognizerDelegate {
    /// False on screens whose Back isn't a pop.
    var routeAllows = true
    /// Set by a screen that handles the swipe itself, or has nowhere to go back to.
    var innerBlocked = false

    var allowed: Bool { routeAllows && !innerBlocked }

    /// The stack this decides for. The swipe's delegate is this object, which the onboarding stack keeps,
    /// so it outlives every screen that hands it over.
    fileprivate weak var navigation: UINavigationController?

    func gestureRecognizerShouldBegin(_ recognizer: UIGestureRecognizer) -> Bool {
        guard let navigation else { return false }
        return navigation.viewControllers.count > 1 && navigation.transitionCoordinator == nil && allowed
    }
}

extension EnvironmentValues {
    /// The onboarding stack's swipe-back switch. Nil outside onboarding, where screens leave it alone.
    @Entry var onboardingSwipeBack: OnboardingSwipeBack?
}

/// Sits behind each onboarding screen and hands the stack's swipe-back gestures to `gate` as the screen
/// appears (SwiftUI can take them back as screens change).
private struct OnboardingSwipeBackInstaller: UIViewRepresentable {
    let gate: OnboardingSwipeBack

    func makeUIView(context: Context) -> InstallerView {
        let view = InstallerView()
        view.gate = gate
        return view
    }

    func updateUIView(_ view: InstallerView, context: Context) {
        view.gate = gate
        view.install()
    }

    final class InstallerView: UIView {
        weak var gate: OnboardingSwipeBack?

        override func didMoveToWindow() {
            super.didMoveToWindow()
            install()
        }

        func install(attempt: Int = 0) {
            // The navigation controller isn't in the responder chain until the view is in place.
            DispatchQueue.main.asyncAfter(deadline: .now() + (attempt == 0 ? 0 : 0.1)) { [weak self] in
                guard let self, let gate = self.gate, self.window != nil else { return }
                guard let nav = self.navigationController else {
                    if attempt < 10 { self.install(attempt: attempt + 1) }
                    return
                }
                gate.navigation = nav
                nav.interactivePopGestureRecognizer?.delegate = gate
                nav.interactivePopGestureRecognizer?.isEnabled = true
                // iOS 26's swipe from anywhere on the page, which hiding the back button also turns off.
                nav.interactiveContentPopGestureRecognizer?.delegate = gate
            }
        }

        private var navigationController: UINavigationController? {
            var responder: UIResponder? = self
            while let current = responder {
                if let nav = current as? UINavigationController { return nav }
                responder = current.next
            }
            return nil
        }
    }
}
