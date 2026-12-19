import SwiftUI
import UIKit
import CoreText

// MARK: - Allo font

/// Registers the bundled Allo variable font and vends it at any weight.
enum AlloFont {
    private static var postScriptName = "AlloVariable-Regular"
    private static var familyName = "Allo Variable"
    private static var cache: [String: UIFont] = [:]
    /// The text size the user picked in Settings. RootView keeps this in sync so Allo scales with Dynamic Type.
    private static var contentSize: UIContentSizeCategory = .large

    static func setContentSize(_ size: DynamicTypeSize) {
        contentSize = UIContentSizeCategory(size)
    }

    /// OpenType 'wght' axis tag.
    private static let weightAxis = 0x77676874
    /// Allo's 'ROND' axis: 0 is square, 50 the default, 100 fully round.
    private static let roundnessAxis = 0x524F4E44
    private static let roundness: CGFloat = 75

    static func register() {
        guard let url = Bundle.main.url(forResource: "AlloVariable", withExtension: "ttf") else {
            print("⚠️ AlloVariable.ttf missing from bundle — falling back to system font")
            return
        }
        CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        if let descriptors = CTFontManagerCreateFontDescriptorsFromURL(url as CFURL) as? [CTFontDescriptor],
           let first = descriptors.first {
            if let name = CTFontDescriptorCopyAttribute(first, kCTFontNameAttribute) as? String {
                postScriptName = name
            }
            if let family = CTFontDescriptorCopyAttribute(first, kCTFontFamilyNameAttribute) as? String {
                familyName = family
            }
        }
    }

    static func uiFont(size: CGFloat, weight: CGFloat) -> UIFont {
        let key = "\(size)-\(weight)-\(contentSize.rawValue)"
        if let cached = cache[key] { return cached }
        let variationKey = UIFontDescriptor.AttributeName(rawValue: kCTFontVariationAttribute as String)
        let descriptor = UIFontDescriptor(fontAttributes: [
            .name: postScriptName,
            .family: familyName,
            variationKey: [weightAxis: weight, roundnessAxis: roundness],
        ])
        let base = UIFont(descriptor: descriptor, size: size)
        // Scale relative to the default (Large) size, capped at 2x so layouts stay intact.
        let font = UIFontMetrics.default.scaledFont(
            for: base,
            maximumPointSize: size * 2,
            compatibleWith: UITraitCollection(preferredContentSizeCategory: contentSize)
        )
        cache[key] = font
        return font
    }

    static func value(for weight: Font.Weight) -> CGFloat {
        if weight == .black { return 900 }
        if weight == .heavy { return 800 }
        if weight == .bold { return 700 }
        if weight == .semibold { return 600 }
        if weight == .medium { return 530 }
        if weight == .light { return 300 }
        if weight == .thin { return 200 }
        if weight == .ultraLight { return 100 }
        // Allo's 400 reads thin on screen, so regular sits a little heavier.
        return 450
    }

    /// Navigation bar titles in Allo.
    @MainActor
    static func applyAppearance() {
        let large = uiFont(size: MarlowTextStyle.largeTitle.size, weight: 700)
        let inline = uiFont(size: 17, weight: 600)
        UINavigationBar.appearance().largeTitleTextAttributes = [.font: large, .kern: MarlowTextStyle.largeTitle.tracking]
        UINavigationBar.appearance().titleTextAttributes = [.font: inline]
    }
}

/// The app's type scale. Every piece of text picks a role; the role sets the size,
/// and headings carry their own weight so a role is one decision, not three.
enum MarlowTextStyle {
    /// Tiny badges ("Soon", counts).
    case caption
    /// Small buttons, chips, notes.
    case footnote
    /// Secondary lines, labels, small row titles.
    case subhead
    /// Row titles and card text.
    case callout
    /// Default reading size.
    case body
    /// Section headings, card titles, primary button labels.
    case title3
    /// Screen-section headings.
    case title2
    /// Sheet and page titles.
    case title
    /// Onboarding and full-screen titles.
    case largeTitle
    /// Hero numbers and the wordmark.
    case display

    var size: CGFloat {
        switch self {
        case .caption: 12
        case .footnote: 14
        case .subhead: 15
        case .callout: 16
        case .body: 17
        case .title3: 19
        case .title2: 22
        case .title: 28
        case .largeTitle: 32
        case .display: 44
        }
    }

    /// Large headings pull in slightly (-0.015em to -0.02em) so they read as one shape; text stays at 0.
    var tracking: CGFloat {
        switch self {
        case .title: size * -0.015
        case .largeTitle, .display: size * -0.02
        default: 0
        }
    }

