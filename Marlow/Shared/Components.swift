import SwiftUI
import CoreHaptics
import UIKit

// MARK: - Card container
// Cards are white with a soft layered shadow and a hairline ring. Onboarding sets
// `flatCards`, where cards keep only the hairline.

extension EnvironmentValues {
    /// Set by onboarding: cards drop their shadow and keep just the outline.
    @Entry var flatCards = false
}

struct CardStyle: ViewModifier {
    var padding: CGFloat = 16
    var radius: CGFloat = 24
    @Environment(\.flatCards) private var flat

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.cardFill, in: shape)
            .cardSurface(shape, flat: flat)
    }
}

extension View {
    /// The card's edge: a shadow and ring, or just the hairline outline when flat.
    @ViewBuilder
    func cardSurface<S: InsettableShape>(_ shape: S, flat: Bool) -> some View {
        if flat { cardOutline(shape) } else { layeredShadow(shape) }
    }
}

extension View {
    /// White card with a soft shadow.
    func card(padding: CGFloat = 16, radius: CGFloat = 24) -> some View {
        modifier(CardStyle(padding: padding, radius: radius))
    }

    /// Same white outlined card, for content that isn't tappable.
    func staticCard(padding: CGFloat = 16, radius: CGFloat = 24) -> some View {
        modifier(CardStyle(padding: padding, radius: radius))
    }

    /// Rounded gray input field style used across forms outside of `Form`.
    func fieldStyle() -> some View {
        self
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .focusEffectDisabled()
            .background(Color.fieldFill, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            // Outermost, so a field that sets its own font keeps it.
            .font(.alloInput)
    }
}

// MARK: - Page title

/// The big title at the top of a tab page (Pet Profile, Me), so every tab's title sits at the same spot.
struct PageTitle: View {
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .marlowFont(.largeTitle)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
            .padding(.top, 32)
            .padding(.bottom, -12) // sits closer to the first card than the 24pt card gap
    }
}

// MARK: - Add tiles

/// The dashed outline on every "add" tile (Add a task, Add photos), so they all read as one mark.
extension StrokeStyle {
    static let addTile = StrokeStyle(lineWidth: 2, lineCap: .round, dash: [12, 8])
}

extension Color {
    /// The add tiles' outline, icon and text.
    static let addTileInk = Color(.systemGray3)
}

// MARK: - Buttons

struct PressableStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        // Held for a minimum time like the card press, so a quick tap inside a scroll view still
        // visibly shrinks. Only the press animates, so a selection that changes on release snaps.
        PressScale(label: configuration.label, isPressed: configuration.isPressed, scale: 0.95, dim: 0.8)
    }
}

/// For buttons drawn with an interactive glass effect: the glass already reacts to the press,
/// so the label isn't dimmed on top of it (the system plain style fades it in and out linearly).
struct GlassLabelStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
    }
}

extension ButtonStyle where Self == GlassLabelStyle {
    static var glassLabel: GlassLabelStyle { GlassLabelStyle() }
}

/// For selection tiles: a slight shrink on press but no dim, so the new selection shows the instant you tap.
struct InstantSelectStyle: ButtonStyle {
    /// How far it shrinks while pressed; small things like color swatches take a deeper press.
    var scale: CGFloat = 0.97

    func makeBody(configuration: Configuration) -> some View {
        PressScale(label: configuration.label.contentShape(Rectangle()), isPressed: configuration.isPressed, scale: scale)
    }
}

/// Shrinks (to 0.97 by default) while pressed, held for a minimum time (see `HeldPress`).
private struct PressScale<Label: View>: View {
    let label: Label
    let isPressed: Bool
    var scale: CGFloat = 0.97
    /// Opacity while pressed; 1 keeps the label at full strength.
    var dim: Double = 1

    var body: some View {
        HeldPress(isPressed: isPressed) { shown in
            label
                .animation(.marlowPress) { content in
                    content
                        .scaleEffect(shown ? scale : 1)
                        .opacity(shown ? dim : 1)
                }
        }
    }
}

/// A press that stays visible for a minimum time. Inside a scroll view iOS reports a quick tap's press
/// only as the finger lifts, so without the hold a quick tap shows no press at all.
/// `content` gets whether to draw the pressed look; animate it with a scoped `.animation(.marlowPress) { }`
/// so only the press animates and a selection that changes on release still snaps.
struct HeldPress<Content: View>: View {
    let isPressed: Bool
    @ViewBuilder let content: (Bool) -> Content

    @State private var shown = false
    @State private var pressedAt = Date.distantPast
    private static var minimumHold: TimeInterval { 0.12 }

    var body: some View {
        content(shown)
            .onChange(of: isPressed) { _, pressed in
                if pressed {
                    pressedAt = .now
                    shown = true
                } else {
                    let start = pressedAt
                    let remaining = Self.minimumHold - Date.now.timeIntervalSince(start)
                    guard remaining > 0 else { shown = false; return }
                    Task { @MainActor in
                        try? await Task.sleep(for: .seconds(remaining))
                        // A new press since then keeps its own look.
                        if pressedAt == start { shown = false }
                    }
                }
            }
    }
}

extension View {
    /// Checkbox and selection marks flip instantly: no cross-fade, even inside an animated change.
    func instantSelection() -> some View {
        contentTransition(.identity)
            .transaction { $0.animation = nil }
    }
}

/// One option in a single-choice list: an outlined card that turns orange with a check when selected.
/// The check's space is always kept so text doesn't reflow when it appears.
struct SelectionCard<Content: View>: View {
    let isSelected: Bool
    var radius: CGFloat = 24
    var padding: CGFloat = 16
    let action: () -> Void
    @ViewBuilder let content: Content

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        Button(action: action) {
            HStack(alignment: .center, spacing: 14) {
                content
                Spacer(minLength: 0)
                Image("check-circle")
                    .font(.system(size: 22))
                    .foregroundStyle(Color.marlowOrange)
                    .opacity(isSelected ? 1 : 0)
                    .instantSelection()
            }
            .padding(padding)
            .padding(.leading, 4) // extra room so the leading icon isn't tight against the edge
            .background(Color.cardFill, in: shape)
            .overlay {
                shape.strokeBorder(isSelected ? Color.marlowOrange : Color(.systemGray5),
                                   lineWidth: isSelected ? 2 : 0.5)
                    .instantSelection()
            }
            .contentShape(shape)
        }
        .buttonStyle(CardPressStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

/// For tappable cards: shrinks slightly while pressed.
struct CardPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        PressScale(label: configuration.label, isPressed: configuration.isPressed)
    }
}

