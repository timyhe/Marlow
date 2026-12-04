import SwiftUI

// MARK: - The Bouba dog, sitting by its bowl

/// The mascot sitting facing front beside its kibble bowl, wagging its tail, blinking, and now and then glancing down at the bowl.
/// One colour (brand orange unless given), with its details cut out, so whatever is behind it shows through them. The head is the
/// shipped `dog` icon's head; the bowl is the shipped solid `bowl` icon. Explored in `design/mascot/tail-chase.html`
/// (outside this repo), on a 120-unit canvas with the floor at y 96.5.
struct SittingDog: View {
    var color: Color = .boubaOrange
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(paused: reduceMotion)) { context in
            // With Reduce Motion the clock stays at 0: tail at rest, eyes open.
            let t = reduceMotion ? 0 : context.date.timeIntervalSinceReferenceDate
            Canvas { g, size in Self.draw(in: &g, size: size, time: t, color: color) }
        }
        .aspectRatio(Self.viewBox.width / Self.viewBox.height, contentMode: .fit)
        .accessibilityHidden(true)
    }

    // MARK: Geometry (120-unit canvas)

    /// The dog and bowl together, with room for the tail's swing.
    static let viewBox = CGRect(x: 0, y: 20, width: 104, height: 80)

    private static let cut: CGFloat = 2.4            // cut width on the body; the head's ear cut at its scale
    private static let headScale: CGFloat = 2.35
    /// The 24-unit icon canvas, set at `headScale` with its middle at (60, 37).
    private static let headTransform = CGAffineTransform(translationX: 60, y: 37)
        .scaledBy(x: headScale, y: headScale).translatedBy(x: -12, y: -12.1)
    /// The 24-unit bowl icon, 1.35× and standing on the floor to the dog's right (our left), clear of its paw.
    private static let bowlTransform = CGAffineTransform(translationX: -1.5, y: 68.3).scaledBy(x: 1.35, y: 1.35)

    private static let head = Path(svg: "M12 18.31C11.52 18.31 11 18.24 10.55 18.13C10.1 18.02 9.67 17.86 9.29 17.65C8.91 17.44 8.55 17.17 8.25 16.88C7.95 16.59 7.67 16.25 7.48 15.93C7.29 15.61 7.3 15.42 7.1 14.97C6.9 14.52 6.49 13.44 6.26 13.24C6.03 13.04 5.97 13.68 5.7 13.76C5.43 13.84 4.97 13.88 4.63 13.71C4.29 13.55 3.9 13.18 3.68 12.77C3.46 12.36 3.31 11.82 3.3 11.26C3.29 10.7 3.4 9.97 3.61 9.41C3.81 8.85 4.16 8.29 4.53 7.91C4.9 7.53 5.35 7.23 5.83 7.12C6.31 7.01 6.98 7.3 7.43 7.24C7.88 7.18 8.11 6.95 8.52 6.76C8.93 6.57 9.31 6.26 9.89 6.11C10.47 5.96 11.3 5.87 12 5.87C12.7 5.87 13.53 5.96 14.11 6.11C14.69 6.26 15.07 6.57 15.48 6.76C15.89 6.95 16.12 7.18 16.57 7.24C17.02 7.3 17.69 7.01 18.17 7.12C18.65 7.23 19.1 7.53 19.47 7.91C19.84 8.29 20.19 8.85 20.39 9.41C20.59 9.97 20.71 10.7 20.7 11.26C20.69 11.82 20.54 12.36 20.32 12.77C20.1 13.18 19.71 13.55 19.37 13.71C19.03 13.88 18.57 13.84 18.3 13.76C18.03 13.68 17.97 13.04 17.74 13.24C17.51 13.44 17.1 14.52 16.9 14.97C16.7 15.42 16.71 15.61 16.52 15.93C16.33 16.25 16.05 16.59 15.75 16.88C15.45 17.17 15.09 17.44 14.71 17.65C14.33 17.86 13.9 18.02 13.45 18.13C13 18.24 12.48 18.31 12 18.31Z").applying(headTransform)
    /// Ear edges: free lines down the inside of each ear, as on the icon.
    private static let earCuts = Path(svg: "M7.14 8.93C7.14 9.29 7.31 10.38 7.16 11.1C7.01 11.82 6.5 12.6 6.26 13.24C6.02 13.88 5.8 14.66 5.71 14.94M16.86 8.93C16.86 9.29 16.69 10.38 16.84 11.1C16.99 11.82 17.5 12.6 17.74 13.24C17.98 13.88 18.2 14.66 18.29 14.94").applying(headTransform)
    private static let nose = Path(svg: "M10.84 12.95H13.16C13.68 12.95 13.93 13.51 13.59 13.86L12.56 14.63C12.26 14.85 11.74 14.85 11.44 14.63L10.41 13.86C10.06 13.51 10.32 12.95 10.84 12.95Z").applying(headTransform)
    private static let mouth = Path(svg: "M12 14.96V15.6M8.9 14.87C9.59 16.16 11.23 16.46 12 15.39 12.77 16.46 14.41 16.16 15.1 14.87").applying(headTransform)
    private static let eyeCenters = [CGPoint(x: 9.3, y: 11.85), CGPoint(x: 14.7, y: 11.85)].map { $0.applying(headTransform) }
    private static let eyeRadius = 0.95 * headScale

    /// The chest, about as wide as the face, flaring a little toward the floor.
    private static let body = Path(svg: "M49.5 50C47.5 58 45.5 66 45 76C44.6 84 45 90.5 45.8 94C46.2 95.8 47.4 96.5 49.5 96.5H70.5C72.6 96.5 73.8 95.8 74.2 94C75 90.5 75.4 84 75 76C74.5 66 72.5 58 70.5 50Z")
    /// The haunches: narrow, close to the chest, and sloping outward toward the floor.
    private static let haunches = Path(svg: "M48 68.5C43 70 39.2 76 37.6 82.5C36.2 88.5 36.6 94.5 41 96.5H49ZM72 68.5C77 70 80.8 76 82.4 82.5C83.8 88.5 83.4 94.5 79 96.5H71Z")
    /// The inner edges of the two front legs, from mid-chest to the floor.
    private static let legCuts = Path(svg: "M55 74C54.6 82 54.6 90 55 96.5M65 74C65.4 82 65.4 90 65 96.5")
    /// Two toes on each front paw.
    private static let toeCuts = Path(svg: "M48.6 96.5V94M51.8 96.5V94M68.2 96.5V94M71.4 96.5V94")
    /// The back paws, pointing outward, tucked behind the front paws.
    private static let backPaws = Path(svg: "M34.5 96.5C34.5 93 37.2 90.8 40.5 90.8C44 90.8 48.5 93 48.5 96.5ZM85.5 96.5C85.5 93 82.8 90.8 79.5 90.8C76 90.8 71.5 93 71.5 96.5Z")
    private static let tail = Path(svg: "M78.5 84C87.5 83.5 93.5 77 94 67.5")
    private static let tailBase = CGPoint(x: 78.5, y: 84)

    private static let bowl = Path(svg: "M5.603 10.464C 5.012 9.94 4.747 9.257 4.807 8.417C 4.868 7.707 5.158 7.124 5.678 6.67C 6.005 6.384 6.363 6.199 6.749 6.116C 7.29 4.577 8.371 3.894 9.991 4.066C 10.966 3.307 12.044 3.195 13.227 3.732C 14.603 3.494 15.6 3.997 16.217 5.24C 16.868 5.313 17.464 5.571 18.005 6.014C 18.741 6.616 19.138 7.363 19.193 8.255C 19.252 9.068 18.998 9.754 18.429 10.312C 17.929 10.803 17.327 11.053 16.625 11.061C 13.552 12.647 10.48 12.653 7.407 11.078C 6.71 11.118 6.109 10.914 5.603 10.464ZM11.54 5.992C 11.47 6.053 11.414 6.125 11.373 6.209C 11.332 6.292 11.308 6.38 11.302 6.472C 11.295 6.565 11.307 6.655 11.336 6.743C 11.366 6.831 11.411 6.91 11.472 6.98C 11.503 7.015 11.536 7.046 11.572 7.074C 11.609 7.102 11.647 7.126 11.689 7.147C 11.73 7.167 11.772 7.184 11.817 7.196C 11.861 7.208 11.906 7.215 11.952 7.218C 11.998 7.222 12.044 7.22 12.089 7.214C 12.135 7.208 12.179 7.198 12.223 7.184C 12.267 7.169 12.308 7.15 12.348 7.127C 12.388 7.104 12.425 7.078 12.46 7.048C 12.65 6.882 12.864 6.842 13.102 6.928C 13.145 6.944 13.189 6.955 13.235 6.962C 13.28 6.969 13.326 6.971 13.372 6.969C 13.418 6.967 13.463 6.961 13.508 6.95C 13.552 6.939 13.595 6.923 13.637 6.904C 13.679 6.884 13.718 6.861 13.755 6.834C 13.792 6.806 13.826 6.776 13.857 6.742C 13.888 6.708 13.915 6.671 13.939 6.632C 13.963 6.593 13.983 6.551 13.998 6.508C 14.014 6.465 14.025 6.421 14.032 6.375C 14.039 6.33 14.041 6.284 14.039 6.238C 14.037 6.192 14.031 6.147 14.02 6.102C 14.009 6.058 13.993 6.015 13.974 5.973C 13.954 5.931 13.931 5.892 13.904 5.855C 13.876 5.818 13.846 5.784 13.812 5.753C 13.778 5.722 13.741 5.695 13.702 5.671C 13.663 5.647 13.621 5.627 13.578 5.612C 12.824 5.339 12.144 5.466 11.54 5.992ZM7.763 7.914C 7.745 8.006 7.745 8.097 7.764 8.188C 7.782 8.279 7.817 8.363 7.869 8.44C 7.92 8.517 7.985 8.581 8.062 8.633C 8.139 8.684 8.223 8.719 8.314 8.737C 8.36 8.746 8.405 8.75 8.451 8.75C 8.497 8.75 8.543 8.745 8.588 8.736C 8.633 8.727 8.676 8.714 8.719 8.696C 8.761 8.679 8.802 8.657 8.84 8.631C 8.878 8.606 8.913 8.577 8.946 8.544C 8.978 8.512 9.007 8.476 9.033 8.438C 9.058 8.4 9.08 8.359 9.097 8.317C 9.115 8.274 9.128 8.231 9.137 8.186C 9.23 7.715 9.501 7.48 9.95 7.48C 9.996 7.48 10.041 7.476 10.087 7.467C 10.132 7.458 10.175 7.444 10.218 7.427C 10.26 7.409 10.301 7.388 10.339 7.362C 10.377 7.336 10.412 7.307 10.445 7.275C 10.477 7.242 10.506 7.207 10.532 7.169C 10.558 7.131 10.579 7.09 10.597 7.048C 10.614 7.005 10.628 6.962 10.637 6.917C 10.646 6.871 10.65 6.826 10.65 6.78C 10.65 6.734 10.646 6.689 10.637 6.643C 10.628 6.598 10.614 6.555 10.597 6.512C 10.579 6.47 10.558 6.429 10.532 6.391C 10.506 6.353 10.477 6.318 10.445 6.285C 10.412 6.253 10.377 6.224 10.339 6.198C 10.301 6.172 10.26 6.151 10.218 6.133C 10.175 6.116 10.132 6.102 10.087 6.093C 10.041 6.084 9.996 6.08 9.95 6.08C 8.734 6.08 8.005 6.691 7.763 7.914ZM13.819 8.558C 13.791 8.594 13.766 8.633 13.746 8.674C 13.725 8.715 13.708 8.757 13.696 8.802C 13.683 8.846 13.676 8.891 13.672 8.937C 13.669 8.983 13.67 9.028 13.675 9.074C 13.681 9.12 13.69 9.164 13.705 9.208C 13.719 9.252 13.738 9.294 13.76 9.334C 13.783 9.374 13.809 9.411 13.839 9.446C 13.869 9.481 13.902 9.512 13.938 9.541C 13.974 9.569 14.013 9.594 14.054 9.614C 14.095 9.635 14.137 9.652 14.182 9.664C 14.226 9.677 14.271 9.684 14.317 9.688C 14.363 9.691 14.408 9.69 14.454 9.685C 14.5 9.679 14.544 9.67 14.588 9.655C 14.632 9.641 14.674 9.622 14.714 9.6C 14.754 9.577 14.791 9.551 14.826 9.521C 14.861 9.491 14.892 9.458 14.921 9.422C 15.186 9.084 15.522 8.945 15.931 9.003C 15.977 9.009 16.022 9.011 16.068 9.009C 16.114 9.006 16.159 9 16.204 8.988C 16.248 8.977 16.291 8.961 16.333 8.941C 16.374 8.921 16.413 8.898 16.45 8.87C 16.487 8.842 16.52 8.812 16.551 8.777C 16.582 8.743 16.609 8.706 16.632 8.667C 16.656 8.627 16.675 8.586 16.69 8.542C 16.706 8.499 16.716 8.454 16.723 8.409C 16.729 8.363 16.731 8.318 16.729 8.272C 16.726 8.226 16.72 8.181 16.708 8.136C 16.697 8.092 16.681 8.049 16.661 8.007C 16.641 7.966 16.618 7.927 16.59 7.89C 16.562 7.853 16.532 7.82 16.497 7.789C 16.463 7.758 16.426 7.731 16.387 7.708C 16.347 7.684 16.306 7.665 16.262 7.65C 16.219 7.634 16.174 7.624 16.129 7.617C 15.187 7.482 14.417 7.796 13.819 8.558ZM12 13.575C 14.89 13.575 17.404 12.692 19.543 10.925C 19.632 10.852 19.732 10.798 19.843 10.763C 19.954 10.729 20.067 10.718 20.183 10.729C 20.298 10.74 20.407 10.773 20.51 10.827C 20.612 10.881 20.701 10.953 20.775 11.043C 20.863 11.15 20.922 11.27 20.953 11.405L 22.248 17.085C 22.409 17.668 22.336 18.206 22.031 18.698C 21.759 19.138 21.359 19.443 20.832 19.614C 18.034 21.055 15.09 21.775 12 21.775C 8.91 21.775 5.966 21.055 3.168 19.614C 2.641 19.443 2.241 19.138 1.969 18.698C 1.664 18.206 1.591 17.668 1.752 17.085L 3.047 11.405C 3.06 11.349 3.078 11.295 3.101 11.243C 3.125 11.19 3.153 11.141 3.186 11.094C 3.22 11.047 3.257 11.004 3.299 10.964C 3.341 10.925 3.386 10.89 3.434 10.859C 3.483 10.829 3.534 10.803 3.588 10.783C 3.641 10.762 3.697 10.747 3.753 10.737C 3.81 10.728 3.867 10.724 3.924 10.725C 3.982 10.727 4.039 10.734 4.095 10.747C 4.23 10.778 4.35 10.837 4.457 10.925C 6.596 12.692 9.11 13.575 12 13.575Z").applying(bowlTransform)

    // MARK: Motion

    private static let wagHz = 2.4           // wags a second
    private static let wagDegrees = 16.0
    private static let blinkEvery = 3.6      // seconds between blinks
    private static let blinkLength = 0.14
    /// Looking down at the bowl: the head tips toward it about the neck, and the eyes shift down and toward it.
    private static let headTilt = -9.0
    private static let neck = CGPoint(x: 60, y: 52)
    private static let gaze = CGSize(width: -0.6 * headScale, height: 0.45 * headScale)
    /// He mostly looks out at you, and now and then glances down at the bowl. Two glances in each
    /// loop, unevenly spaced, so it doesn't read as a metronome.
    private static let glanceLoop = 17.0
    private static let glanceStarts = [4.0, 12.5]
    private static let glanceHold = 1.6       // seconds held looking at the bowl
    private static let glanceTurn = 0.35      // seconds to look down, and to look back up

    /// How far he's looking at the bowl at `t`: 0 straight ahead, 1 at the bowl.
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

    private static func draw(in g: inout GraphicsContext, size: CGSize, time t: Double, color: Color) {
        let vb = viewBox
        let s = min(size.width / vb.width, size.height / vb.height)
        g.translateBy(x: (size.width - vb.width * s) / 2, y: (size.height - vb.height * s) / 2)
        g.scaleBy(x: s, y: s)
        g.translateBy(x: -vb.minX, y: -vb.minY)

        // Everything goes in one layer, so the cuts open through to whatever is behind.
        g.drawLayer { l in
            let paint = GraphicsContext.Shading.color(color)
            var cutter = l
            cutter.blendMode = .destinationOut
            let round = { (w: CGFloat) in StrokeStyle(lineWidth: w, lineCap: .round, lineJoin: .round) }

            l.fill(bowl, with: paint)

            var tailContext = l
            let wag = sin(t * 2 * .pi * wagHz) * wagDegrees
            tailContext.translateBy(x: tailBase.x, y: tailBase.y)
            tailContext.rotate(by: .degrees(-wag))
            tailContext.translateBy(x: -tailBase.x, y: -tailBase.y)
            tailContext.stroke(tail, with: paint, style: round(6.5))

            // Back to front: haunches, back paws, then the chest and front legs over them.
            // Parts drawn over others carry a halo: a cut just outside their edge parts them from what's beneath.
            l.fill(haunches, with: paint)
            cutter.stroke(backPaws, with: paint, style: round(cut * 2))
            l.fill(backPaws, with: paint)
            cutter.stroke(body, with: paint, style: round(cut * 2))
            l.fill(body, with: paint)
            cutter.stroke(legCuts, with: paint, style: round(cut))
            cutter.stroke(toeCuts, with: paint, style: round(cut * 0.75))

            // Glancing at the bowl, the head tips toward it and the eyes look down at it.
            let look = glance(at: t)
            let tipped = { (context: GraphicsContext) -> GraphicsContext in
                var h = context
                h.translateBy(x: neck.x, y: neck.y)
                h.rotate(by: .degrees(headTilt * look))
                h.translateBy(x: -neck.x, y: -neck.y)
                return h
            }
            var headWhite = tipped(l), headCut = tipped(cutter)
            headCut.stroke(head, with: paint, style: round(cut * 2))
            headWhite.fill(head, with: paint)
            headCut.stroke(earCuts, with: paint, style: round(headScale * 1.0))
            headCut.fill(nose, with: paint)
            headCut.stroke(mouth, with: paint, style: round(headScale * 1.2))

            let phase = t.truncatingRemainder(dividingBy: blinkEvery) - (blinkEvery - blinkLength)
            let lid = phase > 0 ? max(0.1, abs(phase - blinkLength / 2) / (blinkLength / 2)) : 1
            for c in eyeCenters {
                let r = eyeRadius, e = CGPoint(x: c.x + gaze.width * look, y: c.y + gaze.height * look)
                headCut.fill(Path(ellipseIn: CGRect(x: e.x - r, y: e.y - r * lid, width: 2 * r, height: 2 * r * lid)), with: paint)
            }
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
    static let welcomeWidth: CGFloat = 270
    /// How far below its spot in the layout it sits on those screens.
    static let welcomeDrop: CGFloat = 72
}