    var defaultWeight: Font.Weight {
        switch self {
        case .caption, .title3: .semibold
        case .title2, .title, .largeTitle, .display: .bold
        case .footnote, .subhead, .callout, .body: .regular
        }
    }
}

extension View {
    /// Sets a role's font and its tracking together. Use this for headings; `.font(.marlow(_:))` is fine for text.
    func marlowFont(_ style: MarlowTextStyle, _ weight: Font.Weight? = nil) -> some View {
        font(.marlow(style, weight)).tracking(style.tracking)
    }
}

extension Font {
    /// Allo at a role on the type scale, at the role's own weight unless one is given.
    static func marlow(_ style: MarlowTextStyle, _ weight: Font.Weight? = nil) -> Font {
        allo(style.size, weight ?? style.defaultWeight)
    }

    /// Gray secondary text: heavier than regular (470) so it holds up in gray at small sizes.
    static func marlowSecondary(_ style: MarlowTextStyle) -> Font {
        Font(AlloFont.uiFont(size: style.size, weight: 470) as CTFont)
    }

    /// Text typed into inputs, a step heavier than body text.
    static var alloInput: Font { marlow(.body, .medium) }

    /// Allo at an arbitrary size. Prefer `marlow(_:)`; this is for one-off display numerals.
    static func allo(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
        Font(AlloFont.uiFont(size: size, weight: AlloFont.value(for: weight)) as CTFont)
    }
}

// MARK: - Colors

extension ShapeStyle where Self == Color {
    /// Kibble brown, #A8724A: the Food category color. Brown so food doesn't read as the orange brand accent,
    /// and a hue no other task kind uses.
    static var foodBrown: Color { Color(red: 0.66, green: 0.45, blue: 0.29) }
    /// Brand orange, #FF7F3A. Marks progress, selection
    /// (outlines, checkmarks, selected icons) and brand moments.
    /// About 2.5:1 on white, so never for text. Primary buttons put white labels on it by design (DESIGN.md › Color).
    static var marlowOrange: Color { Color(red: 1.0, green: 0.498, blue: 0.227) }
    /// A deeper shade of brand orange, #E8642A: the mascot's ears, haunches and tail.
    /// 3.3:1 on white, so for large display text and shapes only.
    static var marlowOrangeShade: Color { Color(red: 232 / 255, green: 100 / 255, blue: 42 / 255) }
    static var marlowGreen: Color { Color(red: 0.13, green: 0.62, blue: 0.33) }

    // Two accents. Brand orange fills primary buttons (in sheets too) and marks progress,
    // selection (outlines, checkmarks, selected chips and icons) and brand moments (avatars,
    // illustrations, the welcome hero, the unread dot). Ink is for icons on glass, menu icons and emphasis.
    /// Action accent: #1F1B24 (16.9:1 on white), flipping to white in dark mode.
    /// Works as text, icon and fill alike.
    static var ink: Color { adaptive(light: (31, 27, 36), dark: (255, 255, 255)) }
    /// Text and icons placed on an `ink` fill.
    static var onInk: Color { adaptive(light: (255, 255, 255), dark: (31, 27, 36)) }
    /// Toggles are brand orange when on. Not ink: an ink track would vanish behind the white knob in dark mode.
    static var toggleTint: Color { .marlowOrange }
    /// Dark brand orange for text and icons on a light orange fill, like a selected tag.
    /// 5.6:1 on white; a lighter orange in dark mode.
    static var marlowOrangeText: Color { adaptive(light: (179, 66, 0), dark: (255, 150, 85)) }
    /// Green for text and small icons.
    static var marlowGreenText: Color { adaptive(light: (27, 131, 69), dark: (48, 209, 88)) }
    /// Text on a pale green banner or capsule: 6:1 on the 10% green tint, where `marlowGreenText` only reaches 4.3:1.
    static var onGreenTint: Color { adaptive(light: (20, 105, 55), dark: (110, 220, 140)) }
    /// Text on a pale red capsule, like Hold to undo.
    static var onRedTint: Color { adaptive(light: (170, 25, 25), dark: (255, 130, 120)) }
    /// Pale red behind red text, as on the "can't eat" tags. A clean pink rather than `dangerText` at low opacity,
    /// which mixed into a muddy pink-brown on white. `dangerText` on it is 5.3:1.
    static var redTintFill: Color { adaptive(light: (255, 236, 236), dark: (74, 30, 30)) }
    /// The bottom of a card header's gradient, which fades down from `cardFill`: a warm off-white (#F8F7F5).
    /// In dark mode it's the top, fading down into `cardFill`.
    static var cardHeaderFill: Color { adaptive(light: (248, 247, 245), dark: (38, 38, 41)) }
    /// Red for errors and warnings.
    static var dangerText: Color { adaptive(light: (200, 30, 30), dark: (255, 105, 97)) }
    // Gray text steps evenly between ink and the background, so secondary and tertiary
    // read as two distinct levels rather than "gray" and "barely there".
    /// Secondary gray text: 5.5:1 on white, 8.3:1 on black.
    static var textSecondary: Color { adaptive(light: (104, 104, 110), dark: (162, 162, 168)) }