/// A quick scale bump when something becomes selected; deselected items just snap off.
struct SelectionPop: ViewModifier {
    let isSelected: Bool
    /// How far it grows at the top of the bump.
    var peak: CGFloat = 1.07
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        let pops = isSelected && !reduceMotion
        return content.keyframeAnimator(initialValue: 1.0, trigger: isSelected) { view, scale in
            view.scaleEffect(pops ? scale : 1)
        } keyframes: { _ in
            // Cubic keyframes end exactly on their value; a spring's last keyframe can stop short of 1.0.
            CubicKeyframe(peak, duration: 0.08)
            CubicKeyframe(1 - (peak - 1) / 7, duration: 0.08)
            CubicKeyframe(1.0, duration: 0.08)
        }
    }
}

/// Shrinks a little and pops back each time `value` changes, like a preview taking on a new pick.
struct ChangePop<Value: Equatable>: ViewModifier {
    let value: Value
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        // Read here: the animator's content closure can't touch the view's environment.
        let still = reduceMotion
        return content.keyframeAnimator(initialValue: 1.0, trigger: value) { view, scale in
            view.scaleEffect(still ? 1 : scale)
        } keyframes: { _ in
            CubicKeyframe(0.92, duration: 0.07)
            CubicKeyframe(1.05, duration: 0.1)
            CubicKeyframe(1.0, duration: 0.1)
        }
    }
}

extension View {
    func selectionPop(_ isSelected: Bool, peak: CGFloat = 1.07) -> some View {
        modifier(SelectionPop(isSelected: isSelected, peak: peak))
    }

    /// Shrinks and pops back whenever `value` changes.
    func changePop<Value: Equatable>(on value: Value) -> some View { modifier(ChangePop(value: value)) }
}

/// Primary action using native Liquid Glass. Full width at `.large` (the default); at `.regular`
/// it's a medium button that hugs its title, for spots like an empty state.
struct PrimaryButton: View {
    let title: String
    var size: ControlSize = .large
    /// One of the app's icons (Assets.xcassets/Icons), shown before the title.
    var icon: String? = nil
    /// Shows a spinner beside the title. Pair it with `.disabled`: the button grays out and can't be tapped twice,
    /// while the spinner stays legible.
    var isLoading = false
    /// The tap's haptic. Pass nil when the result decides the haptic instead (success or error).
    var haptic: MarlowHaptic? = .marlowPrimary
    /// The fill, and the title and spinner color on it. White on brand orange, except on a screen that's orange itself.
    var tint: Color = .marlowOrange
    var foreground: Color = .white
    var action: () -> Void

    @Environment(\.isEnabled) private var isEnabled
    /// One color for the title and spinner, so they always match, gray on the disabled fill.
    private var contentColor: Color { isEnabled ? foreground : Color(.secondaryLabel) }

    var body: some View {
        Button {
            if let haptic { Haptics.play(haptic) }
            action()
        } label: {
            HStack(spacing: 8) {
                if isLoading {
                    // Matches the title. Opted out of the disabled look, which would fade it further.
                    ProgressView()
                        .controlSize(.small)
                        .tint(contentColor)
                        .environment(\.isEnabled, true)
                } else if let icon {
                    Image(icon)
                }
                Text(title)
            }
            .font(.marlow(.title3))
            .foregroundStyle(contentColor)
            // Text swaps (Next → Done) land instantly instead of cross-fading.
            .contentTransition(.identity)
            .frame(maxWidth: size == .large ? .infinity : nil)
            .padding(.vertical, size == .large ? 6 : 4)
            .padding(.horizontal, size == .large ? 0 : 8)
        }
        .buttonStyle(.glassProminent)
        .tint(tint)
        .controlSize(size)
        .allowsHitTesting(!isLoading) // in case a caller forgets `.disabled`
        .onAppear { Haptics.prepare() }
    }
}

// MARK: - Icons & avatars

extension Button where Label == SwiftUI.Label<Text, Image> {
    /// A titled button with one of the app's icons, the custom-symbol twin of `Button(_:systemImage:action:)`.
    init(_ titleKey: LocalizedStringKey, icon: String, role: ButtonRole? = nil, action: @escaping () -> Void) {
        self.init(role: role, action: action) { SwiftUI.Label(titleKey, image: icon) }
    }
}

struct IconTile: View {
    let kind: TaskKind
    var size: CGFloat = 52
    /// Whoever has claimed the task: their avatar sits on the tile's bottom-right corner.
    var claimer: Person? = nil

    private let badgeSize: CGFloat = 18
    private let ringWidth: CGFloat = 2
    /// How far the badge hangs past the tile's corner.
    private var badgeOverhang: CGFloat { (size * 0.14).rounded() - 2 }

    @AppStorage(ColorIcons.key) private var colorIcons = ColorIcons.defaultOn

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: size * 0.3, style: .continuous)
        Group {
            if colorIcons {
                // The colored style: the icon in its own colors on white, with a hairline edge.
                ColorIcon(name: kind.symbol, fallback: kind.color)
                    .frame(width: size * 0.66, height: size * 0.66)
                    .frame(width: size, height: size)
                    .background {
                        shape.fill(Color.bubbleFill)
                            .overlay(shape.strokeBorder(Color.primary.opacity(0.12), lineWidth: 0.5))
                    }
            } else {
                Image(kind.symbol)
                    .font(.system(size: size * 0.42, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: size, height: size)
                    .background(kind.color, in: shape)
            }
        }
            // The ring is a gap cut out of the tile, so whatever is behind it (the card, or a
            // row's press wash) shows through instead of a painted ring that never quite matches.
            .mask {
                Rectangle()
                    .overlay(alignment: .bottomTrailing) {
                        if claimer != nil {
                            Circle()
                                .frame(width: badgeSize + ringWidth * 2, height: badgeSize + ringWidth * 2)
                                .offset(x: badgeOverhang + ringWidth, y: badgeOverhang + ringWidth)
                                .blendMode(.destinationOut)
                                .transition(.scale(scale: 0.7).combined(with: .opacity))
                        }
                    }
                    .compositingGroup()
            }
            .overlay(alignment: .bottomTrailing) {
                if let claimer {
                    InitialsAvatar(person: claimer, size: badgeSize)
                        .offset(x: badgeOverhang, y: badgeOverhang)
                        .accessibilityHidden(true)
                        .transition(.scale(scale: 0.7).combined(with: .opacity))
                }
            }
            .animation(UIAccessibility.isReduceMotionEnabled ? .marlowFade : .spring(duration: 0.3, bounce: 0.15), value: claimer?.id)
    }
}

