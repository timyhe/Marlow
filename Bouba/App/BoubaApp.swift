import SwiftUI

@main
struct BoubaApp: App {
    @State private var store = AppStore()

    init() {
        AlloFont.register()
        AlloFont.applyAppearance()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
                // Buttons and icons default to black; orange is opted into where it marks an action or selection.
                .tint(Color.primary)
        }
    }
}

struct RootView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let _ = AlloFont.setContentSize(dynamicTypeSize)
        ZStack {
            // Finishing onboarding slides it down off the screen (a fade with Reduce Motion), revealing the
            // Activity screen already in place underneath. Replaying onboarding brings it back the same way.
            if store.hasOnboarded {
                MainTabView()
                    .transition(.identity)
            } else {
                WelcomeView()
                    .transition(reduceMotion ? .opacity : .move(edge: .bottom))
                    .zIndex(1)
            }
        }
        .animation(.spring(duration: 0.5, bounce: 0), value: store.hasOnboarded)
        .fullScreenCover(isPresented: Bindable(store).showingMeet) {
            NavigationStack {
                MeetThePetView(onFinish: { store.showingMeet = false })
            }
        }
        .font(.bouba(.body))
        // Allo is built at a fixed size per text-size setting, so rebuild the tree when it changes.
        .id(dynamicTypeSize)
    }
}

struct MainTabView: View {
    @Environment(AppStore.self) private var store
    @State private var selection = 0

    var body: some View {
        TabView(selection: $selection) {
            Tab(value: 0) {
                ActivityView().tint(Color.primary)
            } label: { tabIcon("Activity", "clipboard", 0) }
            Tab(value: 1) {
                PetProfileView().tint(Color.primary)
            } label: { tabIcon(store.pet.name, petSymbol, 1) }
            Tab(value: 2) {
                MeView().tint(Color.primary)
            } label: { tabIcon("Me", "person-circle", 2) }
        }
        .tabBarMinimizeBehavior(.never)
        .tint(Color.primary)
    }

    /// The pet's species icon, e.g. "dog".
    private var petSymbol: String { store.pet.species.symbol }

    /// Icon-only tab: the solid twin ("dog-fill") in black when selected, the line drawing ("dog-line") dimmed when not.
    /// The glass tab bar forces the fill variant and its own tint onto symbol images, so each
    /// icon is drawn into a plain bitmap first; the tab bar then shows it exactly as drawn.
    private func tabIcon(_ title: String, _ symbol: String, _ tag: Int) -> some View {
        let selected = selection == tag
        let image = Self.bitmap(symbol: selected ? symbol + "-fill" : symbol + "-line",
                                color: selected ? .label : UIColor.label.withAlphaComponent(0.35))
        return Label { Text(title) } icon: { Image(uiImage: image) }
            .labelStyle(.iconOnly)
    }

    private static func bitmap(symbol: String, color: UIColor) -> UIImage {
        let config = UIImage.SymbolConfiguration(pointSize: 21, weight: .medium)
        guard let symbolImage = UIImage(named: symbol, in: nil, with: config)?
            .withTintColor(color, renderingMode: .alwaysOriginal) else { return UIImage() }
        let rendered = UIGraphicsImageRenderer(size: symbolImage.size).image { _ in
            symbolImage.draw(at: .zero)
        }
        return rendered.withRenderingMode(.alwaysOriginal)
    }
}