    /// Text and icons on gray secondary controls: `fieldFill` capsules and circles, glass buttons and unselected chips.
    /// Between ink (15:1 on `fieldFill`, too heavy beside the orange primary) and `textSecondary` (5:1, which read as
    /// disabled): 7.6:1 on `fieldFill` in light mode and 8.4:1 in dark, so AAA at any size.
    static var controlInk: Color { adaptive(light: (76, 76, 82), dark: (200, 200, 206)) }

    /// Page dots over the black photo lightbox.
    static var lightboxPageIndicatorBackground: Color { .white.opacity(0.08) }
    static var lightboxPageIndicatorSelected: Color { .white }
    static var lightboxPageIndicatorUnselected: Color { .white.opacity(0.55) }

    /// Tertiary gray for low-priority metadata such as timestamps: 3.3:1 on white, 4.7:1 on black, so
    /// keep it to short, supporting text that never carries meaning on its own.
    static var textTertiary: Color { adaptive(light: (140, 140, 146), dark: (118, 118, 124)) }

    private static func adaptive(light: (Int, Int, Int), dark: (Int, Int, Int)) -> Color {
        func ui(_ c: (Int, Int, Int)) -> UIColor {
            UIColor(red: CGFloat(c.0)/255, green: CGFloat(c.1)/255, blue: CGFloat(c.2)/255, alpha: 1)
        }
        return Color(UIColor { $0.userInterfaceStyle == .dark ? ui(dark) : ui(light) })
    }
    /// Gray fill for inputs: text fields, photo pickers, the date calendar.
    /// Dark mode steps up to gray 5: sheets sit on an elevated #1C1C1E, where gray 6 vanished.
    static var fieldFill: Color { adaptive(light: (242, 242, 247), dark: (44, 44, 46)) }
    /// The gray behind the app while the pets drawer is out.
    static var drawerBackground: Color { adaptive(light: (242, 242, 242), dark: (20, 20, 23)) }
    /// The welcome screen's orbit bubbles: white, or dark gray (#303034) in dark mode, where white glared.
    /// Their icons are `textSecondary`.
    static var bubbleFill: Color { adaptive(light: (255, 255, 255), dark: (48, 48, 52)) }
    /// Page background behind the white cards: a barely-there gray so the cards lift off it.
    /// Dark mode is a soft near-black (#121214) rather than pure black; cards sit a step lighter (`cardFill`).
    static var pageBackground: Color { adaptive(light: (250, 250, 251), dark: (18, 18, 20)) }
    /// Cards, sheets and other surfaces. Replaces `systemBackground`, whose pure black felt too harsh in dark mode:
    /// base surfaces match the page (#121214); elevated ones (sheets, popovers) keep the system's #1C1C1E.
    static var surface: Color {
        Color(UIColor { t in
            guard t.userInterfaceStyle == .dark else { return .white }
            let v: CGFloat = t.userInterfaceLevel == .elevated ? 28 : 18
            return UIColor(red: v/255, green: v/255, blue: (v + 2)/255, alpha: 1)
        })
    }
    /// Cards and tiles that sit on a page or sheet. White in light mode; in dark mode a step lighter than
    /// what's behind it so cards read as raised: #1E1E21 on the page (#121214), #242428 on a sheet (#1C1C1E).
    static var cardFill: Color {
        Color(UIColor { t in
            guard t.userInterfaceStyle == .dark else { return .white }
            let v: CGFloat = t.userInterfaceLevel == .elevated ? 36 : 30
            return UIColor(red: v/255, green: v/255, blue: (v + 3)/255, alpha: 1)
        })
    }
}

// MARK: - Category palette