/// A pet's photo, or its species icon on its color until there is one.
struct PetAvatar: View {
    var photoPath: String?
    var species: Species
    var color: Color
    var size: CGFloat = 56
    /// Rounds the corners by this much instead of cutting a circle.
    var cornerRadius: CGFloat? = nil
    /// A photo picked but not saved yet, shown instead of the stored one.
    var picked: UIImage? = nil

    init(pet: Pet, size: CGFloat = 56, cornerRadius: CGFloat? = nil, picked: UIImage? = nil) {
        self.init(photoPath: pet.photoPath, species: pet.species, color: pet.avatarColor, size: size,
                  cornerRadius: cornerRadius, picked: picked)
    }

    init(photoPath: String?, species: Species, color: Color, size: CGFloat = 56,
         cornerRadius: CGFloat? = nil, picked: UIImage? = nil) {
        self.photoPath = photoPath
        self.species = species
        self.color = color
        self.size = size
        self.cornerRadius = cornerRadius
        self.picked = picked
    }

    var body: some View {
        StoredPhoto(path: photoPath, picked: picked) {
            ZStack {
                color
                Image(species.symbol)
                    .font(.system(size: size * 0.44, weight: .semibold))
                    .foregroundStyle(.white)
            }
        }
        .frame(width: size, height: size)
        .clipShape(cornerRadius.map { AnyShape(RoundedRectangle(cornerRadius: $0, style: .continuous)) } ?? AnyShape(Circle()))
    }
}

/// A person's photo, or their initial on a color until there is one.
struct InitialsAvatar: View {
    let name: String
    var color: Color = .marlowOrange
    var size: CGFloat = 40
    var photoPath: String? = nil
    /// A photo picked but not saved yet, shown instead of the stored one.
    var picked: UIImage? = nil

    init(name: String, color: Color = .marlowOrange, size: CGFloat = 40, photoPath: String? = nil, picked: UIImage? = nil) {
        self.name = name
        self.color = color
        self.size = size
        self.photoPath = photoPath
        self.picked = picked
    }

    init(person: Person, size: CGFloat = 40, picked: UIImage? = nil) {
        self.init(name: person.displayName, color: person.color, size: size, photoPath: person.photoPath, picked: picked)
    }

    var body: some View {
        StoredPhoto(path: photoPath, picked: picked) {
            Text(String(name.prefix(1)).uppercased())
                .font(.allo(size * 0.42, .bold))
                .foregroundStyle(.white)
                .frame(width: size, height: size)
                .background(color)
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
        .accessibilityLabel(name)
    }
}

// MARK: - Photos

/// A photo from storage, filling its frame. The placeholder shows while there's no photo or it's
/// still downloading.
struct StoredPhoto<Placeholder: View>: View {
    let path: String?
    var picked: UIImage? = nil
    @ViewBuilder var placeholder: Placeholder

    var body: some View {
        Color.clear
            .overlay {
                if let image = picked ?? path.flatMap({ PhotoCache.shared.images[$0] }) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                } else {
                    placeholder
                }
            }
            .clipped()
            .task(id: path) {
                if let path { await PhotoCache.shared.load(path) }
            }
    }
}

// MARK: - Chips & tags

struct Chip: View {
    let label: String
    var symbol: String? = nil
    var isSelected: Bool
    var tint: Color = .marlowOrange
    /// Text and icon color once selected: a darker shade of the tint so it stays readable.
    var selectedText: Color = .marlowOrangeText
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let symbol { Image(symbol) }
                Text(label)
            }
            .font(.marlow(.subhead, .semibold))
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .foregroundStyle(isSelected ? selectedText : Color.controlInk)
            .background(isSelected ? AnyShapeStyle(tint.opacity(0.14)) : AnyShapeStyle(Color.fieldFill), in: Capsule())
            .overlay { Capsule().strokeBorder(tint, lineWidth: 1.5).opacity(isSelected ? 1 : 0) }
            .instantSelection()
            .contentShape(Capsule())
        }
        // Same press shrink as cards, held long enough that a quick tap in a scroll view still shows it.
        .buttonStyle(CardPressStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .marlowFeedback(.marlowSelect, trigger: isSelected)
    }
}

struct Tag: View {
    let text: String
    var color: Color = .dangerText
    var symbol: String? = nil
    /// How strong the tinted capsule behind the text is.
    var fillOpacity: Double = 0.12
    /// The icon's and capsule's color when they differ from the text's.
    var iconColor: Color? = nil
    var fill: Color? = nil
    /// A rounded rectangle with this corner radius instead of a capsule.
    var cornerRadius: CGFloat? = nil
    /// A hairline edge around the tag.
    var border: Color? = nil
    @Environment(\.displayScale) private var scale

    var body: some View {
        HStack(spacing: 4) {
            if let symbol { Image(symbol).font(.system(size: 14)).foregroundStyle(iconColor ?? color) }
            Text(text)
        }
        .font(.marlow(.footnote, .semibold))
        .foregroundStyle(color)
        // With an icon, the leading inset matches the space above and below the icon
        // (the glyph's own side bearing adds ~1.4pt), so the round icon hugs the capsule end.
        .padding(.leading, symbol == nil ? 12 : 6.5)
        .padding(.trailing, 12)
        .padding(.vertical, 7)
        // A radius far past half the height draws the capsule.
        .background((fill ?? color).opacity(fillOpacity),
                    in: RoundedRectangle(cornerRadius: cornerRadius ?? 999, style: .continuous))
        .overlay {
            if let border {
                RoundedRectangle(cornerRadius: cornerRadius ?? 999, style: .continuous)
                    .strokeBorder(border, lineWidth: Hairline.width(scale))
            }
        }
    }
}

