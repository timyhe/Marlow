import SwiftUI

/// The colored icon style, a design experiment flipped from the debug panel: task, update and welcome
/// icons drawn in their real-life colors (a neon yellow tennis ball, a blue bowl of brown kibble, a gray
/// walker) in several tones each, like the sitting dog. Each is drawn on the same 24-unit canvas as the
/// line icons. Names without a drawing fall back to the one-color icon.
enum ColorIcons {
    /// A new key from the first toggle's, so every phone starts on the colored style.
    static let key = "debug.iconStyleColored"
    static let defaultOn = true

    static func has(_ name: String) -> Bool { art[name] != nil }

    fileprivate static let art: [String: (GraphicsContext) -> Void] = [
        "ball": ball, "bowl": bowl, "drop": drop, "pill": pill, "tree": tree, "walk": walk,
        "bone": bone, "comb": comb, "sparkles": sparkles, "star": star, "cat": cat, "fish": fish,
        "heart": heart, "bird": bird, "paw": paw, "rabbit": rabbit, "tortoise": tortoise,
        "carrot": carrot, "leaf": leaf, "house": house, "paper-plane": paperPlane, "litter": litter,
        "door-open": doorOpen, "door-closed": doorClosed,
    ]
}

/// One colored icon, filling its frame. Falls back to the one-color icon in `fallback`.
struct ColorIcon: View {
    let name: String
    var fallback: Color = .ink

    var body: some View {
        if let draw = ColorIcons.art[name] {
            Canvas { ctx, size in
                let s = min(size.width, size.height) / 24
                ctx.translateBy(x: (size.width - 24 * s) / 2, y: (size.height - 24 * s) / 2)
                ctx.scaleBy(x: s, y: s)
                draw(ctx)
            }
            .accessibilityHidden(true)
        } else {
            GeometryReader { geo in
                Image(name)
                    .font(.system(size: min(geo.size.width, geo.size.height) * 0.77, weight: .semibold))
                    .foregroundStyle(fallback)
                    .frame(width: geo.size.width, height: geo.size.height)
            }
            .accessibilityHidden(true)
        }
    }
}

// MARK: - Drawing helpers

private func hex(_ v: UInt32, _ opacity: Double = 1) -> Color {
    Color(red: Double((v >> 16) & 0xFF) / 255, green: Double((v >> 8) & 0xFF) / 255,
          blue: Double(v & 0xFF) / 255, opacity: opacity)
}

private func P(_ svg: String) -> Path { Path(svg: svg) }

private func circle(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat) -> Path {
    Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2))
}

private func ellipse(_ x: CGFloat, _ y: CGFloat, _ rx: CGFloat, _ ry: CGFloat, rotate deg: Double = 0) -> Path {
    Path(ellipseIn: CGRect(x: -rx, y: -ry, width: rx * 2, height: ry * 2))
        .applying(CGAffineTransform(rotationAngle: deg * .pi / 180).concatenating(CGAffineTransform(translationX: x, y: y)))
}

private func rrect(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ r: CGFloat) -> Path {
    Path(roundedRect: CGRect(x: x, y: y, width: w, height: h), cornerRadius: r, style: .continuous)
}

private func rect(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) -> Path {
    Path(CGRect(x: x, y: y, width: w, height: h))
}

private extension Path {
    /// The rim left uncovered when the shape slides by (dx, dy): a crescent on the far side, for shading.
    func edge(_ dx: CGFloat, _ dy: CGFloat) -> Path { subtracting(offsetBy(dx: dx, dy: dy)) }

    func rotated(_ deg: Double, about c: CGPoint = CGPoint(x: 12, y: 12)) -> Path {
        applying(CGAffineTransform(translationX: c.x, y: c.y).rotated(by: deg * .pi / 180).translatedBy(x: -c.x, y: -c.y))
    }
}

private extension GraphicsContext {
    func fill(_ p: Path, _ c: Color) { fill(p, with: .color(c)) }

    func line(_ p: Path, _ c: Color, _ w: CGFloat) {
        stroke(p, with: .color(c), style: StrokeStyle(lineWidth: w, lineCap: .round, lineJoin: .round))
    }

    /// Draws inside `p` only.
    func inside(_ p: Path, _ draw: (GraphicsContext) -> Void) {
        var c = self
        c.clip(to: p)
        draw(c)
    }
}

// MARK: - Drawings

