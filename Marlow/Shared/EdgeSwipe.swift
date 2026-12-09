import SwiftUI
import UIKit

/// The strips along the screen's sides where a swipe opens a panel (the pet drawer on the left, the
/// debug panel on the right) instead of changing the day.
enum ScreenEdge {
    static let width: CGFloat = 24

    /// True when a pan began in either strip.
    static func began(_ pan: UIPanGestureRecognizer) -> Bool {
        guard let window = pan.view?.window else { return false }
        let startX = pan.location(in: window).x - pan.translation(in: window).x
        return startX < width || startX > window.bounds.width - width
    }
}

/// Puts a screen-edge pan on the window, so it works over every tab and scroll view.
/// It stands aside while a sheet is up, and while `isEnabled` is false.
/// Distances and speeds are reported pointing into the screen: positive is away from the edge.
struct EdgeSwipeInstaller: UIViewRepresentable {
    var edge: HorizontalEdge
    var isEnabled = true
    var onChanged: (CGFloat) -> Void
    var onEnded: (CGFloat, CGFloat) -> Void

    func makeUIView(context: Context) -> InstallerView {
        let view = InstallerView()
        view.coordinator = context.coordinator
        return view
    }

    func updateUIView(_ view: InstallerView, context: Context) {
        context.coordinator.edge = edge
        context.coordinator.isEnabled = isEnabled
        context.coordinator.onChanged = onChanged
        context.coordinator.onEnded = onEnded
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(edge: edge, isEnabled: isEnabled, onChanged: onChanged, onEnded: onEnded)
    }

    final class InstallerView: UIView {
        weak var coordinator: Coordinator?
        private var installed: UIPanGestureRecognizer?

        override func didMoveToWindow() {
            super.didMoveToWindow()
            if let installed { installed.view?.removeGestureRecognizer(installed); self.installed = nil }
            guard let window, let coordinator else { return }
            // A plain pan limited to touches that start at the edge; UIScreenEdgePanGestureRecognizer
            // didn't fire from a window here.
            let pan = UIPanGestureRecognizer(target: coordinator, action: #selector(Coordinator.handle(_:)))
            pan.delegate = coordinator
            window.addGestureRecognizer(pan)
            installed = pan
        }
    }

    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        var edge: HorizontalEdge
        var isEnabled: Bool
        var onChanged: (CGFloat) -> Void
        var onEnded: (CGFloat, CGFloat) -> Void

        init(edge: HorizontalEdge, isEnabled: Bool,
             onChanged: @escaping (CGFloat) -> Void, onEnded: @escaping (CGFloat, CGFloat) -> Void) {
            self.edge = edge
            self.isEnabled = isEnabled
            self.onChanged = onChanged
            self.onEnded = onEnded
        }

        /// +1 when moving away from the edge means moving right.
        private var inward: CGFloat { edge == .leading ? 1 : -1 }

        @objc func handle(_ pan: UIPanGestureRecognizer) {
            let dx = pan.translation(in: pan.view).x * inward
            switch pan.state {
            case .began, .changed: onChanged(dx)
            case .ended: onEnded(dx, pan.velocity(in: pan.view).x * inward)
            case .cancelled, .failed: onEnded(0, 0)
            default: break
            }
        }

        func gestureRecognizer(_ recognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
            guard isEnabled, let window = recognizer.view as? UIWindow else { return false }
            let x = touch.location(in: window).x
            return edge == .leading ? x < ScreenEdge.width : x > window.bounds.width - ScreenEdge.width
        }

        func gestureRecognizerShouldBegin(_ recognizer: UIGestureRecognizer) -> Bool {
            guard let pan = recognizer as? UIPanGestureRecognizer, let window = pan.view as? UIWindow else { return false }
            // Not over a sheet or full-screen cover, and only a swipe away from the edge.
            guard window.rootViewController?.presentedViewController == nil else { return false }
            let v = pan.velocity(in: window)
            guard v.x * inward > 0 && abs(v.x) > abs(v.y) else { return false }
            // On a pushed screen the left edge swipes back instead.
            if edge == .leading, Self.navigationCanGoBack(at: pan.location(in: window), in: window) { return false }
            return true
        }

        // A touch that starts at the edge belongs to this pan first: the card or button under it waits
        // until the pan fails (a tap, or a vertical drag), so opening a panel never also taps a card.
        func gestureRecognizer(_ recognizer: UIGestureRecognizer,
                               shouldBeRequiredToFailBy other: UIGestureRecognizer) -> Bool { true }

        private static func navigationCanGoBack(at point: CGPoint, in window: UIWindow) -> Bool {
            var responder: UIResponder? = window.hitTest(point, with: nil)
            while let current = responder {
                if let nav = current as? UINavigationController, nav.viewControllers.count > 1 { return true }
                responder = current.next
            }
            return false
        }
    }
}