/// A small tinted capsule, such as "Invited".
/// The text is the tint's dark shade: brand orange itself on its own pale tint was 2.3:1, `marlowOrangeText` is 5:1.
struct StatusBadge: View {
    let text: String
    var tint: Color = .marlowOrange
    var textColor: Color = .marlowOrangeText

    var body: some View {
        Text(text)
            .font(.marlow(.footnote, .semibold))
            .foregroundStyle(textColor)
            .padding(.horizontal, 11)
            .padding(.vertical, 6)
            .background(tint.opacity(0.12), in: Capsule())
    }
}

// MARK: - Section header

struct SectionHeader<Trailing: View>: View {
    let title: String
    let trailing: Trailing

    init(_ title: String, @ViewBuilder trailing: () -> Trailing) {
        self.title = title
        self.trailing = trailing()
    }

    var body: some View {
        HStack {
            Text(title).font(.marlow(.title2))
                .accessibilityAddTraits(.isHeader)
            Spacer()
            trailing
        }
        .padding(.top, 6)
    }
}

extension SectionHeader where Trailing == EmptyView {
    init(_ title: String) {
        self.init(title) { EmptyView() }
    }
}

// MARK: - Info card & rows

/// Shared by the card title's colored tile and the gray row icons below it,
/// so every line of text in an info card starts at the same edge.
enum InfoCardMetrics {
    static let iconColumn: CGFloat = 30
    static let gap: CGFloat = 10
    static var textInset: CGFloat { iconColumn + gap }
}

/// Leads a row that adds something, like Invite caretaker and Add pet: a gray plus in a gray circle.
struct AddRowIcon: View {
    var body: some View {
        Image("plus")
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(Color.controlInk)
            .frame(width: InfoCardMetrics.iconColumn, height: InfoCardMetrics.iconColumn)
            .background(Color.fieldFill, in: Circle())
    }
}

/// A titled card: the title sits above the card as a heading, with an optional control beside it.
struct InfoCard<Content: View, Accessory: View>: View {
    let title: String
    /// Puts a hairline between each row (skipping rows that aren't shown).
    var divided = false
    /// A header band inside the top of the card: an icon and a label over a soft gradient,
    /// split from the rows by an edge-to-edge hairline.
    var header: CardHeader? = nil
    @ViewBuilder var content: Content
    /// Optional control pinned to the trailing edge of the title.
    @ViewBuilder var accessory: Accessory

    init(title: String, divided: Bool = false, header: CardHeader? = nil,
         @ViewBuilder content: () -> Content, @ViewBuilder accessory: () -> Accessory) {
        self.title = title
        self.divided = divided
        self.header = header
        self.content = content(); self.accessory = accessory()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // An empty title leaves the card without a heading.
            if !title.isEmpty {
                HStack {
                    Text(title).font(.marlow(.title3))
                        .accessibilityAddTraits(.isHeader)
                    Spacer(minLength: 0)
                    accessory
                }
                .padding(.horizontal, 4)
            }
            if let header {
                let shape = RoundedRectangle(cornerRadius: 24, style: .continuous)
                VStack(alignment: .leading, spacing: 0) {
                    header
                    Hairline()
                    rows.padding(18)
                }
                .clipShape(shape)
                .card(padding: 0)
            } else {
                rows.card(padding: 18)
            }
        }
    }
}

extension InfoCard {
    private var rows: some View {
        VStack(alignment: .leading, spacing: 14) {
            if divided {
                Group(subviews: content) { rows in
                    ForEach(Array(rows.enumerated()), id: \.element.id) { index, row in
                        // 2pt more than the row spacing on each side, so the rows breathe.
                        if index > 0 { Hairline().padding(.vertical, 2) }
                        row
                    }
                }
            } else {
                content
            }
        }
    }
}

extension InfoCard where Accessory == EmptyView {
    init(title: String, divided: Bool = false, header: CardHeader? = nil, @ViewBuilder content: () -> Content) {
        self.init(title: title, divided: divided, header: header, content: content, accessory: { EmptyView() })
    }
}

/// The header band at the top of an `InfoCard`: a gray icon and label, on a gradient from the
/// card's white down to a warm off-white (in dark mode, from a lighter gray down to the card).
struct CardHeader: View {
    @Environment(\.colorScheme) private var colorScheme
    let title: String
    let icon: String
    /// Space above and below the label, the same in every card.
    private let verticalPadding: CGFloat = 10

    var body: some View {
        // The icon sits at its own width (no icon column), so it starts where the rows' text does.
        // The gap keeps the label as far from the drawn glyph as it was with the column.
        HStack(spacing: 8) {
            // A size under the rows' 17pt icons, so the header reads as a label, not a row.
            Image(icon)
                .font(.system(size: 15, weight: .semibold))
                .frame(height: 22)
                .accessibilityHidden(true)
            Text(title)
                .font(.marlow(.callout, .semibold))
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 0)
        }
        .foregroundStyle(Color.textSecondary)
        // 2pt short of the rows' 18pt inset: the icon's own side bearing (~2pt) brings the drawn
        // glyph's left edge onto the rows' text edge.
        .padding(.leading, 16)
        .padding(.trailing, 18)
        .padding(.vertical, verticalPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        // Dark mode runs the other way: lighter at the top, fading into the card.
        // In a plain rectangle, so the fade runs square into the bottom corners; the card clips the top ones.
        .background(LinearGradient(colors: colorScheme == .dark ? [.cardHeaderFill, .cardFill] : [.cardFill, .cardHeaderFill],  // design-check: allow (card header fade, asked for 2026-12-16)
                                   startPoint: .top, endPoint: .bottom), in: Rectangle())
    }
}