extension ColorIcons {
    /// A neon yellow tennis ball with its two white seams.
    fileprivate static func ball(_ g: GraphicsContext) {
        let ball = circle(12, 12, 9.2)
        g.fill(ball, hex(0xD8EE2E))
        g.fill(ball.edge(-2, -2), hex(0xB4CF14))
        g.inside(ball) { g in
            g.line(P("M4.2 6.2C8.4 9.2 8.4 14.8 4.2 17.8"), .white, 1.7)
            g.line(P("M19.8 6.2C15.6 9.2 15.6 14.8 19.8 17.8"), .white, 1.7)
        }
        g.fill(ellipse(10, 6.4, 1.6, 0.9, rotate: -30), .white.opacity(0.6))
    }

    /// A blue pet bowl heaped with brown kibble, a little bone on its front.
    fileprivate static func bowl(_ g: GraphicsContext) {
        let food = P("M4.9 12C4.4 8.3 7 5.7 9.7 6.4C10.7 4.3 13.6 4.1 14.9 6C17.5 5.4 19.7 8.2 19.1 12Z")
        g.fill(food, hex(0xB57A43))
        g.fill(food.edge(-1.2, -1.2), hex(0x96602F))
        for (x, y) in [(7.9, 9.3), (11.7, 7.4), (15.7, 8.7), (10.2, 10.6), (13.8, 10.6), (17.1, 11)] as [(CGFloat, CGFloat)] {
            g.fill(rrect(x - 1.1, y - 0.9, 2.2, 1.8, 0.85), hex(0x7E4E25))
            g.fill(circle(x - 0.35, y - 0.3, 0.5), hex(0xD39A62))
        }

        let body = P("M3.6 12.4H20.4L21.6 18.4C21.8 19.6 21 20.6 19.8 20.6H4.2C3 20.6 2.2 19.6 2.4 18.4Z")
        g.fill(body, hex(0x3B8EF0))
        g.fill(body.edge(-1.6, -1.6), hex(0x2B72D2))
        g.fill(rrect(2.6, 11, 18.8, 2.8, 1.4), hex(0x70B2FF))
        g.fill(rrect(4, 11.5, 6, 1, 0.5), .white.opacity(0.6))
        // The bone decal.
        let decal = rrect(9.9, 15.8, 4.2, 1.6, 0.6)
            .union(circle(9.8, 15.8, 0.95)).union(circle(9.8, 17.4, 0.95))
            .union(circle(14.2, 15.8, 0.95)).union(circle(14.2, 17.4, 0.95))
        g.fill(decal, .white.opacity(0.9))
    }

    /// A water drop with a glint.
    fileprivate static func drop(_ g: GraphicsContext) {
        let drop = P("M10.7 3C11.4 2.2 12.6 2.2 13.3 3C15.6 5.7 19.8 10.8 19.8 14.4C19.8 18.7 16.3 21.8 12 21.8C7.7 21.8 4.2 18.7 4.2 14.4C4.2 10.8 8.4 5.7 10.7 3Z")
        g.fill(drop, hex(0x4BB0FF))
        g.fill(drop.edge(-2, -2), hex(0x2A8DE6))
        g.line(P("M7.6 14.2C7.6 16.3 8.9 18 10.8 18.4"), .white.opacity(0.85), 1.6)
        g.fill(circle(8.1, 11.2, 0.9), .white.opacity(0.85))
    }

    /// A capsule, half red and half white.
    fileprivate static func pill(_ g: GraphicsContext) {
        let capsule = rrect(1.6, 7, 20.8, 10, 5)
        let red = capsule.intersection(rect(0, 0, 12, 24))
        let white = capsule.intersection(rect(12, 0, 12, 24))
        let shade = capsule.edge(0, -2)
        let r: (Path) -> Path = { $0.rotated(-45) }
        g.fill(r(red), hex(0xEF4E5A))
        g.fill(r(white), hex(0xF6F3EF))
        g.fill(r(shade.intersection(rect(0, 0, 12, 24))), hex(0xC93444))
        g.fill(r(shade.intersection(rect(12, 0, 12, 24))), hex(0xD5CFC6))
        g.line(r(P("M12 7.4V16.6")), hex(0x000000, 0.12), 0.8)
        g.line(r(P("M5.8 9.7H9.4")), .white.opacity(0.7), 1.4)
    }

    /// A round green tree on a brown trunk.
    fileprivate static func tree(_ g: GraphicsContext) {
        let trunk = rrect(10.2, 13, 3.6, 8.8, 1.6)
        g.fill(trunk, hex(0x9B6A40))
        g.fill(trunk.edge(-1.3, 0), hex(0x7C522F))
        let crown = circle(12, 7.4, 5.4).union(circle(6.8, 11.4, 4.4)).union(circle(17.2, 11.4, 4.4)).union(circle(12, 12.6, 4.4))
        g.fill(crown, hex(0x4DB860))
        g.fill(crown.edge(-1.8, -1.8), hex(0x349647))
        g.line(P("M9.2 11.6C10 12.8 11.2 13.3 12.6 13.2"), hex(0x349647), 1.1)
        g.line(P("M14 7.8C15 8.5 15.5 9.4 15.6 10.4"), hex(0x349647), 1.1)
        g.fill(circle(9.6, 6.2, 1.5), hex(0x7DD489))
        g.fill(circle(6, 10.2, 1.1), hex(0x7DD489))
    }

