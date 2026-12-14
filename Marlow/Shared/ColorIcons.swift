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
            g.line(P("M4.2 6.2C8.4 9.2 8.4 14.8 4.2 17.8"), .white, 1.4)
            g.line(P("M19.8 6.2C15.6 9.2 15.6 14.8 19.8 17.8"), .white, 1.4)
        }
        g.fill(ellipse(9.6, 6.6, 1.6, 0.9, rotate: -30), .white.opacity(0.55))
    }

    /// A blue pet bowl heaped with brown kibble, a little bone on its front.
    fileprivate static func bowl(_ g: GraphicsContext) {
        let food = P("M5.4 12C5.2 8.8 7.6 6.6 9.9 7.3C10.8 5.5 13.4 5.3 14.5 7C16.8 6.5 18.9 8.8 18.6 12Z")
        g.fill(food, hex(0xB57A43))
        g.fill(food.edge(-1.2, -1.2), hex(0x96602F))
        for (x, y) in [(8.4, 9.8), (11.6, 8.4), (15, 9.4), (10.2, 11.2), (13.6, 11.3), (16.6, 11.3)] as [(CGFloat, CGFloat)] {
            g.fill(rrect(x - 0.9, y - 0.75, 1.8, 1.5, 0.7), hex(0x7E4E25))
            g.fill(circle(x - 0.3, y - 0.3, 0.35), hex(0xD39A62))
        }

        let body = P("M3.6 12.4H20.4L21.6 18.4C21.8 19.6 21 20.6 19.8 20.6H4.2C3 20.6 2.2 19.6 2.4 18.4Z")
        g.fill(body, hex(0x3B8EF0))
        g.inside(body) { g in g.fill(rect(0, 18.2, 24, 4), hex(0x2B72D2)) }
        g.fill(rrect(2.8, 11.2, 18.4, 2.6, 1.3), hex(0x70B2FF))
        g.fill(rrect(4, 11.6, 6, 0.8, 0.4), .white.opacity(0.6))
        // The bone decal.
        let decal = rrect(10.2, 15.6, 3.6, 1.2, 0.6)
            .union(circle(10.2, 15.6, 0.75)).union(circle(10.2, 16.8, 0.75))
            .union(circle(13.8, 15.6, 0.75)).union(circle(13.8, 16.8, 0.75))
        g.fill(decal, .white.opacity(0.9))
    }

    /// A water drop with a glint.
    fileprivate static func drop(_ g: GraphicsContext) {
        let drop = P("M12 2.6C12 2.6 5 10.4 5 14.6C5 18.6 8.2 21.4 12 21.4C15.8 21.4 19 18.6 19 14.6C19 10.4 12 2.6 12 2.6Z")
        g.fill(drop, hex(0x4BB0FF))
        g.fill(drop.edge(-2.2, -1.6), hex(0x2A8DE6))
        g.line(P("M8.2 14.2C8.2 16.2 9.4 17.8 11.2 18.2"), .white.opacity(0.85), 1.4)
        g.fill(circle(8.6, 11.6, 0.75), .white.opacity(0.85))
    }

    /// A capsule, half red and half white.
    fileprivate static func pill(_ g: GraphicsContext) {
        let capsule = rrect(3, 8, 18, 8, 4)
        let red = capsule.intersection(rect(0, 0, 12, 24))
        let white = capsule.intersection(rect(12, 0, 12, 24))
        let shade = capsule.edge(0, -1.8)
        let r: (Path) -> Path = { $0.rotated(-45) }
        g.fill(r(red), hex(0xEF4E5A))
        g.fill(r(white), hex(0xF6F3EF))
        g.fill(r(shade.intersection(rect(0, 0, 12, 24))), hex(0xC93444))
        g.fill(r(shade.intersection(rect(12, 0, 12, 24))), hex(0xD5CFC6))
        g.line(r(P("M12 8.2V15.8")), hex(0x000000, 0.12), 0.6)
        g.line(r(P("M6.4 10.2H9.8")), .white.opacity(0.7), 1.1)
    }

    /// A round green tree on a brown trunk.
    fileprivate static func tree(_ g: GraphicsContext) {
        g.fill(ellipse(12, 21.4, 5, 0.9), hex(0x2E7D3E, 0.25))
        let trunk = rrect(10.7, 13, 2.6, 8.4, 1)
        g.fill(trunk, hex(0x9B6A40))
        g.inside(trunk) { g in g.fill(rect(12.2, 0, 4, 24), hex(0x7C522F)) }
        let crown = circle(12, 7.8, 5.2).union(circle(7.2, 11.4, 4.2)).union(circle(16.8, 11.4, 4.2)).union(circle(12, 12.6, 4.4))
        g.fill(crown, hex(0x4DB860))
        g.fill(crown.edge(-1.8, -2), hex(0x349647))
        g.line(P("M9.6 11.8C10.4 12.8 11.4 13.2 12.4 13.2"), hex(0x349647), 0.9)
        g.line(P("M14 8.4C14.8 9 15.2 9.8 15.3 10.6"), hex(0x349647), 0.9)
        g.fill(circle(9.6, 6.8, 1.5), hex(0x7DD489))
        g.fill(circle(6.4, 10.2, 0.9), hex(0x7DD489))
    }

    /// A gray figure mid-stride.
    fileprivate static func walk(_ g: GraphicsContext) {
        let back = hex(0x707075), front = hex(0x9A9AA0)
        g.line(P("M12.4 8.8L9.6 10.8L8.4 13.6"), back, 2.6)
        g.line(P("M11.2 13.6L9.4 17L7 19.8"), back, 3)
        g.line(P("M12.7 8.2L11.2 13.6"), front, 3.6)
        g.line(P("M11.2 13.6L14.2 16.4L15.6 20.2"), front, 3)
        g.line(P("M12.4 8.8L15 11.2L17 11.6"), front, 2.6)
        g.fill(circle(13.8, 4.2, 2.3), front)
        g.fill(ellipse(16.4, 20.4, 1.6, 0.9), hex(0x4E4E53))
        g.fill(ellipse(6.4, 20.2, 1.6, 0.9, rotate: 30), hex(0x4E4E53))
    }

    /// A bone, bone colored.
    fileprivate static func bone(_ g: GraphicsContext) {
        let bone = rrect(6, 10.3, 12, 3.4, 1)
            .union(circle(5.6, 9.6, 2.7)).union(circle(5.6, 14.4, 2.7))
            .union(circle(18.4, 9.6, 2.7)).union(circle(18.4, 14.4, 2.7))
        let r: (Path) -> Path = { $0.rotated(-35) }
        g.fill(r(bone), hex(0xF3E5C6))
        g.fill(r(bone.edge(0, -1.7)), hex(0xD2B98A))
        g.line(r(P("M8.4 11.3H15.2")), .white.opacity(0.85), 0.9)
        g.fill(r(circle(5, 8.6, 0.8)), .white.opacity(0.75))
    }

    /// A tortoiseshell comb.
    fileprivate static func comb(_ g: GraphicsContext) {
        var teeth = Path()
        for i in 0..<7 { teeth.addPath(rrect(4 + CGFloat(i) * 2.45, 9, 1.4, 10, 0.7)) }
        let spine = rrect(3, 5.4, 18, 5.4, 2.4)
        let r: (Path) -> Path = { $0.rotated(-12) }
        g.fill(r(teeth), hex(0xB4712F))
        g.fill(r(spine), hex(0xD18C45))
        g.fill(r(spine.edge(0, -1.4)), hex(0xB4712F))
        for (x, y, rx, ry) in [(6.6, 7.6, 1.3, 0.8), (11.2, 7.2, 0.9, 0.6), (15.4, 8, 1.4, 0.7), (18.4, 7, 0.7, 0.5)] as [(CGFloat, CGFloat, CGFloat, CGFloat)] {
            g.fill(r(ellipse(x, y, rx, ry, rotate: 15)), hex(0x8A5022))
        }
        g.line(r(P("M5.4 6.6H9.6")), hex(0xF0B576), 0.8)
    }

    private static func sparkle(_ cx: CGFloat, _ cy: CGFloat, _ r: CGFloat) -> Path {
        let k = r * 0.16
        var p = Path()
        p.move(to: CGPoint(x: cx, y: cy - r))
        p.addCurve(to: CGPoint(x: cx + r, y: cy), control1: CGPoint(x: cx + k, y: cy - k), control2: CGPoint(x: cx + k, y: cy - k))
        p.addCurve(to: CGPoint(x: cx, y: cy + r), control1: CGPoint(x: cx + k, y: cy + k), control2: CGPoint(x: cx + k, y: cy + k))
        p.addCurve(to: CGPoint(x: cx - r, y: cy), control1: CGPoint(x: cx - k, y: cy + k), control2: CGPoint(x: cx - k, y: cy + k))
        p.addCurve(to: CGPoint(x: cx, y: cy - r), control1: CGPoint(x: cx - k, y: cy - k), control2: CGPoint(x: cx - k, y: cy - k))
        p.closeSubpath()
        return p
    }

    /// Three golden sparkles.
    fileprivate static func sparkles(_ g: GraphicsContext) {
        let big = sparkle(10, 13.4, 8)
        g.fill(big, hex(0xFFC530))
        g.inside(big) { g in g.fill(P("M10 0V24H24V0Z"), hex(0xF5A31C)) }
        let small = sparkle(17.8, 5.8, 3.6)
        g.fill(small, hex(0xFFD54F))
        g.inside(small) { g in g.fill(P("M17.8 0V12H24V0Z"), hex(0xF5B42A)) }
        g.fill(sparkle(18.4, 17, 2.4), hex(0xFFDE73))
    }

    /// A rounded gold star, its right half a shade deeper.
    fileprivate static func star(_ g: GraphicsContext) {
        var star = Path()
        for i in 0..<10 {
            let a = Double(i) * .pi / 5 - .pi / 2
            let r: CGFloat = i.isMultiple(of: 2) ? 9 : 4.2
            let p = CGPoint(x: 12 + r * cos(a), y: 12.8 + r * sin(a))
            i == 0 ? star.move(to: p) : star.addLine(to: p)
        }
        star.closeSubpath()
        let rounded = star.strokedPath(StrokeStyle(lineWidth: 1.8, lineJoin: .round)).union(star)
        g.fill(rounded, hex(0xFFC83D))
        g.inside(rounded) { g in g.fill(rect(12, 0, 12, 24), hex(0xF5A623)) }
        g.fill(ellipse(9.4, 10.4, 1.1, 0.7, rotate: -30), .white.opacity(0.6))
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
        let heart = P("M12 20.6C12 20.6 3 15.2 3 9C3 6 5.2 3.8 7.9 3.8C9.6 3.8 11.1 4.7 12 6.1C12.9 4.7 14.4 3.8 16.1 3.8C18.8 3.8 21 6 21 9C21 15.2 12 20.6 12 20.6Z")
        g.fill(heart, hex(0xF2445A))
        g.fill(heart.edge(-2, -2), hex(0xCF2C44))
        g.fill(ellipse(7.4, 8, 1.8, 1.1, rotate: -40), .white.opacity(0.6))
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
        let r: (Path) -> Path = { $0.rotated(35) }
        let leaf = hex(0x4CB860), leafShade = hex(0x369A49)
        g.fill(r(P("M11.4 6.4C9 5 8 3.4 8.2 2.4C9.4 2.6 11 4 11.4 6.4Z")), leafShade)
        g.fill(r(P("M12.6 6.4C15 5 16 3.4 15.8 2.4C14.6 2.6 13 4 12.6 6.4Z")), leafShade)
        g.fill(r(P("M12 6.4C10.8 3.8 11.2 1.8 12 1.2C12.8 1.8 13.2 3.8 12 6.4Z")), leaf)
        let body = P("M8 7.8C8 5.8 16 5.8 16 7.8C16 11.2 13.4 17 12.6 20.4C12.4 21.3 11.6 21.3 11.4 20.4C10.6 17 8 11.2 8 7.8Z")
        g.fill(r(body), hex(0xFF8A2A))
        g.fill(r(body.edge(-1.6, 0)), hex(0xE56E14))
        g.line(r(P("M9 10H10.8M13.4 12.4H14.8M10.2 14.8H11.4M12.6 17.4H13.2")), hex(0xD96410), 0.9)
        g.line(r(P("M9.6 8.2C9.8 9.6 10.2 10.6 10.6 11.6")), .white.opacity(0.55), 0.9)
    }

    /// A green leaf, one half in shade, with its veins.
    fileprivate static func leaf(_ g: GraphicsContext) {
        g.line(P("M5.4 18.6L3.2 20.8"), hex(0x6E8F3A), 1.5)
        let leaf = P("M5.2 18.8C4.6 11 9.4 4.8 19.6 4.4C19.8 13 14 19.4 5.2 18.8Z")
        g.fill(leaf, hex(0x5CBF4E))
        g.inside(leaf) { g in g.fill(P("M5.2 18.8L19.6 4.4L24 24H0Z"), hex(0x45A23C)) }
        let vein = hex(0x9BE08E)
        g.line(P("M5.6 18.4L17.4 6.6"), vein, 1)
        g.line(P("M9 15L8.8 11.6M9 15L12.4 15.2M12.2 11.8L12.4 8.6M12.2 11.8L15.4 12M15 9L15.4 6.6M15 9L17.6 9.2"), vein, 0.8)
    }

    /// A cream house with a red roof, a door and windows.
    fileprivate static func house(_ g: GraphicsContext) {
        g.fill(rrect(15.4, 4.4, 2.6, 5, 0.6), hex(0xB4453A))
        let walls = rrect(4.8, 10.4, 14.4, 10.4, 1.6)
        g.fill(walls, hex(0xF7E6C8))
        g.inside(walls) { g in g.fill(rect(16.8, 0, 8, 24), hex(0xE6CFA6)) }
        let roof = P("M2.8 11.4L11 4.1C11.6 3.6 12.4 3.6 13 4.1L21.2 11.4C21.8 12 21.4 12.8 20.6 12.8H3.4C2.6 12.8 2.2 12 2.8 11.4Z")
        g.fill(roof, hex(0xE5564A))
        g.inside(roof) { g in g.fill(rect(0, 11.2, 24, 2), hex(0xC4433A)) }
        g.fill(rrect(10, 14.6, 4, 6.2, 1.2), hex(0xA0683E))
        g.fill(circle(13.1, 17.8, 0.45), hex(0xF5C64E))
        for x in [6.4, 15.2] as [CGFloat] {
            g.fill(rrect(x, 14.4, 2.6, 2.6, 0.6), hex(0x8CCBFF))
            g.line(P("M\(x + 1.3) 14.6V16.8M\(x + 0.2) 15.7H\(x + 2.4)"), .white, 0.5)
        }
    }

    /// The cream doorframe and gray step the two doors share.
    private static func doorFrame(_ g: GraphicsContext) {
        let step = rrect(3.6, 19.7, 16.8, 1.8, 0.9)
        g.fill(step, hex(0xCFC8BF))
        g.fill(step.edge(0, -0.8), hex(0xB5ADA2))
        let frame = rrect(5.6, 2.6, 12.8, 17.6, 2.4)
        g.fill(frame, hex(0xF2EBE0))
        g.fill(frame.edge(-1, -0.6), hex(0xDDD3C4))
    }

    /// A wooden door swung open toward you on its left hinges, warm light in the doorway behind it.
    /// Its free edge shows the door's thickness and runs down past the step, as the line icon's does.
    fileprivate static func doorOpen(_ g: GraphicsContext) {
        doorFrame(g)
        let doorway = rrect(7.4, 4.4, 9.2, 15.8, 1.2)
        g.fill(doorway, hex(0xFFE09A))
        g.inside(doorway) { g in
            // The door's shadow falls across the light on the hinge side.
            g.fill(P("M6 4L15.2 6.4V22H6Z"), hex(0xF5C463))
        }
        // The edge: the door's thickness, a darker strip along the free side.
        g.fill(P("M13.4 6.2L14.9 6.9C15.2 7.1 15.4 7.4 15.4 7.8V21.6C15.4 22.2 15 22.5 14.4 22.4L13.4 22.2Z"), hex(0x8A4E2C))
        let leaf = P("M6.5 4.3L12.9 5.9C13.6 6.1 14 6.6 14 7.3V21.4C14 22.1 13.5 22.6 12.8 22.5L7.6 21.5C7 21.4 6.5 20.9 6.5 20.3Z")
        g.fill(leaf, hex(0xC97C45))
        g.fill(leaf.edge(-1, -1), hex(0xAE6535))
        g.fill(P("M8.2 7.2L11.9 8.1C12.1 8.2 12.2 8.3 12.2 8.5V11.5C12.2 11.8 12 11.9 11.7 11.9L8.4 11.5C8.2 11.5 8 11.3 8 11.1V7.6C8 7.3 8.1 7.2 8.2 7.2Z"), hex(0xB36A39))
        g.fill(circle(12.2, 14.4, 0.8), hex(0xF5C64E))
        g.fill(circle(12, 14.2, 0.3), .white.opacity(0.6))
    }

    /// A shut wooden door with two panels and a brass knob.
    fileprivate static func doorClosed(_ g: GraphicsContext) {
        doorFrame(g)
        let door = rrect(7.4, 4.4, 9.2, 15.8, 1.2)
        g.fill(door, hex(0xC97C45))
        g.fill(door.edge(-1, -1), hex(0xAE6535))
        g.fill(rrect(9, 6, 5, 4.8, 0.8), hex(0xB36A39))
        g.fill(rrect(9, 12.4, 5, 6.2, 0.8), hex(0xB36A39))
        g.fill(circle(15.1, 11.6, 0.8), hex(0xF5C64E))
        g.fill(circle(14.9, 11.4, 0.3), .white.opacity(0.6))
    }

    /// A folded paper dart seen from above, nose to the top right: the near wing, the far wing
    /// beyond the center fold, and the keel tucked under the fold. Blue paper, so it reads on gray.
    fileprivate static func paperPlane(_ g: GraphicsContext) {
        g.fill(P("M21 3L9.8 14.2L12 20.9C12.3 21.6 13.2 21.6 13.5 20.9Z"), hex(0x5E95E8))
        g.fill(P("M9.8 14.2L10.3 19C10.4 19.6 11.1 19.8 11.5 19.3L14.6 15.4Z"), hex(0x3A6FC4))
        g.fill(P("M21 3L3 10.3C2.3 10.6 2.3 11.5 3 11.8L9.8 14.2Z"), hex(0xA6CBFA))
        g.line(P("M21 3L9.8 14.2"), .white.opacity(0.7), 0.6)
    }

    /// A teal litter tray heaped with sandy litter, a periwinkle slotted scoop above it.
    fileprivate static func litter(_ g: GraphicsContext) {
        let sand = P("M4.4 13.6C5 11.8 7.4 11 9.6 11.4C11.2 10.6 14 10.6 15.6 11.6C17.4 11.2 19.2 12 19.8 13.6Z")
        g.fill(sand, hex(0xE9D4A4))
        g.fill(sand.edge(-1, -1), hex(0xD4BB85))
        for (x, y) in [(7.2, 12.4), (10.4, 11.8), (13.4, 12.6), (16.6, 12.4), (12, 13.2)] as [(CGFloat, CGFloat)] {
            g.fill(circle(x, y, 0.45), hex(0xB8975C))
        }
        let tray = P("M2.8 14H21.2L20.4 18.8C20.2 19.8 19.4 20.5 18.4 20.5H5.6C4.6 20.5 3.8 19.8 3.6 18.8Z")
        g.fill(tray, hex(0x2BB0A3))
        g.fill(tray.edge(-1.6, -1.2), hex(0x1E9488))
        let lip = rrect(2, 12.8, 20, 2.8, 1.4)
        g.fill(lip, hex(0x4FCBBF))
        g.fill(lip.edge(0, -1), hex(0x33B3A6))
        g.fill(rrect(3.6, 13.4, 5, 0.7, 0.35), .white.opacity(0.6))

        let r: (Path) -> Path = { $0.rotated(-20, about: CGPoint(x: 10, y: 6.6)) }
        let handle = rrect(12.6, 5.5, 7.4, 2.2, 1.1)
        let head = rrect(6.5, 4.1, 7, 5, 1.6)
        let slots = rrect(8.2, 5, 1.2, 3.2, 0.6).union(rrect(10.6, 5, 1.2, 3.2, 0.6))
        let scoop = head.union(handle).subtracting(slots)
        g.fill(r(scoop), hex(0x7C8CF8))
        g.fill(r(scoop.edge(0, -1)), hex(0x5B6CE0))
        g.fill(r(rrect(14.2, 5.9, 4, 0.6, 0.3)), .white.opacity(0.5))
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