struct KeyValueRow: View {
    /// A gray icon in the leading column; none in cards whose header carries the icon.
    var symbol: String? = nil
    let label: String
    let value: String
    var secret = false
    var copyable = false
    /// A number to call from a phone button on the right, and what VoiceOver calls the button.
    var call: (number: String, label: String)? = nil
    /// Shows a directions button that opens a menu of the installed map apps, routed to this address.
    var directions = false

    @State private var revealed = false
    @State private var copied = false

    var body: some View {
        HStack(alignment: .top, spacing: InfoCardMetrics.gap) {
            if let symbol {
                Image(symbol)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(Color.textSecondary)
                    .frame(width: InfoCardMetrics.iconColumn, height: 22)
            }
            VStack(alignment: .leading, spacing: 2) {
                // Bold gray label over plain black content.
                Text(label).font(.marlow(.callout, .semibold)).foregroundStyle(Color.textSecondary)
                Text(secret && !revealed ? String(repeating: "•", count: max(value.count, 4)) : value)
                    .font(.marlow(.callout))
                    .foregroundStyle(Color.primary)
                    .contentTransition(.identity)
                    .textSelection(.enabled)
            }
            Spacer(minLength: 8)
            // Gray circles side by side; each keeps a 44pt-tall target.
            HStack(spacing: 8) { actions }
        }
    }

    @ViewBuilder private var actions: some View {
            if secret {
                // Shows the action: the open eye reveals, the crossed-out eye hides again.
                Button { withAnimation(.marlowMoveOrFade) { revealed.toggle() } } label: {
                    Image(revealed ? "eye-off" : "eye")
                        .font(.system(size: 14, weight: .semibold))
                        .contentTransition(.symbolEffect(.replace, options: .speed(2)))
                        .rowActionCircle()
                }
                .buttonStyle(PressableStyle())
                .accessibilityLabel(revealed ? "Hide \(label)" : "Show \(label)")
            }
            if copyable {
                Button {
                    UIPasteboard.general.string = value
                    withAnimation(.marlowMoveOrFade) { copied = true }
                } label: {
                    Image(copied ? "check-circle" : "copy")
                        .font(.system(size: 14, weight: .semibold))
                        // The copy icon swaps to a check as one symbol, not two overlapping images.
                        .contentTransition(.symbolEffect(.replace, options: .speed(2)))
                        .rowActionCircle()
                }
                .buttonStyle(PressableStyle())
                .accessibilityLabel(copied ? "Copied \(label)" : "Copy \(label)")
                .copiedFeedback($copied)
            }
            if directions {
                DirectionsMenu(address: value)
            }
            if let call, let url = telURL(call.number) {
                Link(destination: url) {
                    Image("phone")
                        .font(.system(size: 14, weight: .semibold))
                        .rowActionCircle()
                }
                .buttonStyle(PressableStyle())
                .accessibilityLabel(call.label)
            }
    }
}

extension View {
    /// A row's action icon (call, directions, copy, show) in a 32pt gray circle, like the contact
    /// buttons, inside a 44pt-tall tap target so the row doesn't grow.
    func rowActionCircle() -> some View {
        foregroundStyle(Color.controlInk)
            .frame(width: 32, height: 32)
            .background(Color.fieldFill, in: Circle())
            .frame(height: 44)
            .contentShape(Rectangle())
    }
}

// MARK: - Flow layout for chips

struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    var verticalSpacing: CGFloat?

    private var rowSpacing: CGFloat { verticalSpacing ?? spacing }

    /// Breaks subviews into rows that fit `maxWidth`. Sizing and placement both use this, so
    /// they always agree on where rows break (they used to differ by sub-point rounding, which
    /// pushed the last item onto a row the container hadn't made room for).
    private func rows(_ subviews: Subviews, maxWidth: CGFloat) -> [[(index: Int, size: CGSize)]] {
        var rows: [[(index: Int, size: CGSize)]] = [[]]
        var x: CGFloat = 0
        for (i, subview) in subviews.enumerated() {
            let size = subview.sizeThatFits(.unspecified)
            // A half-point of slack absorbs pixel rounding of the bounds.
            if x > 0, x + size.width > maxWidth + 0.5 {
                rows.append([])
                x = 0
            }
            rows[rows.count - 1].append((i, size))
            x += size.width + spacing
        }
        return rows
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = rows(subviews, maxWidth: proposal.width ?? .infinity)
        let width = rows.map { row in
            row.reduce(0) { $0 + $1.size.width } + spacing * CGFloat(max(row.count - 1, 0))
        }.max() ?? 0
        let heights = rows.map { $0.map(\.size.height).max() ?? 0 }
        let height = heights.reduce(0, +) + rowSpacing * CGFloat(max(rows.count - 1, 0))
        return CGSize(width: width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        // Wrap against the same width that sizing used, not the (narrower) width it returned.
        var y = bounds.minY
        for row in rows(subviews, maxWidth: proposal.width ?? bounds.width) {
            var x = bounds.minX
            let rowHeight = row.map(\.size.height).max() ?? 0
            for item in row {
                subviews[item.index].place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(item.size))
                x += item.size.width + spacing
            }
            y += rowHeight + rowSpacing
        }
    }
}

// MARK: - Phone helper

/// A directions button for an address row. Tapping it opens a menu of the map apps on the phone
/// (Apple Maps always, Google Maps and Waze when installed); each opens with the route to the address.
struct DirectionsMenu: View {
    let address: String
    @Environment(\.openURL) private var openURL

    var body: some View {
        Menu {
            ForEach(MapApp.installed, id: \.self) { app in
                Button(app.name) {
                    if let url = app.directionsURL(to: address) { openURL(url) }
                }
            }
        } label: {
            Image("directions")
                .font(.system(size: 14, weight: .semibold))
                .rowActionCircle()
        }
        // Drawn as a button, so it shrinks on press like the other row buttons.
        .menuStyle(.button)
        .buttonStyle(PressableStyle())
        .accessibilityLabel("Directions")
    }
}

enum MapApp: CaseIterable {
    case apple, google, waze

    var name: String {
        switch self {
        case .apple: "Apple Maps"
        case .google: "Google Maps"
        case .waze: "Waze"
        }
    }