/// The colors for task kinds, pet avatars and the note scanner: bright, near Apple's system colors.
/// Brand orange and food brown stay outside it.
enum MarlowPalette {
    static let pink = unit(1.0, 0.42, 0.68)     // #FF6BAD
    static let purple = unit(0.56, 0.40, 0.95)  // #8F66F2
    static let blue = unit(0.20, 0.58, 1.0)     // #3394FF
    static let teal = unit(0.10, 0.68, 0.70)    // #1AADB2
    static let green = unit(0.20, 0.72, 0.45)   // #33B873
    static let red = unit(0.93, 0.30, 0.30)     // #ED4C4C
    static let yellow = unit(0.95, 0.66, 0.10)  // #F2A81A
    static let indigo = unit(0.33, 0.38, 0.88)  // #5461E0
    /// Task kinds with their own hue: medication a rosier red, bathroom a deeper yellow,
    /// grooming a lighter indigo than the pet colors.
    static let rose = unit(0.95, 0.30, 0.40)    // #F24C66
    static let mustard = unit(0.90, 0.66, 0.10) // #E6A81A
    static let periwinkle = unit(0.36, 0.42, 0.90) // #5C6BE6
    /// The tenth pet avatar color.
    static let brown = unit(0.62, 0.45, 0.33)   // #9E7354

    private static func unit(_ r: Double, _ g: Double, _ b: Double) -> Color {
        Color(red: r, green: g, blue: b)
    }
}

// MARK: - Dates

extension Date {
    var timeString: String { formatted(date: .omitted, time: .shortened) }

    var relativeDay: String {
        let cal = Calendar.current
        if cal.isDateInToday(self) { return "Today" }
        if cal.isDateInYesterday(self) { return "Yesterday" }
        if cal.isDateInTomorrow(self) { return "Tomorrow" }
        return formatted(.dateTime.weekday(.wide).month(.abbreviated).day())
    }

    var shortDay: String { formatted(.dateTime.month(.abbreviated).day()) }

    /// Compact age for feeds: "now", "35m", "18h", "3d", "2w", "4mo", "1y".
    var shortAgo: String {
        let seconds = max(0, Date().timeIntervalSince(self))
        let minutes = Int(seconds / 60), hours = minutes / 60, days = hours / 24
        if minutes < 1 { return "now" }
        if hours < 1 { return "\(minutes)m" }
        if days < 1 { return "\(hours)h" }
        if days < 7 { return "\(days)d" }
        if days < 30 { return "\(days / 7)w" }
        if days < 365 { return "\(days / 30)mo" }
        return "\(days / 365)y"
    }

    var startOfDay: Date { Calendar.current.startOfDay(for: self) }

    func at(hour: Int, minute: Int) -> Date {
        Calendar.current.date(bySettingHour: hour, minute: minute, second: 0, of: self) ?? self
    }

    func adding(days: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: days, to: self) ?? self
    }

    func adding(minutes: Int) -> Date { addingTimeInterval(TimeInterval(minutes * 60)) }
}

// MARK: - Motion

extension Animation {
    /// Press feedback on buttons and cards. Lands within 100–160ms.
    static let marlowPress = Animation.spring(duration: 0.15, bounce: 0)
    /// Something moving to a new spot: selection tiles, the picker thumb, day and month pages, small pills.
    static let marlowMove = Animation.spring(duration: 0.25, bounce: 0)
    /// Toasts arriving. Toasts may run longer than other UI.
    static let marlowToast = Animation.spring(duration: 0.45, bounce: 0)
    /// Toasts leaving: quicker than they arrived, since the user is done with them.
    static let marlowToastExit = Animation.spring(duration: 0.25, bounce: 0)
    /// Full-screen changes, like onboarding sliding away.
    static let marlowScreen = Animation.spring(duration: 0.5, bounce: 0)
    /// A new task growing down into its place in the routine.
    static let marlowInsert = Animation.spring(duration: 0.42, bounce: 0.16)
    /// Reduce Motion stand-in for movement: a short fade.
    static let marlowFade = Animation.easeOut(duration: 0.2)
    /// `marlowMove`, or `marlowFade` when Reduce Motion is on, for call sites without the environment value at hand.
    static var marlowMoveOrFade: Animation { UIAccessibility.isReduceMotionEnabled ? .marlowFade : .marlowMove }
    /// A small menu opening from its button, with a touch of spring.
    static let marlowMenuOpen = Animation.spring(duration: 0.3, bounce: 0.15)
    /// The same menu closing: quicker and flat, since the user is done with it.
    static let marlowMenuClose = Animation.spring(duration: 0.2, bounce: 0)
}
