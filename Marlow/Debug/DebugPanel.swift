import SwiftUI
import UIKit

/// Design switches, opened by swiping in from the right edge of the screen.
/// The panel follows the finger while it opens, and closes with a tap outside or a swipe back.
struct DebugPanelHost: ViewModifier {
    @Environment(AppStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// How far the panel is out while a finger is on it, 0...1; nil when no drag is under way.
    @State private var dragProgress: CGFloat?
    /// True while the panel animates shut, so it stays drawn until it's off the screen.
    /// Without it the panel vanished the moment it was told to close.
    @State private var settling = false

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
                        settle(open: dx > Self.width * 0.35 || speed > 500)
                    })
                .allowsHitTesting(false)
            }
            .overlay {
                if progress > 0 || settling {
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
                                    settle(open: !shut)
                                })
                    }
                    .transition(.identity)
                }
            }
            .marlowFeedback(trigger: store.showingDebugPanel) { _, open in open ? .marlowSelect : nil }
    }

    private func close() { settle(open: false) }

    /// Animates the panel to fully open or fully shut from wherever it is, finger or not.
    private func settle(open: Bool) {
        if !open { settling = true }
        withAnimation(reduceMotion ? .marlowFade : .marlowMove) {
            dragProgress = nil
            store.showingDebugPanel = open
        } completion: {
            // A swipe that opened it again meanwhile keeps it.
            if !store.showingDebugPanel && dragProgress == nil { settling = false }
        }
    }
}

extension View {
    func debugPanel() -> some View { modifier(DebugPanelHost()) }
}

private struct DebugPanel: View {
    @Environment(AppStore.self) private var store
    @AppStorage(ColorIcons.key) private var colorIcons = ColorIcons.defaultOn
    var onClose: () -> Void
    #if DEBUG
    @State private var addingSamples = false
    @State private var sampleError: String?
    #endif

    var body: some View {
        @Bindable var store = store
        VStack(alignment: .leading, spacing: 22) {
            HStack {
                Text("Debug")
                    .marlowFont(.title2)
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
            .padding(.horizontal, 20)

            ScrollView {
            VStack(alignment: .leading, spacing: 22) {
            group("Activity header") {
                SegmentedPicker(selection: $store.useNewActivityHeader, options: [
                    ("New", true),
                    ("Current", false),
                ])
                Text("New: pet photo, date pill with a calendar, and notifications. Current: pet name, week strip and notifications.")
                    .font(.marlowSecondary(.footnote))
                    .foregroundStyle(Color.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            group("Tab bar") {
                Toggle("Action button", isOn: $store.showTabActionButton)
                    .font(.marlow(.callout, .semibold))
                    .tint(Color.toggleTint)
                Text("Posts an update, and for owners, adds a task.")
                    .font(.marlowSecondary(.footnote))
                    .foregroundStyle(Color.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            group("Icons") {
                SegmentedPicker(selection: $colorIcons, options: [
                    ("Colored", true),
                    ("Classic", false),
                ])
                Text("Colored: task, notification and welcome icons in their real-life colors, on white tiles. Classic: white icons on colored tiles.")
                    .font(.marlowSecondary(.footnote))
                    .foregroundStyle(Color.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            #if DEBUG
            samplePets
            #endif
            }
            .padding(.bottom, 24)
            // Inside the scroll view, so it clips at the panel's edge rather than 20pt in: the
            // toggles draw a little past their own frame and were being cut off.
            .padding(.horizontal, 20)
            }
            .scrollIndicators(.hidden)
        }
        .padding(.top, 8)
        .frame(width: DebugPanelHost.width)
        .frame(maxHeight: .infinity, alignment: .top)
        .background {
            UnevenRoundedRectangle(topLeadingRadius: 32, bottomLeadingRadius: 32, style: .continuous)
                .fill(Color.surface)
                .shadow(color: .black.opacity(0.18), radius: 24, x: -4)
                .ignoresSafeArea()
        }
    }

    #if DEBUG
    /// Adds Felix and Mochi, the sample pets from before the backend, to the signed-in account.
    private var samplePets: some View {
        group("Sample pets") {
            Button {
                addingSamples = true
                sampleError = nil
                Task {
                    do { try await store.addSamplePets() } catch { sampleError = "Couldn't add them. Try again." }
                    addingSamples = false
                }
            } label: {
                HStack(spacing: 8) {
                    Text(addingSamples ? "Adding…" : "Add Felix and Mochi")
                    if addingSamples { ProgressView() }
                }
            }
            .font(.marlow(.callout, .semibold))
            .foregroundStyle(Color.primary)
            .frame(minHeight: 44)
            .disabled(addingSamples || store.hasSamplePets)
            Text(store.hasSamplePets
                 ? "Both are on your account."
                 : "Saved to your account like any pet you add: routines with amounts, vet, contacts, notes and Getting in.")
                .font(.marlowSecondary(.footnote))
                .foregroundStyle(Color.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            if let sampleError {
                Text(sampleError)
                    .font(.marlowSecondary(.footnote))
                    .foregroundStyle(Color.dangerText)
            }
        }
    }

    #endif

    private func group<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title.uppercased())
                .font(.marlow(.footnote, .semibold))
                .foregroundStyle(Color.textSecondary)
            content()
        }
    }
}