    /// Apple Maps is always there; the others only when their URL scheme answers
    /// (listed under LSApplicationQueriesSchemes in Info.plist).
    @MainActor static var installed: [MapApp] {
        allCases.filter { app in
            switch app {
            case .apple: true
            case .google: UIApplication.shared.canOpenURL(URL(string: "comgooglemaps://")!)
            case .waze: UIApplication.shared.canOpenURL(URL(string: "waze://")!)
            }
        }
    }

    func directionsURL(to address: String) -> URL? {
        let q = address.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        return switch self {
        case .apple: URL(string: "maps://?daddr=\(q)")
        case .google: URL(string: "comgooglemaps://?daddr=\(q)&directionsmode=driving")
        case .waze: URL(string: "waze://?q=\(q)&navigate=yes")
        }
    }
}

func telURL(_ phone: String) -> URL? {
    URL(string: "tel:\(phone.filter { $0.isNumber || $0 == "+" })")
}


// MARK: - Card outline

/// The hairline around cards and the week strip's selected tile: no shadow, just a 0.5pt edge
/// drawn inside the shape. In dark mode a black line vanishes against the black page, so it
/// turns white, like the system's dark-mode hairlines.
struct CardOutline<S: InsettableShape>: ViewModifier {
    let shape: S
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.displayScale) private var scale

    func body(content: Content) -> some View {
        content.overlay {
            // Snapped to whole device pixels: a true 0.5pt line is 1.5px on a 3x screen and
            // antialiases into a faint smear along straight edges.
            shape.strokeBorder(colorScheme == .dark ? Color.white.opacity(0.14) : Color.black.opacity(0.1),
                               lineWidth: Hairline.width(scale))
        }
    }
}

extension View {
    func cardOutline<S: InsettableShape>(_ shape: S) -> some View {
        modifier(CardOutline(shape: shape))
    }
}

/// White surface lifted by a soft two-layer shadow and a hairline ring, used by every card.
/// In dark mode the ring turns white and the shadow deepens so it still reads on black.
struct LayeredShadow<S: InsettableShape>: ViewModifier {
    let shape: S
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.displayScale) private var scale

    func body(content: Content) -> some View {
        let dark = colorScheme == .dark
        let ring = Hairline.width(scale)
        content.background {
            ZStack {
                shape.fill(.black.opacity(dark ? 0.4 : 0.04)).offset(y: 2).blur(radius: 2)
                shape.inset(by: 1).fill(.black.opacity(dark ? 0.5 : 0.06)).offset(y: 1).blur(radius: 1)
                // Pixel-snapped hairline ring just outside the edge, no blur.
                shape.inset(by: -ring / 2).stroke(dark ? Color.white.opacity(0.14) : Color.black.opacity(0.06), lineWidth: ring)
            }
        }
    }
}

extension View {
    func layeredShadow<S: InsettableShape>(_ shape: S) -> some View {
        modifier(LayeredShadow(shape: shape))
    }
}

// MARK: - Sheets

extension View {
    /// Sheets get a solid background instead of the system's translucent glass.
    func solidSheet() -> some View {
        presentationBackground(Color.surface)
    }
}

// MARK: - Form sections

/// A titled group in a sheet on the page background: header, content, optional footer.
/// Text inputs go in directly with `.fieldStyle()` (as in onboarding); other controls go in `CardRows`.
struct FormGroup<Content: View>: View {
    let title: String
    var footer: Text? = nil
    @ViewBuilder let content: Content

    init(_ title: String, footer: Text? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.footer = footer
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if !title.isEmpty {
                Text(title).formHeaderStyle().foregroundStyle(Color.textTertiary).padding(.horizontal, 16)
            }
            VStack(alignment: .leading, spacing: 10) { content }
            if let footer {
                footer.formFooterStyle().foregroundStyle(Color.textSecondary).padding(.horizontal, 16)
            }
        }
    }
}

/// Rows of controls (pickers, toggles, choices) in one white outlined card, split by `FormDivider`s.
struct CardRows<Content: View>: View {
    @ViewBuilder let content: Content
    @Environment(\.flatCards) private var flat
    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 24, style: .continuous)
        VStack(spacing: 0) { content }
            .background(Color.cardFill, in: shape)
            .cardSurface(shape, flat: flat)
    }
}

/// A titled group whose content is a single `CardRows` card.
struct FormCard<Content: View>: View {
    let title: String
    var footer: Text? = nil
    @ViewBuilder let content: Content

    init(_ title: String, footer: Text? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.footer = footer
        self.content = content()
    }

    var body: some View {
        FormGroup(title, footer: footer) { CardRows { content } }
    }
}

/// A scrolling sheet body on the page background, padded like the app's pages.
struct SheetForm<Content: View>: View {
    @ViewBuilder let content: Content
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) { content }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 32)
                // A tap on the page between the cards puts the keyboard away. Behind the content,
                // so fields and buttons still get their own taps.
                .background {
                    Color.clear.contentShape(Rectangle()).onTapGesture { dismissKeyboard() }
                }
        }
        .scrollDismissesKeyboard(.interactively)
        .background(Color.pageBackground.ignoresSafeArea())
    }
}

/// Puts away the keyboard, whichever field has it (SwiftUI or UIKit).
@MainActor func dismissKeyboard() {
    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
}

/// A picker as a card row: label on the left in ink, the chosen value on the right in secondary gray.
struct MenuRow<Value: Hashable, Options: View>: View {
    let label: String
    @Binding var selection: Value
    @ViewBuilder let options: Options
    init(_ label: String, selection: Binding<Value>, @ViewBuilder options: () -> Options) {
        self.label = label
        _selection = selection
        self.options = options()
    }
    var body: some View {
        HStack {
            Text(label)
            Spacer(minLength: 8)
            Picker(label, selection: $selection) { options }
                .labelsHidden()
                .pickerStyle(.menu)
                // The menu's label takes the tint: the value reads secondary, like every value on the right of a row.
                .tint(Color.textSecondary)
        }
        .formRow()
    }
}

