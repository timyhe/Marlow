import SwiftUI

// MARK: - The Bouba dog, sitting

/// The mascot sitting facing front, wagging its tail, blinking, and now and then glancing up and to the side.
/// Drawn as an illustration: orange fur with a white blaze, muzzle, chest and back paws, outlined in ink. The head is the
/// shipped `dog` icon's head. Explored in `design/mascot/tail-chase.html`
/// (outside this repo), on a 120-unit canvas with the floor at y 96.5.
struct SittingDog: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(paused: reduceMotion)) { context in
            // With Reduce Motion the clock stays at 0: tail at rest, eyes open.
            let t = reduceMotion ? 0 : context.date.timeIntervalSinceReferenceDate
            Canvas { g, size in Self.draw(in: &g, size: size, time: t) }
        }
        .aspectRatio(Self.viewBox.width / Self.viewBox.height, contentMode: .fit)
        .accessibilityHidden(true)
    }

    // MARK: Geometry (120-unit canvas)

    /// The dog, centred on its midline (x 60), with room for the tail's swing.
    static let viewBox = CGRect(x: 18, y: 16, width: 84, height: 83)

    private static let line: CGFloat = 2.0           // outline width
    private static let ink = Color(red: 31 / 255, green: 27 / 255, blue: 36 / 255)
    private static let tongueColor = Color(red: 1, green: 0.435, blue: 0.38)
    private static let headScale: CGFloat = 2.35
    /// The 24-unit icon canvas, set at `headScale` with its middle at (60, 37).
    private static let headTransform = CGAffineTransform(translationX: 60, y: 37)
        .scaledBy(x: headScale, y: headScale).translatedBy(x: -12, y: -12.1)

    private static let head = Path(svg: "M12 18.31C11.52 18.31 11 18.24 10.55 18.13C10.1 18.02 9.67 17.86 9.29 17.65C8.91 17.44 8.55 17.17 8.25 16.88C7.95 16.59 7.67 16.25 7.48 15.93C7.29 15.61 7.3 15.42 7.1 14.97C6.9 14.52 6.49 13.44 6.26 13.24C6.03 13.04 5.97 13.68 5.7 13.76C5.43 13.84 4.97 13.88 4.63 13.71C4.29 13.55 3.9 13.18 3.68 12.77C3.46 12.36 3.31 11.82 3.3 11.26C3.29 10.7 3.4 9.97 3.61 9.41C3.81 8.85 4.16 8.29 4.53 7.91C4.9 7.53 5.35 7.23 5.83 7.12C6.31 7.01 6.98 7.3 7.43 7.24C7.88 7.18 8.11 6.95 8.52 6.76C8.93 6.57 9.31 6.26 9.89 6.11C10.47 5.96 11.3 5.87 12 5.87C12.7 5.87 13.53 5.96 14.11 6.11C14.69 6.26 15.07 6.57 15.48 6.76C15.89 6.95 16.12 7.18 16.57 7.24C17.02 7.3 17.69 7.01 18.17 7.12C18.65 7.23 19.1 7.53 19.47 7.91C19.84 8.29 20.19 8.85 20.39 9.41C20.59 9.97 20.71 10.7 20.7 11.26C20.69 11.82 20.54 12.36 20.32 12.77C20.1 13.18 19.71 13.55 19.37 13.71C19.03 13.88 18.57 13.84 18.3 13.76C18.03 13.68 17.97 13.04 17.74 13.24C17.51 13.44 17.1 14.52 16.9 14.97C16.7 15.42 16.71 15.61 16.52 15.93C16.33 16.25 16.05 16.59 15.75 16.88C15.45 17.17 15.09 17.44 14.71 17.65C14.33 17.86 13.9 18.02 13.45 18.13C13 18.24 12.48 18.31 12 18.31Z").applying(headTransform)
    /// Ear edges: lines down the inside of each ear, as on the icon, stopping where the ear meets the face.
    private static let earLines = Path(svg: "M7.14 8.93C7.14 9.29 7.31 10.38 7.16 11.1C7.01 11.82 6.5 12.6 6.26 13.24M16.86 8.93C16.86 9.29 16.69 10.38 16.84 11.1C16.99 11.82 17.5 12.6 17.74 13.24").applying(headTransform)
    /// The white blaze down the forehead, widening into the muzzle; drawn clipped to the head.
    private static let blaze = Path(svg: "M12 6.2C11.35 6.2 11.05 8 10.95 9.6C10.85 11 10.1 11.9 8.9 12.9C7.7 13.9 7.6 16.3 9 17.4C10 18.2 11 18.5 12 18.5C13 18.5 14 18.2 15 17.4C16.4 16.3 16.3 13.9 15.1 12.9C13.9 11.9 13.15 11 13.05 9.6C12.95 8 12.65 6.2 12 6.2Z").applying(headTransform)
    private static let tongue = Path(svg: "M11.05 15.75C11.05 17.1 11.45 17.75 12 17.75C12.55 17.75 12.95 17.1 12.95 15.75Z").applying(headTransform)
    private static let nose = Path(svg: "M10.84 12.95H13.16C13.68 12.95 13.93 13.51 13.59 13.86L12.56 14.63C12.26 14.85 11.74 14.85 11.44 14.63L10.41 13.86C10.06 13.51 10.32 12.95 10.84 12.95Z").applying(headTransform)
    private static let mouth = Path(svg: "M12 14.96V15.6M8.9 14.87C9.59 16.16 11.23 16.46 12 15.39 12.77 16.46 14.41 16.16 15.1 14.87").applying(headTransform)
    private static let eyeCenters = [CGPoint(x: 9.3, y: 11.85), CGPoint(x: 14.7, y: 11.85)].map { $0.applying(headTransform) }
    private static let eyeRadius = 0.95 * headScale

    /// The chest, about as wide as the face, flaring a little toward the floor. Its top tucks up under the chin.
    private static let body = Path(svg: "M51.5 45C49 55 45.5 66 45 76C44.6 84 45 90.5 45.8 94C46.2 95.8 47.4 96.5 49.5 96.5H70.5C72.6 96.5 73.8 95.8 74.2 94C75 90.5 75.4 84 75 76C74.5 66 71 55 68.5 45Z")
    /// The white chest, down between the front legs to the floor; drawn clipped to the body.
    private static let bib = Path(svg: "M52 46C54 58 54.8 66 55 74V97H65V74C65.2 66 66 58 68 46Z")
    /// The haunches: narrow, close to the chest, and sloping outward toward the floor.
    private static let haunches = Path(svg: "M48 68.5C43 70 39.2 76 37.6 82.5C36.2 88.5 36.6 94.5 41 96.5H49ZM72 68.5C77 70 80.8 76 82.4 82.5C83.8 88.5 83.4 94.5 79 96.5H71Z")
    /// The inner edges of the two front legs, from mid-chest to the floor.
    private static let legLines = Path(svg: "M55 74C54.6 82 54.6 90 55 96.5M65 74C65.4 82 65.4 90 65 96.5")
    /// Two toes on each front paw.
    private static let toeLines = Path(svg: "M48.6 96.5V94M51.8 96.5V94M68.2 96.5V94M71.4 96.5V94")
    /// The back paws, pointing outward, tucked behind the front paws.
    private static let backPaws = Path(svg: "M34.5 96.5C34.5 93 37.2 90.8 40.5 90.8C44 90.8 48.5 93 48.5 96.5ZM85.5 96.5C85.5 93 82.8 90.8 79.5 90.8C76 90.8 71.5 93 71.5 96.5Z")
    private static let tail = Path(svg: "M78.5 84C87.5 83.5 93.5 77 94 67.5")
    private static let tailBase = CGPoint(x: 78.5, y: 84)


    // MARK: Motion

    private static let wagHz = 2.4           // wags a second
    private static let wagDegrees = 16.0
    private static let blinkEvery = 3.6      // seconds between blinks
    private static let blinkLength = 0.14
    /// A glance up: the head tips a little about the neck, and the eyes shift up and to the side,
    /// toward the icons orbiting above on the welcome screen.
    private static let headTilt = -6.0
    private static let neck = CGPoint(x: 60, y: 52)
    private static let gaze = CGSize(width: -0.45 * headScale, height: -0.4 * headScale)
    /// He mostly looks out at you, and now and then glances up. Two glances in each
    /// loop, unevenly spaced, so it doesn't read as a metronome.
    private static let glanceLoop = 17.0
    private static let glanceStarts = [4.0, 12.5]
    private static let glanceHold = 1.6       // seconds held looking up
    private static let glanceTurn = 0.35      // seconds to look down, and to look back up

    /// How far into a glance he is at `t`: 0 straight ahead, 1 looking up.
    private static func glance(at t: Double) -> Double {
        let u = t.truncatingRemainder(dividingBy: glanceLoop)
        for start in glanceStarts {
            let x = u - start
            guard x > 0, x < glanceHold + 2 * glanceTurn else { continue }
            let k = min(1, x / glanceTurn, (glanceHold + 2 * glanceTurn - x) / glanceTurn)
            return k * k * (3 - 2 * k)
        }
        return 0
    }

    private static func draw(in g: inout GraphicsContext, size: CGSize, time t: Double) {
        let vb = viewBox
        let s = min(size.width / vb.width, size.height / vb.height)
        g.translateBy(x: (size.width - vb.width * s) / 2, y: (size.height - vb.height * s) / 2)
        g.scaleBy(x: s, y: s)
        g.translateBy(x: -vb.minX, y: -vb.minY)

        let fur = GraphicsContext.Shading.color(.boubaOrange)
        let white = GraphicsContext.Shading.color(.white)
        let outline = GraphicsContext.Shading.color(ink)
        let round = { (w: CGFloat) in StrokeStyle(lineWidth: w, lineCap: .round, lineJoin: .round) }
        /// Fills a shape and outlines it, so it sits cleanly over whatever was drawn before.
        func part(_ c: GraphicsContext, _ path: Path, _ fill: GraphicsContext.Shading) {
            c.fill(path, with: fill)
            c.stroke(path, with: outline, style: round(line))
        }

        // Back to front: tail, haunches, back paws, chest and front legs, then the head.
        var tailContext = g
        let wag = sin(t * 2 * .pi * wagHz) * wagDegrees
        tailContext.translateBy(x: tailBase.x, y: tailBase.y)
        tailContext.rotate(by: .degrees(-wag))
        tailContext.translateBy(x: -tailBase.x, y: -tailBase.y)
        tailContext.stroke(tail, with: outline, style: round(6.5 + 2 * line))
        tailContext.stroke(tail, with: fur, style: round(6.5))

        part(g, haunches, fur)
        part(g, backPaws, white)

        g.fill(body, with: fur)
        var chest = g
        chest.clip(to: body)
        chest.fill(bib, with: white)
        g.stroke(body, with: outline, style: round(line))
        g.stroke(legLines, with: outline, style: round(line))
        g.stroke(toeLines, with: outline, style: round(line * 0.8))

        // Glancing up, the head tips and the eyes look up and to the side.
        let look = glance(at: t)
        var h = g
        h.translateBy(x: neck.x, y: neck.y)
        h.rotate(by: .degrees(headTilt * look))
        h.translateBy(x: -neck.x, y: -neck.y)

        h.fill(head, with: fur)
        var face = h
        face.clip(to: head)
        face.fill(blaze, with: white)
        h.stroke(head, with: outline, style: round(line))
        h.stroke(earLines, with: outline, style: round(line))
        h.fill(tongue, with: .color(tongueColor))
        h.stroke(tongue, with: outline, style: round(line * 0.8))
        h.stroke(mouth, with: outline, style: round(line))
        h.fill(nose, with: outline)

        let phase = t.truncatingRemainder(dividingBy: blinkEvery) - (blinkEvery - blinkLength)
        let lid = phase > 0 ? max(0.1, abs(phase - blinkLength / 2) / (blinkLength / 2)) : 1
        for c in eyeCenters {
            let r = eyeRadius, e = CGPoint(x: c.x + gaze.width * look, y: c.y + gaze.height * look)
            h.fill(Path(ellipseIn: CGRect(x: e.x - r, y: e.y - r * lid, width: 2 * r, height: 2 * r * lid)), with: outline)
        }
    }
}