    /// A gray figure mid-stride.
    fileprivate static func walk(_ g: GraphicsContext) {
        let back = hex(0x707075), front = hex(0x9A9AA0)
        g.line(P("M12.2 9.6L8.8 11.4L7.2 14.4"), back, 3)
        g.line(P("M11 14L9.2 17.4L6.4 20.2"), back, 3.6)
        g.line(P("M12.4 9.3L11 14"), front, 4.4)
        g.line(P("M11 14L14.6 16.8L15.8 20.4"), front, 3.6)
        g.line(P("M12.4 9.5L15.4 12L18 12.4"), front, 3)
        g.fill(circle(14.2, 4, 2.6), front)
        g.fill(ellipse(16.8, 21, 2.1, 1.2), hex(0x4E4E53))
        g.fill(ellipse(5.8, 20.8, 2.1, 1.2, rotate: 30), hex(0x4E4E53))
    }

    /// A bone, bone colored.
    fileprivate static func bone(_ g: GraphicsContext) {
        let bone = rrect(5.4, 9.7, 13.2, 4.6, 1)
            .union(circle(5, 9.1, 3)).union(circle(5, 14.9, 3))
            .union(circle(19, 9.1, 3)).union(circle(19, 14.9, 3))
        let r: (Path) -> Path = { $0.rotated(-40) }
        g.fill(r(bone), hex(0xF3E5C6))
        g.fill(r(bone.edge(0, -1.9)), hex(0xD2B98A))
        g.line(r(P("M8.4 11H15.2")), .white.opacity(0.85), 1.1)
        g.fill(r(circle(4.3, 8.1, 0.95)), .white.opacity(0.75))
    }

    /// A tortoiseshell comb.
    fileprivate static func comb(_ g: GraphicsContext) {
        var teeth = Path()
        for i in 0..<5 { teeth.addPath(rrect(3.4 + CGFloat(i) * 3.75, 9, 2.2, 10.6, 1.1)) }
        let spine = rrect(2.4, 4.8, 19.2, 6.2, 2.8)
        let r: (Path) -> Path = { $0.rotated(-12) }
        g.fill(r(teeth), hex(0xB4712F))
        g.fill(r(spine), hex(0xD18C45))
        g.fill(r(spine.edge(0, -1.4)), hex(0xB4712F))
        for (x, y, rx, ry) in [(6.6, 8, 1.4, 0.9), (11.2, 7.2, 1.1, 0.8), (15.4, 8, 1.4, 0.9), (18.9, 7, 0.9, 0.7)] as [(CGFloat, CGFloat, CGFloat, CGFloat)] {
            g.fill(r(ellipse(x, y, rx, ry, rotate: 15)), hex(0x8A5022))
        }
        g.line(r(P("M5.2 6.2H9.4")), hex(0xF0B576), 1)
    }