/// The app's divider: a 0.5pt line in the system separator color (thinner than `Divider`).
/// It's snapped to whole device pixels so it stays crisp instead of blurring into an antialiased
/// line, and is a touch lighter than the card outline so rows inside a card don't compete with its edge.
struct Hairline: View {
    @Environment(\.displayScale) private var scale
    @Environment(\.colorScheme) private var colorScheme
    var body: some View {
        Rectangle()
            .fill(colorScheme == .dark ? Color.white.opacity(0.11) : Color.black.opacity(0.08))
            .frame(height: Hairline.width(scale))
    }

    /// 0.5pt rounded to whole device pixels (2px on 3x, 1px on 2x).
    static func width(_ scale: CGFloat) -> CGFloat { max(1, (0.5 * scale).rounded()) / scale }
}

/// Hairline between rows inside `CardRows`, inset on both sides to the row padding, like the
/// dividers in the app's other cards (it doesn't run to the card's trailing edge).
struct FormDivider: View {
    var body: some View { Hairline().padding(.horizontal, 16) }
}

extension View {
    /// An onboarding-style field with a small label above it, so a filled field still says what it is.
    func labeledField(_ label: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            // Same size and gray as section titles, so every title in a form matches.
            Text(label)
                .formHeaderStyle()
                .foregroundStyle(Color.textTertiary)
                .padding(.leading, 16)
            fieldStyle()
        }
    }

    /// Padding for one row inside `CardRows`.
    func formRow() -> some View {
        padding(.horizontal, 16).padding(.vertical, 12).frame(minHeight: 52)
    }
}

extension View {
    /// Section header text in forms and lists: Allo instead of the system's small gray caps.
    func formHeaderStyle() -> some View {
        font(.marlow(.callout, .semibold)).textCase(nil)
    }

    /// Section footer text in forms and lists.
    func formFooterStyle() -> some View {
        font(.marlowSecondary(.footnote))
    }
}

/// A form section header set in Allo.
struct FormHeader: View {
    let title: String
    var body: some View { Text(title).formHeaderStyle() }
}

extension Section where Parent == FormHeader, Footer == EmptyView, Content: View {
    /// A form section with a plain-string header set in Allo.
    init(styledHeader title: String, @ViewBuilder content: () -> Content) {
        self.init(content: content, header: { FormHeader(title: title) })
    }
}

extension View {
    /// For copy buttons: a soft tap when copying, then the checkmark turns back into the
    /// copy icon after a moment so the button can be used again.
    func copiedFeedback(_ copied: Binding<Bool>) -> some View {
        self
            .marlowFeedback(trigger: copied.wrappedValue) { _, new in new ? .marlowTick : nil }
            .task(id: copied.wrappedValue) {
                guard copied.wrappedValue else { return }
                guard (try? await Task.sleep(for: .seconds(1.5))) != nil else { return }
                withAnimation(.marlowMoveOrFade) { copied.wrappedValue = false }
            }
    }
}

// MARK: - Haptics

/// The app's haptic tiers. Every one is a soft impact; weight says how much the action matters.
/// Text links, Back/Skip/Cancel, menus, typing and anything that opens a system sheet get none.
struct MarlowHaptic: Equatable {
    let intensity: CGFloat
    /// A crisp tap from the rigid generator instead of the soft one.
    var sharp = false
    /// Seconds of continuous rumble, played through Core Haptics, instead of a single tap.
    var rumble: TimeInterval?

    /// The primary button: moving forward, committing, finishing.
    static let marlowPrimary = MarlowHaptic(intensity: 1.0)
    /// Something didn't go through, like a bad invite code.
    static let marlowError = MarlowHaptic(intensity: 0.9)
    /// Picking an option: a role, species, size, chip or toggle.
    static let marlowSelect = MarlowHaptic(intensity: 0.75)
    /// Small adjustments and confirmations: steppers, swatches, calendar days, copying.
    static let marlowTick = MarlowHaptic(intensity: 0.6)
    /// A long press opening a menu: short and sharp.
    static let marlowSnap = MarlowHaptic(intensity: 0.8, sharp: true)
    /// A light rumble: something now needs holding, like Hold to undo.
    static let marlowRumble = MarlowHaptic(intensity: 0.45, rumble: 0.3)
    /// Runs for as long as a hold-to-confirm takes, building as it goes. `Haptics.stop()` cuts it short.
    static func marlowHold(_ seconds: TimeInterval) -> MarlowHaptic { MarlowHaptic(intensity: 0.6, rumble: seconds) }
}

/// Plays haptics through one soft generator that stays prepared, so the Taptic Engine is awake
/// and each one fires the moment its value changes. SwiftUI's `.sensoryFeedback` waits for the
/// next render and lets the engine sleep, so taps that also navigate sometimes lost theirs.
@MainActor
enum Haptics {
    private static let generator = UIImpactFeedbackGenerator(style: .soft)
    private static let sharpGenerator = UIImpactFeedbackGenerator(style: .rigid)
    private static var engine: CHHapticEngine?
    private static var rumblePlayer: CHHapticPatternPlayer?

    static func prepare() { generator.prepare() }

    static func play(_ haptic: MarlowHaptic) {
        if let seconds = haptic.rumble {
            rumble(for: seconds, intensity: haptic.intensity)
        } else if haptic.sharp {
            sharpGenerator.impactOccurred(intensity: haptic.intensity)
        } else {
            generator.impactOccurred(intensity: haptic.intensity)
            generator.prepare()
        }
    }

    /// Stops a rumble that's still running.
    static func stop() {
        try? rumblePlayer?.stop(atTime: CHHapticTimeImmediate)
        rumblePlayer = nil
    }

    /// A low, soft continuous buzz. Longer ones build from faint to `intensity`, so a hold feels like it's getting somewhere.
    private static func rumble(for seconds: TimeInterval, intensity: CGFloat) {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        stop()
        do {
            let engine = try runningEngine()
            let event = CHHapticEvent(eventType: .hapticContinuous, parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: Float(intensity)),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.15),
            ], relativeTime: 0, duration: seconds)
            let start: Float = seconds > 1 ? 0.35 : 1
            let ramp = CHHapticParameterCurve(parameterID: .hapticIntensityControl, controlPoints: [
                .init(relativeTime: 0, value: start),
                .init(relativeTime: seconds, value: 1),
            ], relativeTime: 0)
            let player = try engine.makePlayer(with: CHHapticPattern(events: [event], parameterCurves: [ramp]))
            try player.start(atTime: CHHapticTimeImmediate)
            rumblePlayer = player
        } catch {
            self.engine = nil
        }
    }

    private static func runningEngine() throws -> CHHapticEngine {
        if let engine {
            try engine.start()
            return engine
        }
        let engine = try CHHapticEngine()
        engine.playsHapticsOnly = true
        engine.isAutoShutdownEnabled = true
        // Coming back from the background or a reset, start it again on the next rumble.
        engine.resetHandler = { Task { @MainActor in Haptics.engine = nil } }
        engine.stoppedHandler = { _ in Task { @MainActor in Haptics.rumblePlayer = nil } }
        try engine.start()
        self.engine = engine
        return engine
    }
}