// MARK: - SVG path data

extension Path {
    /// A path from SVG path data. Handles the absolute commands the Bouba drawings use (M, L, H, V, C, Z),
    /// including a command's numbers running on into repeats of it.
    init(svg data: String) {
        self.init()
        var numbers: [CGFloat] = []
        var command: Character?
        var current = CGPoint.zero
        var start = CGPoint.zero

        func flush() {
            guard let c = command else { return }
            var n = numbers[...]
            func take(_ k: Int) -> [CGFloat]? {
                guard n.count >= k else { return nil }
                defer { n = n.dropFirst(k) }
                return Array(n.prefix(k))
            }
            switch c {
            case "M":
                if let p = take(2) { current = CGPoint(x: p[0], y: p[1]); start = current; move(to: current) }
                while let p = take(2) { current = CGPoint(x: p[0], y: p[1]); addLine(to: current) }
            case "L":
                while let p = take(2) { current = CGPoint(x: p[0], y: p[1]); addLine(to: current) }
            case "H":
                while let p = take(1) { current.x = p[0]; addLine(to: current) }
            case "V":
                while let p = take(1) { current.y = p[0]; addLine(to: current) }
            case "C":
                while let p = take(6) {
                    current = CGPoint(x: p[4], y: p[5])
                    addCurve(to: current, control1: CGPoint(x: p[0], y: p[1]), control2: CGPoint(x: p[2], y: p[3]))
                }
            case "Z", "z":
                closeSubpath(); current = start
            default:
                assertionFailure("Unsupported SVG path command \(c)")
            }
            numbers.removeAll(keepingCapacity: true)
        }

        var token = ""
        func endNumber() {
            if let v = Double(token) { numbers.append(CGFloat(v)) }
            token = ""
        }
        for ch in data {
            if ch.isLetter && ch != "e" && ch != "E" {
                endNumber(); flush(); command = ch
            } else if ch == "-" && !token.isEmpty && token.last != "e" && token.last != "E" {
                endNumber(); token = "-"
            } else if ch == "." && token.contains(".") {
                endNumber(); token = "."
            } else if ch == " " || ch == "," || ch == "\n" {
                endNumber()
            } else {
                token.append(ch)
            }
        }
        endNumber(); flush()
    }
}

#Preview {
    SittingDog()
        .padding(40)
        .background(Color.surface)
}

extension SittingDog {
    /// Its width on the welcome and launch screens, the same on both so it keeps its size from one to the other.
    static let welcomeWidth: CGFloat = 218
    /// How far below its spot in the layout it sits on those screens, with its rings on the welcome screen.
    static let welcomeDrop: CGFloat = 80
}
