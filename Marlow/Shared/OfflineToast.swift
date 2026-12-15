import Network
import SwiftUI

/// Whether the phone has a usable network path, from `NWPathMonitor`. One for the app: the store reads it at
/// launch, the offline toast shows it. Starts out online so launch doesn't flash the toast before the first
/// path arrives, which takes a moment after starting.
@MainActor @Observable
final class Connectivity {
    static let shared = Connectivity()

    private(set) var isOnline = true
    /// The first path has arrived, so `isOnline` is real rather than the starting guess.
    private(set) var hasPath = false
    private let monitor = NWPathMonitor()

    private init() {
        monitor.pathUpdateHandler = { [weak self] path in
            let online = path.status == .satisfied
            Task { @MainActor in
                self?.isOnline = online
                self?.hasPath = true
            }
        }
        monitor.start(queue: DispatchQueue(label: "marlow.connectivity"))
    }
}

/// "No internet connection" when the network drops (or the app opens without one), with Retry to load again
/// right away. Opening without one also shows it when the phone thinks it's online but the load didn't get
/// through, and it counts as restored only once a load does. It stays until manually
/// dismissed with a swipe up or the VoiceOver action, or until the connection comes back: then it turns into
/// "Internet connection restored" with a green check for a moment and goes. The root places it at the top of every screen.
struct OfflineToast: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(AppStore.self) private var store
    private let connectivity = Connectivity.shared
    /// Retry was tapped and its load is running.
    @State private var retrying = false
    @State private var shown = false
    @State private var dismissed = false
    /// The connection came back while the toast was up: it shows the restored state, then leaves.
    @State private var restored = false
    /// How far the toast has been dragged up; down drags are damped.
    @State private var drag: CGFloat = 0

    var body: some View {
        ZStack {
            if shown {
                HStack(spacing: 10) {
                    OfflineIcon(restored: restored)
                    Text(restored ? "Internet connection restored" : "No internet connection")
                        .font(.marlow(.callout, .semibold))
                        .lineLimit(1)
                        .contentTransition(.identity)
                    if !restored { retryButton }
                }
                // The new state appears at once, with a pop, rather than fading.
                .changePop(on: restored)
                // The icon sits centered in the capsule's round end: as far from the left as from the top.
                .padding(.leading, 12)
                .padding(.trailing, restored ? 18 : 8)
                .padding(.vertical, restored ? 12 : 8)
                .frame(minHeight: 48)
                .glassEffect(.regular, in: .capsule)
                .offset(y: drag)
                .gesture(dismissDrag)
                .accessibilityElement(children: .combine)
                .accessibilityAction(named: "Retry") { retry() }
                .accessibilityAction(named: "Dismiss") { dismiss() }
                .transition(reduceMotion ? .opacity : .scale(scale: 0.8).combined(with: .opacity))
            }
        }
        .task(id: isOffline) {
            guard isOffline else {
                // A later loss of connection should be announced again.
                dismissed = false
                guard shown, !restored else { return }
                var noAnimation = Transaction()
                noAnimation.disablesAnimations = true
                withTransaction(noAnimation) { restored = true }
                AccessibilityNotification.Announcement("Internet connection restored").post()
                guard (try? await Task.sleep(for: .seconds(2))) != nil, !isOffline else { return }
                withAnimation(reduceMotion ? .marlowFade : .marlowToastExit) { shown = false }
                return
            }
            guard !dismissed else { return }
            // A blip while switching from Wi-Fi to cellular isn't worth a toast.
            guard (try? await Task.sleep(for: .seconds(1))) != nil else { return }
            guard isOffline, !dismissed else { return }
            drag = 0
            if shown {
                // Lost again while it still said restored: back to the offline state in place.
                var noAnimation = Transaction()
                noAnimation.disablesAnimations = true
                withTransaction(noAnimation) { restored = false }
            } else {
                restored = false
                withAnimation(reduceMotion ? .marlowFade : .marlowToast) { shown = true }
            }
            AccessibilityNotification.Announcement("No internet connection").post()
        }
        // Opened offline: load as soon as the connection is back, without waiting for a tap.
        .onChange(of: connectivity.isOnline) { _, online in
            if online, store.offlineAtLaunch { retry() }
        }
    }

    /// Never over the launch screen, which is only up for a moment: launching offline opens to the skeleton,
    /// and the toast shows there.
    private var isOffline: Bool {
        store.phase != .launching && (!connectivity.isOnline || store.offlineAtLaunch)
    }

    private var retryButton: some View {
        Button(action: retry) {
            ZStack {
                Text("Retry").opacity(retrying ? 0 : 1)
                if retrying { ProgressView().controlSize(.small).tint(Color.controlInk) }
            }
            .font(.marlow(.callout, .semibold))
            .foregroundStyle(Color.controlInk)
            .padding(.horizontal, 14)
            .frame(height: 32)
            .background(Color.fieldFill, in: .capsule)
            .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .disabled(retrying)
    }

    private func retry() {
        guard !retrying else { return }
        Haptics.play(.marlowSelect)
        retrying = true
        Task {
            let ok = await store.retryConnection()
            retrying = false
            // Still offline: the toast stays, with a nudge that it didn't work.
            if !ok { Haptics.play(.marlowError) }
        }
    }

    private func dismiss() {
        dismissed = isOffline
        withAnimation(reduceMotion ? .marlowFade : .marlowToastExit) { shown = false }
    }

    /// Swipe up to dismiss it early. It follows the finger, and a quick flick is enough: it goes on distance
    /// or speed. Dragging down meets growing resistance instead of a wall.
    private var dismissDrag: some Gesture {
        DragGesture(minimumDistance: 6)
            .onChanged { value in
                let dy = value.translation.height
                drag = dy <= 0 ? dy : pow(dy, 0.6)
            }
            .onEnded { value in
                let dy = value.translation.height
                let speed = value.velocity.height // points per second, up is negative
                if dy < -30 || (dy < -8 && speed < -300) {
                    dismiss()
                } else {
                    withAnimation(.interpolatingSpring(duration: 0.3, bounce: 0, initialVelocity: 0)) { drag = 0 }
                }
            }
    }
}

/// A gray Wi-Fi signal with a red cross badge in its bottom-right corner, or a green check badge once the
/// connection is restored. The signal is cut back around the badge so the two stay apart, as ICONS.md's modifier badges are.
private struct OfflineIcon: View {
    var restored = false
    private let badge: CGFloat = 13
    private let cut: CGFloat = 16
    private let corner = CGSize(width: 1, height: 1)

    var body: some View {
        Image("wifi")
            .font(.system(size: 22))
            .foregroundStyle(Color.textSecondary)
            .mask {
                Rectangle()
                    .overlay(alignment: .bottomTrailing) {
                        Circle()
                            .frame(width: cut, height: cut)
                            .offset(x: corner.width + (cut - badge) / 2, y: corner.height + (cut - badge) / 2)
                            .blendMode(.destinationOut)
                    }
                    .compositingGroup()
            }
            .overlay(alignment: .bottomTrailing) {
                Image(restored ? "check-circle" : "cross-circle")
                    .font(.system(size: 10))
                    .foregroundStyle(restored ? Color.marlowGreenText : Color.dangerText)
                    .frame(width: badge, height: badge)
                    .offset(corner)
            }
            .accessibilityHidden(true)
    }
}