extension View {
    /// Plays a haptic whenever `trigger` changes.
    func marlowFeedback<T: Equatable>(_ haptic: MarlowHaptic, trigger: T) -> some View {
        onAppear { Haptics.prepare() }
            .onChange(of: trigger) { Haptics.play(haptic) }
    }

    /// Plays the haptic the closure picks for a change of `trigger`, or none for nil.
    func marlowFeedback<T: Equatable>(trigger: T, _ haptic: @escaping (T, T) -> MarlowHaptic?) -> some View {
        onAppear { Haptics.prepare() }
            .onChange(of: trigger) { old, new in
                if let haptic = haptic(old, new) { Haptics.play(haptic) }
            }
    }
}

/// A segmented control in the native shape (a capsule track with a white thumb that slides
/// to the selection) on a lighter track than UIKit allows; UISegmentedControl lays a fixed
/// grey over any background colour.
struct SegmentedPicker<Value: Hashable>: View {
    @Binding var selection: Value
    let options: [(label: String, value: Value)]
    @Namespace private var thumb
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(selection: Binding<Value>, options: [(label: String, value: Value)]) {
        _selection = selection
        self.options = options
    }

    var body: some View {
        HStack(spacing: 0) {
            ForEach(options, id: \.value) { option in
                let isSelected = option.value == selection
                Button {
                    guard !isSelected else { return }
                    UISelectionFeedbackGenerator().selectionChanged()
                    selection = option.value
                } label: {
                    Text(option.label)
                        .font(.marlow(.footnote, isSelected ? .semibold : .medium))
                        .foregroundStyle(Color.primary)
                        .contentTransition(.identity)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .frame(maxWidth: .infinity, minHeight: 32)
                        .contentShape(Capsule())
                        .background {
                            if isSelected {
                                Capsule()
                                    .fill(colorScheme == .dark ? Color(white: 0.36) : .white)
                                    .shadow(color: .black.opacity(0.08), radius: 3, y: 1)
                                    .matchedGeometryEffect(id: "thumb", in: thumb)
                            }
                        }
                }
                .buttonStyle(InstantSelectStyle())
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(2)
        .background(Capsule().fill(colorScheme == .dark ? Color.white.opacity(0.08) : Color(white: 0.96)))
        // Only the thumb slides; what the picker controls changes instantly.
        .animation(reduceMotion ? nil : .marlowMove, value: selection)
    }
}

extension View {
    /// A card of tappable icon rows. Tighter top and bottom than other cards, since the rows carry
    /// their own padding; `top` is wider for a card that starts with content other than a row.
    func rowCard(top: CGFloat = 8, bottom: CGFloat = 8) -> some View {
        padding(.horizontal, 18)
            .padding(.top, top)
            .padding(.bottom, bottom)
            .card(padding: 0)
    }
}

// MARK: - Anchored menu

/// A clear button laid over a whole card that opens `menu` on tap, coming out of `anchor` (a point in
/// the card, such as a trailing chevron) instead of from the whole card. SwiftUI's `Menu` always
/// attaches to its entire label, which put the menu over the card.
struct AnchoredMenuButton: UIViewRepresentable {
    let menu: UIMenu
    /// Mirrors the touch, so the card can draw its press.
    @Binding var isPressed: Bool
    /// Where the menu attaches, from the button's bounds.
    let anchor: (CGRect) -> CGPoint

    func makeUIView(context: Context) -> MenuButton {
        let button = MenuButton(type: .custom)
        button.showsMenuAsPrimaryAction = true
        button.backgroundColor = .clear
        update(button)
        return button
    }

    func updateUIView(_ button: MenuButton, context: Context) { update(button) }

    private func update(_ button: MenuButton) {
        button.menu = menu
        button.anchor = anchor
        let pressed = $isPressed
        button.onHighlight = { highlighted in
            if pressed.wrappedValue != highlighted { pressed.wrappedValue = highlighted }
        }
    }

    final class MenuButton: UIButton {
        var anchor: (CGRect) -> CGPoint = { CGPoint(x: $0.midX, y: $0.midY) }
        var onHighlight: (Bool) -> Void = { _ in }

        override var isHighlighted: Bool {
            didSet { if isHighlighted != oldValue { onHighlight(isHighlighted) } }
        }

        override func menuAttachmentPoint(for configuration: UIContextMenuConfiguration) -> CGPoint {
            anchor(bounds)
        }
    }
}

// MARK: - Steady text field

extension View {
    /// For a `TextField("")` that takes focus as its screen appears: draws the placeholder itself and pins
    /// the field to the font's line height, so nothing moves when the keyboard comes up. With Allo, UIKit's
    /// editor lays the field out a little taller once editing starts and nudges its own placeholder along
    /// as the caret appears.
    func steadyField(_ placeholder: String, isEmpty: Bool, style: MarlowTextStyle, weight: Font.Weight? = nil) -> some View {
        let font = AlloFont.uiFont(size: style.size, weight: AlloFont.value(for: weight ?? style.defaultWeight))
        return self
            .font(.marlow(style, weight))
            .frame(height: ceil(font.lineHeight))
            // Behind the field, so the caret draws over it, starting where typed text will.
            .background(alignment: .leading) {
                if isEmpty {
                    Text(placeholder)
                        .font(.marlow(style, weight))
                        .foregroundStyle(Color(.placeholderText))
                        .lineLimit(1)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
            }
            .accessibilityLabel(placeholder)
    }
}
