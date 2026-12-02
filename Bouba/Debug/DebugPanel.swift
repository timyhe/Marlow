import SwiftUI
import UIKit

/// Prototype switches, opened by swiping in from the right edge of the screen.
/// The panel follows the finger while it opens, and closes with a tap outside or a swipe back.
struct DebugPanelHost: ViewModifier {
    @Environment(AppStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// How far the panel is out while a finger is on it, 0...1; nil when no drag is under way.
    @State private var dragProgress: CGFloat?

    static let width: CGFloat = 300

    private var progress: CGFloat { dragProgress ?? (store.showingDebugPanel ? 1 : 0) }

    func body(content: Content) -> some View {
        content
            .background {
                EdgeSwipeInstaller(
                    edge: .trailing,
                    isEnabled: !store.showingPetDrawer,
                    onChanged: { dx in
                        guard !store.showingDebugPanel else { return }
                        dragProgress = min(max(dx / Self.width, 0), 1)
                    },
                    onEnded: { dx, speed in
                        guard !store.showingDebugPanel else { return }
                        let open = dx > Self.width * 0.35 || speed > 500
                        withAnimation(.boubaMove) {
                            dragProgress = nil
                            store.showingDebugPanel = open
                        }
                    })
                .allowsHitTesting(false)
            }
            .overlay {
                if progress > 0 {
                    ZStack(alignment: .trailing) {
                        Color.black.opacity(0.25 * progress)
                            .ignoresSafeArea()
                            .onTapGesture { close() }
                        DebugPanel(onClose: close)
                            .offset(x: (1 - progress) * (Self.width + 24))
                            .gesture(DragGesture(minimumDistance: 10)
                                .onChanged { value in
                                    dragProgress = min(max(1 - value.translation.width / Self.width, 0), 1)
                                }
                                .onEnded { value in
                                    let shut = value.translation.width > Self.width * 0.3
                                        || value.predictedEndTranslation.width > Self.width * 0.6
                                    withAnimation(.boubaMove) {
                                        dragProgress = nil
                                        store.showingDebugPanel = !shut
                                    }
                                })
                    }
                    .transition(.identity)
                }
            }
            .boubaFeedback(trigger: store.showingDebugPanel) { _, open in open ? .boubaSelect : nil }
    }

    private func close() {
        withAnimation(reduceMotion ? .boubaFade : .boubaMove) { store.showingDebugPanel = false }
    }
}

extension View {
    func debugPanel() -> some View { modifier(DebugPanelHost()) }
}

private struct DebugPanel: View {
    @Environment(AppStore.self) private var store
    var onClose: () -> Void

    var body: some View {
        @Bindable var store = store
        VStack(alignment: .leading, spacing: 22) {
            HStack {
                Text("Debug")
                    .boubaFont(.title2)
                Spacer()
                Button(action: onClose) {
                    Image("cross")
                        .font(.system(size: 14, weight: .semibold))
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(PressableStyle())
                .accessibilityLabel("Close debug panel")
            }

            group("Onboarding") {
                if store.hasOnboarded {
                    debugButton("Replay onboarding") {
                        onClose()
                        store.hasOnboarded = false
                    }
                } else {
                    HStack(spacing: 10) {
                        debugButton("Skip as owner") {
                            onClose()
                            store.startAsOwner()
                        }
                        debugButton("Skip as caretaker") {
                            onClose()
                            store.joinAsCaretaker()
                        }
                    }
                }
                Toggle("Skip at launch", isOn: $store.skipOnboardingAtLaunch)
                    .font(.bouba(.callout, .semibold))
                    .tint(Color.toggleTint)
                Text("Opens straight on Activity as the owner, without the welcome screen.")
                    .font(.boubaSecondary(.footnote))
                    .foregroundStyle(Color.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            group("Activity header") {
                SegmentedPicker(selection: $store.useNewActivityHeader, options: [
                    ("New", true),
                    ("Current", false),
                ])
                Text("New: pet photo, date pill with a calendar, and the bell. Current: pet name, week strip and three buttons.")
                    .font(.boubaSecondary(.footnote))
                    .foregroundStyle(Color.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            group("Tab bar") {
                Toggle("Action button", isOn: $store.showTabActionButton)
                    .font(.bouba(.callout, .semibold))
                    .tint(Color.toggleTint)
                Text("Caretakers post an update. Owners choose between adding a task and posting an update.")
                    .font(.boubaSecondary(.footnote))
                    .foregroundStyle(Color.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            group("View as") {
                SegmentedPicker(selection: $store.role, options: [
                    ("Owner", Role.owner),
                    ("Caretaker", Role.caretaker),
                ])
                .onChange(of: store.role) { _, role in
                    if role == .caretaker {
                        store.selectedPetID = store.pets[0].id
                        store.selectedDate = store.nearestViewableDay(to: store.selectedDate)
                    }
                }
            }

            Spacer(minLength: 0)
        }
        .padding(.leading, 20)
        .padding(.trailing, 20)
        .padding(.top, 8)
        .frame(width: DebugPanelHost.width)
        .frame(maxHeight: .infinity, alignment: .top)
        .background {
            UnevenRoundedRectangle(topLeadingRadius: 32, bottomLeadingRadius: 32, style: .continuous)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.18), radius: 24, x: -4)
                .ignoresSafeArea()
        }
    }

    private func debugButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.bouba(.callout, .semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color.primary.opacity(0.06), in: Capsule())
                .contentShape(Capsule())
        }
        .buttonStyle(PressableStyle())
    }

    private func group<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title.uppercased())
                .font(.bouba(.footnote, .semibold))
                .foregroundStyle(Color.textSecondary)
            content()
        }
    }
}