    /// A four-pointed sparkle with round points: `t` is half a point's width.
    private static func sparkle(_ cx: CGFloat, _ cy: CGFloat, _ r: CGFloat) -> Path {
        let t = r * 0.12, k = r * 0.2, m = r * 0.38
        var p = Path()
        p.move(to: CGPoint(x: -t, y: t - r))
        // One point and the curve to the next, a quarter turn at a time.
        for i in 0..<4 {
            let turn = CGAffineTransform(rotationAngle: CGFloat(i) * .pi / 2)
            func at(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x, y: y).applying(turn) }
            p.addCurve(to: at(t, t - r), control1: at(-t * 0.6, -r), control2: at(t * 0.6, -r))
            p.addCurve(to: at(r - t, -t), control1: at(k, -m), control2: at(m, -k))
        }
        p.closeSubpath()
        return p.applying(CGAffineTransform(translationX: cx, y: cy))
    }

    /// Three golden sparkles.
    fileprivate static func sparkles(_ g: GraphicsContext) {
        for (x, y, r, color, shade) in [(9.6, 13.8, 8.6, hex(0xFFC530), hex(0xF5A31C)),
                                        (18.2, 5.4, 4.2, hex(0xFFD54F), hex(0xF5B42A)),
                                        (19.2, 18.8, 3, hex(0xFFDE73), hex(0xF5C04A))] as [(CGFloat, CGFloat, CGFloat, Color, Color)] {
            let p = sparkle(x, y, r)
            g.fill(p, color)
            g.fill(p.edge(-r * 0.13, -r * 0.13), shade)
        }
    }

    /// A rounded gold star with a glint.
    fileprivate static func star(_ g: GraphicsContext) {
        let star = P("M10.47 4.24C11.09 2.97 12.91 2.97 13.53 4.24L15.23 7.75C15.38 8.05 15.67 8.25 16 8.3L19.86 8.84C21.26 9.04 21.82 10.76 20.8 11.75L17.99 14.45C17.76 14.68 17.65 15.02 17.7 15.35L18.38 19.19C18.63 20.58 17.16 21.65 15.91 20.98L12.47 19.15C12.18 18.99 11.82 18.99 11.53 19.15L8.09 20.98C6.84 21.65 5.37 20.58 5.62 19.19L6.3 15.35C6.35 15.02 6.24 14.68 6.01 14.45L3.2 11.75C2.18 10.76 2.74 9.04 4.14 8.84L8 8.3C8.33 8.25 8.62 8.05 8.77 7.75Z")
        g.fill(star, hex(0xFFC83D))
        g.fill(star.edge(-1.6, -1.6), hex(0xF5A623))
        g.fill(ellipse(9.6, 10.4, 1.5, 0.9, rotate: -40), .white.opacity(0.6))
    }

    /// The sitting dog's eyes, at icon scale: tall pills 1.5r × 2.2r (r 0.8), fully rounded, in its warm brown, no glint.
    private static let dogEyeBrown = hex(0x603422)
    private static func dogEye(_ cx: CGFloat, _ cy: CGFloat) -> Path {
        let r: CGFloat = 0.8, w = r * 1.5, h = r * 2.2
        return Path(roundedRect: CGRect(x: cx - w / 2, y: cy - h / 2, width: w, height: h), cornerRadius: w / 2)
    }

    /// An orange tabby's face.
    fileprivate static func cat(_ g: GraphicsContext) {
        let ears = P("M4.6 11L5 3.6C5.1 2.9 5.8 2.6 6.3 3.1L10.6 7.6ZM19.4 11L19 3.6C18.9 2.9 18.2 2.6 17.7 3.1L13.4 7.6Z")
        let head = ears.union(ellipse(12, 14, 8.4, 6.9))
        g.fill(head, hex(0xF5A04A))
        g.fill(head.edge(-1.4, -1.6), hex(0xDE8634))
        g.fill(P("M6.3 6.4L6.6 4.6L8.6 6.8Z"), hex(0xF6A9A6))
        g.fill(P("M17.7 6.4L17.4 4.6L15.4 6.8Z"), hex(0xF6A9A6))
        let stripe = hex(0xD47A28)
        g.line(P("M12 7.4V9.4"), stripe, 1.1)
        g.line(P("M9.9 7.8L10.4 9.3"), stripe, 1.1)
        g.line(P("M14.1 7.8L13.6 9.3"), stripe, 1.1)
        g.line(P("M3.9 13.6H5.4"), stripe, 1)
        g.line(P("M20.1 13.6H18.6"), stripe, 1)
        g.fill(circle(10.4, 16.5, 2.5).union(circle(13.6, 16.5, 2.5)), hex(0xFFE8D2))
        g.fill(dogEye(8.85, 12.75), dogEyeBrown)
        g.fill(dogEye(15.15, 12.75), dogEyeBrown)
        g.fill(P("M10.9 14.6H13.1C13.5 14.6 13.7 15 13.4 15.3L12.4 16.1C12.2 16.3 11.8 16.3 11.6 16.1L10.6 15.3C10.3 15 10.5 14.6 10.9 14.6Z"), hex(0xEF7A88))
    }

    /// A goldfish.
    fileprivate static func fish(_ g: GraphicsContext) {
        let fin = hex(0xF26A1F)
        g.fill(P("M16 12L21.4 7.2C21.9 6.8 22.6 7.2 22.5 7.8L21.6 12L22.5 16.2C22.6 16.8 21.9 17.2 21.4 16.8Z"), fin)
        g.fill(P("M8.2 7.6C9.4 4.8 13 4.6 14.6 7.6Z"), fin)
        g.fill(P("M9.6 16.4C10.4 18.6 12.4 19.2 13.6 17.2Z"), fin)
        let body = ellipse(10.6, 12, 7.4, 5.4)
        g.fill(body, hex(0xFF8A3A))
        g.inside(body) { g in
            g.fill(ellipse(10.6, 16.4, 7.4, 3.2), hex(0xFFB36A))
            g.line(P("M12.2 11.4C13 12 13 12.8 12.2 13.4M14.6 10.6C15.4 11.4 15.4 12.6 14.6 13.4"), hex(0xE8661C), 0.8)
        }
        g.line(P("M8.8 8.4C10.2 10.6 10.2 13.4 8.8 15.6"), hex(0xE8661C), 0.9)
        g.fill(circle(6.4, 10.8, 1.5), .white)
        g.fill(circle(6.1, 10.8, 0.8), hex(0x2A1F1A))
    }

    /// A red heart with a glint.
    fileprivate static func heart(_ g: GraphicsContext) {
        let heart = P("M10.6 20.4C7.9 18.6 2.6 14.4 2.6 9.2C2.6 6 5 3.7 7.8 3.7C9.5 3.7 11 4.5 12 5.9C13 4.5 14.5 3.7 16.2 3.7C19 3.7 21.4 6 21.4 9.2C21.4 14.4 16.1 18.6 13.4 20.4C12.5 21 11.5 21 10.6 20.4Z")
        g.fill(heart, hex(0xF2445A))
        g.fill(heart.edge(-2, -2), hex(0xCF2C44))
        g.fill(ellipse(7, 8, 1.8, 1.1, rotate: -40), .white.opacity(0.6))
    }

    /// A yellow canary.
    fileprivate static func bird(_ g: GraphicsContext) {
        let leg = hex(0xF08A24)
        g.line(P("M9.8 18.8L9.4 21.2M12.2 18.8L12.4 21.2"), leg, 1)
        g.fill(P("M16.6 12.2L21.4 13.6C21.9 13.8 21.9 14.5 21.4 14.6L16.2 15.4Z"), hex(0xE9A812))
        let body = P("M4.8 12.2C4.8 8 7.8 5 11.4 5C15 5 17.4 7.8 17.4 11.6C17.4 16.2 14.4 19.4 10.6 19.4C7.2 19.4 4.8 16.4 4.8 12.2Z")
        g.fill(body, hex(0xFFD43B))
        g.inside(body) { g in g.fill(ellipse(8.6, 16.6, 4.6, 3.6), hex(0xFFE88E)) }
        g.fill(P("M9.6 12.4C11.6 10.4 15.6 10.8 16.6 13.4C14.6 16.2 11 16 9.6 12.4Z"), hex(0xF0B21A))
        g.line(P("M11.6 13.2C12.8 13.4 13.8 13.8 14.6 14.4"), hex(0xD99A0E), 0.7)
        g.fill(P("M5.2 9.2L2.4 10.4C2 10.6 2 11.1 2.4 11.3L5 12.2Z"), hex(0xFF9A2E))
        g.fill(circle(8.2, 9.2, 1), hex(0x2A1F1A))
        g.fill(circle(8.5, 8.9, 0.32), .white)
    }

    /// A pink paw print.
    fileprivate static func paw(_ g: GraphicsContext) {
        let pad = hex(0xF59BB0), shade = hex(0xDE7893)
        let palm = P("M12 11.6C15.6 11.6 18.4 15.2 18.4 17.6C18.4 19.6 16.8 20.6 15 20.6C13.8 20.6 13 20 12 20C11 20 10.2 20.6 9 20.6C7.2 20.6 5.6 19.6 5.6 17.6C5.6 15.2 8.4 11.6 12 11.6Z")
        let toes = [ellipse(4.5, 11.4, 2.3, 2.7, rotate: -20), ellipse(9.2, 6.9, 2.3, 2.8, rotate: -8),
                    ellipse(14.8, 6.9, 2.3, 2.8, rotate: 8), ellipse(19.5, 11.4, 2.3, 2.7, rotate: 20)]
        for p in toes + [palm] {
            g.fill(p, pad)
            g.fill(p.edge(-1.2, -1.2), shade)
        }
        for (x, y) in [(3.8, 10.4), (8.6, 5.7), (14.2, 5.7), (18.8, 10.4), (9.6, 14)] as [(CGFloat, CGFloat)] {
            g.fill(circle(x, y, 0.55), .white.opacity(0.6))
        }
    }

    /// A flat taupe bunny: long ears splayed outward, a domed head with full cheeks and a white muzzle.
    /// Ears and head are shaded separately, as on the cat.
    fileprivate static func rabbit(_ g: GraphicsContext) {
        let fur = hex(0xA89787), furShade = hex(0x8F7F70)
        let ears = ellipse(7.4, 6.6, 2.2, 5.6, rotate: -20).union(ellipse(16.6, 6.6, 2.2, 5.6, rotate: 20))
        let head = ellipse(12, 13.8, 5.6, 5.4).union(ellipse(12, 17.3, 6.5, 3.9))
        let muzzle = ellipse(12, 19.3, 3.5, 3.3).intersection(head)
        g.fill(ears, fur)
        g.fill(ears.edge(-1.2, -1.2), furShade)
        g.fill(ellipse(7.1, 6.9, 1.1, 4.2, rotate: -20), hex(0xF4A3A8))
        g.fill(ellipse(16.9, 6.9, 1.1, 4.2, rotate: 20), hex(0xF4A3A8))
        g.fill(head, fur)
        g.fill(head.edge(-1.4, -1.4), furShade)
        g.fill(muzzle, hex(0xF4EFEA))
        g.fill(ellipse(12, 19.3, 3.5, 3.3).edge(-1.4, -1.4).intersection(head), hex(0xDDD5CC))
        g.fill(dogEye(9.2, 14), hex(0x2A1F1A))
        g.fill(dogEye(14.8, 14), hex(0x2A1F1A))
        g.fill(P("M11.1 15.6H12.9C13.3 15.6 13.5 16 13.2 16.3L12.4 16.9C12.2 17.1 11.8 17.1 11.6 16.9L10.8 16.3C10.5 16 10.7 15.6 11.1 15.6Z"), hex(0xEF7A88))
        g.line(P("M12 17V18.2M10.5 18.7C11.3 19.1 11.8 18.9 12 18.2C12.2 18.9 12.7 19.1 13.5 18.7"), hex(0x6B5E54), 0.55)
    }

    /// A tortoise with a plated green shell.
    fileprivate static func tortoise(_ g: GraphicsContext) {
        let skin = hex(0xB3BF63), skinShade = hex(0x96A24A)
        g.fill(rrect(6.2, 14.4, 2.8, 5.4, 1.4), skinShade)
        g.fill(rrect(15.6, 14.4, 2.8, 5.4, 1.4), skinShade)
        g.fill(P("M19.6 14.2L22 15.6L19.4 16.2Z"), skinShade)
        g.line(P("M4.6 13.6L6.8 15.2"), skin, 2.8)
        g.fill(circle(3.6, 12.8, 2.4), skin)
        g.fill(circle(2.9, 12.2, 0.55), hex(0x2A1F1A))
        let shell = P("M5 15.4C5 9.8 8.4 6.4 12.4 6.4C16.4 6.4 19.8 9.8 19.8 15.4Z")
        g.fill(shell, hex(0x6FA83A))
        g.fill(shell.edge(-1.4, -1.2), hex(0x58902C))
        g.inside(shell) { g in
            let plate = hex(0x4A7D24)
            g.line(P("M9.8 11.8L12.4 9.6L15 11.8L14.2 14.8H10.6Z"), plate, 0.9)
            g.line(P("M12.4 9.6V6M9.8 11.8L6.4 10.2M15 11.8L18.4 10.2M10.6 14.8L9.4 15.6M14.2 14.8L15.4 15.6"), plate, 0.9)
        }
        g.fill(ellipse(9.4, 8.8, 1.2, 0.6, rotate: -30), .white.opacity(0.4))
        g.fill(rrect(4.2, 14.6, 16.4, 1.8, 0.9), hex(0xA9893C))
    }

    /// An orange carrot with green leaves.
    fileprivate static func carrot(_ g: GraphicsContext) {
        let r: (Path) -> Path = { $0.rotated(40).offsetBy(dx: -1.4, dy: 1) }
        let leaf = hex(0x4CB860), leafShade = hex(0x369A49)
        g.fill(r(ellipse(9.3, 3.9, 1.6, 3.4, rotate: -38)), leafShade)
        g.fill(r(ellipse(14.7, 3.9, 1.6, 3.4, rotate: 38)), leafShade)
        g.fill(r(ellipse(12, 3.4, 1.7, 3.6)), leaf)
        let body = P("M6.2 9.4C6.2 6.9 8.2 5.8 12 5.8C15.8 5.8 17.8 6.9 17.8 9.4C17.8 13.2 14.9 18.8 13.5 21.8C12.9 23.2 11.1 23.2 10.5 21.8C9.1 18.8 6.2 13.2 6.2 9.4Z")
        g.fill(r(body), hex(0xFF8A2A))
        g.fill(r(body.edge(-1.8, 0)), hex(0xE56E14))
        g.line(r(P("M6.9 11H9.6M16.6 13.4H14M9.2 16.2H11.2")), hex(0xD96410), 1.1)
        g.line(r(P("M8.8 8.2C10 7.7 11.2 7.6 12.4 7.6")), .white.opacity(0.55), 1.1)
    }

    /// A green leaf with its veins.
    fileprivate static func leaf(_ g: GraphicsContext) {
        g.line(P("M5.4 18.6L3.2 20.8"), hex(0x6E8F3A), 2)
        let leaf = P("M5 19C3.4 9.8 9 3.4 18.8 3.4C19.9 3.4 20.6 4.1 20.6 5.2C20.6 15 14.2 20.6 5 19Z")
        g.fill(leaf, hex(0x5CBF4E))
        g.fill(leaf.edge(-1.8, -1.8), hex(0x45A23C))
        let vein = hex(0x9BE08E)
        g.line(P("M5.4 18.6L16.6 7.4"), vein, 1.2)
        g.line(P("M9 15L8.8 11M9 15L13 15.2M12.8 11.2L12.7 7.4M12.8 11.2L16.6 11.3"), vein, 1)
    }

    /// A cream house with a red roof, a door and windows.
    fileprivate static func house(_ g: GraphicsContext) {
        g.fill(rrect(15.2, 4, 3, 5.4, 0.9), hex(0xB4453A))
        let walls = rrect(4.8, 10.4, 14.4, 10.4, 1.6)
        g.fill(walls, hex(0xF7E6C8))
        g.fill(walls.edge(-1.6, -1.6), hex(0xE6CFA6))
        let roof = P("M2.8 11.4L11 4.1C11.6 3.6 12.4 3.6 13 4.1L21.2 11.4C21.8 12 21.4 12.8 20.6 12.8H3.4C2.6 12.8 2.2 12 2.8 11.4Z")
        g.fill(roof, hex(0xE5564A))
        g.inside(roof) { g in g.fill(rect(0, 11.2, 24, 2), hex(0xC4433A)) }
        g.fill(rrect(10, 14.6, 4, 6.2, 1.2), hex(0xA0683E))
        g.fill(circle(12.9, 17.9, 0.6), hex(0xF5C64E))
        for x in [6.1, 14.9] as [CGFloat] {
            g.fill(rrect(x, 14.2, 3, 3, 0.8), hex(0x8CCBFF))
            g.line(P("M\(x + 1.5) 14.5V16.9M\(x + 0.3) 15.7H\(x + 2.7)"), .white, 0.7)
        }
    }

    /// The cream doorframe and gray step the two doors share.
    private static func doorFrame(_ g: GraphicsContext) {
        let step = rrect(3.8, 19.8, 16.4, 1.8, 0.9)
        g.fill(step, hex(0xCFC8BF))
        g.fill(step.edge(0, -0.8), hex(0xB5ADA2))
        let frame = rrect(6, 1.9, 12, 18.4, 1.9)
        g.fill(frame, hex(0xF2EBE0))
        g.fill(frame.edge(-0.8, -0.6), hex(0xDDD3C4))
    }

    /// The same door swung open toward you on its left hinges, warm light in the doorway behind it.
    /// Its free edge is nearer, so it is taller than the hinge side at both ends and drops past the step.
    fileprivate static func doorOpen(_ g: GraphicsContext) {
        doorFrame(g)
        let doorway = rrect(7.4, 3.4, 9.2, 16.9, 0.9)
        g.fill(doorway, hex(0xFFE09A))
        g.inside(doorway) { g in
            // The door's shadow falls across the light on the hinge side.
            g.fill(rect(6, 3, 9.6, 18), hex(0xF5C463))
        }
        // The edge: the door's thickness, a darker strip along the free side.
        g.fill(P("M12 3.21C12 3.15 12.05 3.11 12.11 3.11L13.98 3.33C14.33 3.37 14.6 3.67 14.6 4.02L14.6 21.2C14.6 21.54 14.35 21.84 14.01 21.89L12.12 22.18C12.05 22.19 12 22.14 12 22.08Z"), hex(0x8A4E2C))
        let leaf = P("M7.4 4.5C7.4 4.15 7.65 3.86 7.99 3.81L12.39 3.13C12.82 3.06 13.2 3.39 13.2 3.82L13.2 21.33C13.2 21.81 12.73 22.15 12.28 22L7.88 20.56C7.59 20.46 7.4 20.2 7.4 19.89Z")
        g.fill(leaf, hex(0xC97C45))
        g.fill(leaf.edge(-0.8, -0.8), hex(0xAE6535))
        g.fill(P("M8.7 6.33C8.7 6.03 8.93 5.77 9.23 5.73L11.23 5.48C11.58 5.44 11.9 5.72 11.9 6.08L11.9 10.54C11.9 10.89 11.6 11.17 11.24 11.14L9.24 10.95C8.94 10.92 8.7 10.66 8.7 10.35Z"), hex(0xB36A39))
        g.fill(P("M8.7 14C8.7 13.63 9.03 13.35 9.39 13.41L11.39 13.72C11.68 13.77 11.9 14.02 11.9 14.31L11.9 18.78C11.9 19.19 11.51 19.48 11.12 19.36L9.12 18.73C8.87 18.65 8.7 18.42 8.7 18.16Z"), hex(0xB36A39))
        g.fill(circle(12, 12.6, 0.8), hex(0xF5C64E))
        g.fill(circle(11.8, 12.4, 0.35), .white.opacity(0.6))
    }

    /// A shut wooden door with two panels and a brass knob.
    fileprivate static func doorClosed(_ g: GraphicsContext) {
        doorFrame(g)
        let door = rrect(7.4, 3.4, 9.2, 16.9, 0.9)
        g.fill(door, hex(0xC97C45))
        g.fill(door.edge(-0.8, -0.8), hex(0xAE6535))
        g.fill(rrect(9.2, 5.2, 5.6, 5.8, 0.9), hex(0xB36A39))
        g.fill(rrect(9.2, 13.4, 5.6, 5, 0.9), hex(0xB36A39))
        g.fill(circle(14.9, 12.2, 0.8), hex(0xF5C64E))
        g.fill(circle(14.7, 12, 0.35), .white.opacity(0.6))
    }

    /// A folded paper dart, nose to the top right: the far wing, the near wing, and between them the keel,
    /// a dark fold that opens from the nose and drops below. Blue paper, so it reads on gray.
    fileprivate static func paperPlane(_ g: GraphicsContext) {
        let plane = P("M21.64 3.97C21.95 3.02 21.01 2.13 20.07 2.49L3.47 8.82C2.49 9.19 2.43 10.55 3.37 11.02L8.35 13.48C8.51 13.55 8.61 13.7 8.63 13.88L9.16 19.16C9.24 19.99 10.32 20.27 10.79 19.58L12.22 17.51C12.35 17.32 12.63 17.34 12.73 17.53L14.26 20.4C14.76 21.33 16.14 21.21 16.46 20.2Z")
        g.fill(plane, hex(0xA6CBFA))
        g.inside(plane) { g in
            g.fill(P("M22.4 1.6L8.6 13.6L8 24L12.5 17.1Z"), hex(0x3A6FC4))
            g.fill(P("M22.4 1.6L11.2 14.7L15.6 24H24V1.6Z"), hex(0x5E95E8))
        }
    }

    /// A teal litter tray heaped with sandy litter, a periwinkle slotted scoop above it.
    fileprivate static func litter(_ g: GraphicsContext) {
        let sand = P("M4.4 13.6C5 11.8 7.4 11 9.6 11.4C11.2 10.6 14 10.6 15.6 11.6C17.4 11.2 19.2 12 19.8 13.6Z")
        g.fill(sand, hex(0xE9D4A4))
        g.fill(sand.edge(-1, -1), hex(0xD4BB85))
        for (x, y) in [(7.2, 12.4), (10.4, 11.8), (13.4, 12.6), (16.6, 12.4), (12, 13.2)] as [(CGFloat, CGFloat)] {
            g.fill(circle(x, y, 0.6), hex(0xB8975C))
        }
        let tray = P("M2.8 14H21.2L20.4 18.8C20.2 19.8 19.4 20.5 18.4 20.5H5.6C4.6 20.5 3.8 19.8 3.6 18.8Z")
        g.fill(tray, hex(0x2BB0A3))
        g.fill(tray.edge(-1.6, -1.2), hex(0x1E9488))
        let lip = rrect(2, 12.8, 20, 2.8, 1.4)
        g.fill(lip, hex(0x4FCBBF))
        g.fill(lip.edge(0, -1), hex(0x33B3A6))
        g.fill(rrect(3.6, 13.3, 5, 0.9, 0.45), .white.opacity(0.6))

        let r: (Path) -> Path = { $0.rotated(-20, about: CGPoint(x: 10, y: 6.6)) }
        let handle = rrect(12.4, 5.3, 8.2, 2.6, 1.3)
        let head = rrect(5, 3.5, 8.6, 6.2, 2)
        let slots = rrect(7, 4.9, 1.5, 3.4, 0.75).union(rrect(10, 4.9, 1.5, 3.4, 0.75))
        let scoop = head.union(handle).subtracting(slots)
        g.fill(r(scoop), hex(0x7C8CF8))
        g.fill(r(scoop.edge(0, -1)), hex(0x5B6CE0))
        g.fill(r(rrect(14.6, 5.8, 4.2, 0.8, 0.4)), .white.opacity(0.5))
    }
}

#Preview {
    LazyVGrid(columns: Array(repeating: GridItem(.fixed(56)), count: 5)) {
        ForEach(ColorIcons.art.keys.sorted(), id: \.self) { name in
            ColorIcon(name: name).frame(width: 32, height: 32)
                .frame(width: 52, height: 52)
                .background(Color.white, in: RoundedRectangle(cornerRadius: 15))
        }
    }
    .padding()
    .background(Color.pageBackground)
}
