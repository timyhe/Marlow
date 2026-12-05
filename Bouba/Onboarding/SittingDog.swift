import SwiftUI

// MARK: - The Bouba dog, sitting

/// The mascot sitting facing front, wagging its tail, blinking, now and then glancing about, and once in a while sticking out his tongue.
/// Tap him and he's happy: a soft haptic, his eyes turn to upside-down U's and his tongue pops out for a moment.
/// Drawn flat, without outlines: parts are told apart by tone (darker orange ears, haunches and tail; a white blaze,
/// muzzle and chest; cream back paws), with a red collar and yellow buckle under the chin. The head is the
/// shipped `dog` icon's head. Explored in `design/mascot/tail-chase.html`
/// (outside this repo), on a 120-unit canvas with the floor at y 96.5.
struct SittingDog: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// When he was last tapped; nil once his happy moment is over.
    @State private var tappedAt: Date?

    var body: some View {
        TimelineView(.animation(paused: reduceMotion)) { context in
            // With Reduce Motion the clock stays at 0: tail at rest, eyes open.
            let t = reduceMotion ? 0 : context.date.timeIntervalSinceReferenceDate
            // Seconds since the tap. With Reduce Motion the clock is stopped, so hold the middle of the moment:
            // the happy face switches straight on and off instead of easing.
            let sinceTap = tappedAt.map { reduceMotion ? Self.happyLength / 2 : context.date.timeIntervalSince($0) }
            Canvas { g, size in Self.draw(in: &g, size: size, time: t, sinceTap: sinceTap) }
        }
        .aspectRatio(Self.viewBox.width / Self.viewBox.height, contentMode: .fit)
        .contentShape(Rectangle())
        .onTapGesture {
            Haptics.play(.boubaSelect)
            tappedAt = .now
        }
        .onAppear { Haptics.prepare() }
        // Clears the moment once it's over; a new tap restarts it.
        .task(id: tappedAt) {
            guard tappedAt != nil, (try? await Task.sleep(for: .seconds(Self.happyLength))) != nil else { return }
            tappedAt = nil
        }
        .accessibilityHidden(true)
    }

    // MARK: Geometry (120-unit canvas)

    /// The dog, centred on its midline (x 60), with room for the tail's swing.
    static let viewBox = CGRect(x: 13, y: 16, width: 94, height: 83)

    // Palette: one orange in three tones, white and cream, and a warm dark brown for the eyes, nose and mouth.
    private static let fur = Color.boubaOrange
    private static let furShade = Color.boubaOrangeShade
    private static let cream = Color(red: 1, green: 228 / 255, blue: 210 / 255)
    private static let creamShade = Color(red: 240 / 255, green: 196 / 255, blue: 172 / 255)
    /// A warm chocolate brown for the eyes, nose and smile: dark enough to read, softer than near-black.
    private static let eyeBrown = Color(red: 96 / 255, green: 52 / 255, blue: 34 / 255)
    private static let headScale: CGFloat = 2.35
    /// The 24-unit icon canvas, set at `headScale` with its middle at (60, 37).
    private static let headTransform = CGAffineTransform(translationX: 60, y: 37)
        .scaledBy(x: headScale, y: headScale).translatedBy(x: -12, y: -12.1)

    private static let head = Path(svg: "M12 18.31C11.52 18.31 11 18.24 10.55 18.13C10.1 18.02 9.67 17.86 9.29 17.65C8.91 17.44 8.55 17.17 8.25 16.88C7.95 16.59 7.67 16.25 7.48 15.93C7.29 15.61 7.3 15.42 7.1 14.97C6.9 14.52 6.49 13.44 6.26 13.24C6.03 13.04 5.97 13.68 5.7 13.76C5.43 13.84 4.97 13.88 4.63 13.71C4.29 13.55 3.9 13.18 3.68 12.77C3.46 12.36 3.31 11.82 3.3 11.26C3.29 10.7 3.4 9.97 3.61 9.41C3.81 8.85 4.16 8.29 4.53 7.91C4.9 7.53 5.35 7.23 5.83 7.12C6.31 7.01 6.98 7.3 7.43 7.24C7.88 7.18 8.11 6.95 8.52 6.76C8.93 6.57 9.31 6.26 9.89 6.11C10.47 5.96 11.3 5.87 12 5.87C12.7 5.87 13.53 5.96 14.11 6.11C14.69 6.26 15.07 6.57 15.48 6.76C15.89 6.95 16.12 7.18 16.57 7.24C17.02 7.3 17.69 7.01 18.17 7.12C18.65 7.23 19.1 7.53 19.47 7.91C19.84 8.29 20.19 8.85 20.39 9.41C20.59 9.97 20.71 10.7 20.7 11.26C20.69 11.82 20.54 12.36 20.32 12.77C20.1 13.18 19.71 13.55 19.37 13.71C19.03 13.88 18.57 13.84 18.3 13.76C18.03 13.68 17.97 13.04 17.74 13.24C17.51 13.44 17.1 14.52 16.9 14.97C16.7 15.42 16.71 15.61 16.52 15.93C16.33 16.25 16.05 16.59 15.75 16.88C15.45 17.17 15.09 17.44 14.71 17.65C14.33 17.86 13.9 18.02 13.45 18.13C13 18.24 12.48 18.31 12 18.31Z").applying(headTransform)
    /// The nose, smile and tongue sit a little lower on the face than in the icon, leaving more muzzle above them.
    private static let mouthTransform = CGAffineTransform(translationX: 0, y: 0.4).concatenating(headTransform)
    /// The tongue, out in full: a rounded tab hanging from the middle of the smile, drawn growing down from `tongueRoot`.
    private static let tongue = Path(svg: "M10.95 15.3V16.55C10.95 17.25 11.42 17.7 12 17.7C12.58 17.7 13.05 17.25 13.05 16.55V15.3Z").applying(mouthTransform)
    private static let tongueCrease = Path(svg: "M12 15.6V16.6").applying(mouthTransform)
    private static let tongueRoot = CGPoint(x: 12, y: 15.3).applying(mouthTransform)
    /// Everything below the smile: the tongue is clipped to it, so none of it shows above the mouth line.
    private static let belowSmile = Path(svg: "M8.9 14.87C9.59 16.16 11.23 16.46 12 15.39C12.77 16.46 14.41 16.16 15.1 14.87V21H8.9Z").applying(mouthTransform)
    private static let tongueColor = Color(red: 1, green: 112 / 255, blue: 125 / 255)
    private static let tongueShade = Color(red: 222 / 255, green: 82 / 255, blue: 100 / 255)
    /// The face: the head without its ears, split from them down the icon's ear lines. Drawn clipped to the head,
    /// over the head in the darker ear tone.
    private static let face = Path(svg: "M7.14 3V8.93C7.14 9.29 7.31 10.38 7.16 11.1C7.01 11.82 6.5 12.6 6.26 13.24C6.02 13.88 5.8 14.66 5.71 14.94V21H18.29V14.94C18.2 14.66 17.98 13.88 17.74 13.24C17.5 12.6 16.99 11.82 16.84 11.1C16.69 10.38 16.86 9.29 16.86 8.93V3Z").applying(headTransform)

    /// The white blaze: a narrow stripe from mid-forehead down between the eyes, so they sit wholly in orange, widening into the muzzle below them.
    /// Drawn clipped to the head.
    private static let blaze = Path(svg: "M12 8.2C11.45 8.2 11.1 9.2 11 10.3C10.9 11.6 10.85 12.4 10.6 12.85C9.6 13.3 8 14.1 7.85 15.6C7.75 16.7 8.2 17.2 8.9 17.6C9.9 18.3 11 18.6 12 18.6C13 18.6 14.1 18.3 15.1 17.6C15.8 17.2 16.25 16.7 16.15 15.6C16 14.1 14.4 13.3 13.4 12.85C13.15 12.4 13.1 11.6 13 10.3C12.9 9.2 12.55 8.2 12 8.2Z").applying(headTransform)
    private static let nose = Path(svg: "M10.84 12.95H13.16C13.68 12.95 13.93 13.51 13.59 13.86L12.56 14.63C12.26 14.85 11.74 14.85 11.44 14.63L10.41 13.86C10.06 13.51 10.32 12.95 10.84 12.95Z").applying(mouthTransform)
    private static let mouth = Path(svg: "M12 14.96V15.6M8.9 14.87C9.59 16.16 11.23 16.46 12 15.39 12.77 16.46 14.41 16.16 15.1 14.87").applying(mouthTransform)
    private static let eyeCenters = [CGPoint(x: 9.3, y: 11.85), CGPoint(x: 14.7, y: 11.85)].map { $0.applying(headTransform) }
    private static let eyeRadius = 0.8 * headScale

    /// The chest and front legs: the shoulders swell out below the neck, the forearms taper in to the wrists,
    /// and the legs flare again into two round front paws. Its top tucks up under the chin.
    private static let body = Path(svg: "M51.5 45C48.2 52 44.6 60 44.3 69C44.1 75 45.6 81 46 86.5C46.2 88.5 44.9 90.5 44.9 92.8C44.9 95.3 47.2 96.8 50.3 96.8C53 96.8 54.8 95.6 55.4 94.2H64.6C65.2 95.6 67 96.8 69.7 96.8C72.8 96.8 75.1 95.3 75.1 92.8C75.1 90.5 73.8 88.5 74 86.5C74.4 81 75.9 75 75.7 69C75.4 60 71.8 52 68.5 45Z")
    /// The white chest, down between the front legs to the floor; drawn clipped to the body.
    /// The white chest and belly, from under the chin to a rounded bottom above the floor, with orange fur under the belly.
    private static let bib = Path(svg: "M52 46C54 58 54.8 66 55 74V86.5C55 89.4 57.2 90.8 60 90.8C62.8 90.8 65 89.4 65 86.5V74C65.2 66 66 58 68 46Z")
    /// A red collar round the neck, keeping the white muzzle and chest apart. It curves round the neck (the ends ride
    /// higher than the middle), runs just past the neck with rounded ends, and its top tucks under the head,
    /// so it sits flush against the chin. Drawn under the head.
    private static let collar = Path(svg: "M49.7 47.5C54 50.4 66 50.4 70.3 47.5C71.3 47.7 71.7 50.6 70.8 51.6C66.2 56.4 53.8 56.4 49.2 51.6C48.3 50.6 48.7 47.7 49.7 47.5Z")
    /// The collar's buckle: a yellow frame with the red showing through, and its prong down the middle.
    private static let buckle = Path(roundedRect: CGRect(x: 57.7, y: 51.8, width: 4.6, height: 3.7), cornerRadius: 1.3)
    private static let buckleProng = Path(svg: "M60 52.7V54.6")
    private static let collarRed = Color(red: 226 / 255, green: 58 / 255, blue: 64 / 255)
    private static let buckleYellow = Color(red: 1, green: 196 / 255, blue: 54 / 255)
    /// The haunches: a rounded thigh swelling out from the hip to the knee, then the leg bending back in at an angle
    /// down to the back paw, as a sitting dog's folded hind leg does.
    private static let haunches = Path(svg: "M48.5 67C43 67.5 37.5 72.5 36.3 79C35.5 83 37.3 86.3 40.5 88.6L44 91.5V96.5H49ZM71.5 67C77 67.5 82.5 72.5 83.7 79C84.5 83 82.7 86.3 79.5 88.6L76 91.5V96.5H71Z")
    /// The back paws, pointing outward, tucked behind the front paws.
    /// Light lines parting the toes: two on each front paw, two on the visible part of each back paw.
    private static let frontToes = Path(svg: "M48.7 95.4V93.6M52 95.4V93.6M68 95.4V93.6M71.3 95.4V93.6")
    private static let backToes = Path(svg: "M38.6 95.5V93.4M41.9 95.5V93.2M81.4 95.5V93.4M78.1 95.5V93.2")
    private static let backPaws = Path(svg: "M36.6 96.8C35 96.8 34.1 95.6 34.3 94C34.7 91.2 37.5 89.4 41 89.4C44.6 89.4 47.6 91.5 47.6 94.6C47.6 96 46.8 96.8 45.4 96.8ZM83.4 96.8C85 96.8 85.9 95.6 85.7 94C85.3 91.2 82.5 89.4 79 89.4C75.4 89.4 72.4 91.5 72.4 94.6C72.4 96 73.2 96.8 74.6 96.8Z")
    /// How thick the tail is at its root; it tapers from there to a point.
    private static let tailRootWidth = 7.2
    /// The tail at rest, as a cubic from its base: base, two control points, tip.
    private static let tailRest = [CGPoint(x: 78.5, y: 84), CGPoint(x: 87.5, y: 83.5), CGPoint(x: 93.5, y: 77), CGPoint(x: 94, y: 67.5)]


    // MARK: Motion

    private static let wagHz = 2.4           // wags a second
    private static let wagDegrees = 14.0     // swing at the base; further along it swings wider and later
    private static let blinkEvery = 3.6      // seconds between blinks
    private static let blinkLength = 0.14
    /// A glance: the head tips a little about the neck, and the eyes shift toward where he's looking.
    private struct Glance {
        let start: Double     // seconds into the loop
        let gaze: CGSize      // how far the eyes move, looking all the way
        let tilt: Double      // degrees the head tips; negative tips it to his right (our left)
    }
    private static let neck = CGPoint(x: 60, y: 52)
    /// He mostly looks out at you, and now and then glances somewhere else: up at the icons orbiting above,
    /// off to the side, down at the floor. Unevenly spaced, so it doesn't read as a metronome.
    private static let glanceLoop = 22.0
    private static let glances = [
        Glance(start: 3.0, gaze: CGSize(width: -0.45 * headScale, height: -0.4 * headScale), tilt: -6),   // up and left
        Glance(start: 7.8, gaze: CGSize(width: 0.5 * headScale, height: 0.05 * headScale), tilt: 3),      // off to the right
        Glance(start: 13.0, gaze: CGSize(width: 0.45 * headScale, height: -0.4 * headScale), tilt: 6),    // up and right
        Glance(start: 18.2, gaze: CGSize(width: -0.3 * headScale, height: 0.35 * headScale), tilt: -3),   // down at the floor
    ]
    private static let glanceHold = 1.6       // seconds held looking away
    private static let glanceTurn = 0.35      // seconds to look away, and to look back

    /// Where he's glancing at `t` and how far: 0 straight ahead, 1 looking all the way.
    private static func glance(at t: Double) -> (amount: Double, gaze: CGSize, tilt: Double) {
        let u = t.truncatingRemainder(dividingBy: glanceLoop)
        for g in glances {
            let x = u - g.start
            guard x > 0, x < glanceHold + 2 * glanceTurn else { continue }
            let k = min(1, x / glanceTurn, (glanceHold + 2 * glanceTurn - x) / glanceTurn)
            return (k * k * (3 - 2 * k), g.gaze, g.tilt)
        }
        return (0, .zero, 0)
    }

    /// Once a loop, looking straight out between two glances, he pokes his tongue out, holds it, and draws it back in.
    private static let tongueStart = 10.6
    private static let tongueHold = 1.5
    private static let tongueOutTime = 0.34   // seconds to pop out
    private static let tongueInTime = 0.2     // seconds to slip back in

    /// How far his tongue is out at `t`, in the loop's own lick: 0 in, 1 all the way out.
    private static func tongueOut(at t: Double) -> Double {
        lick(t.truncatingRemainder(dividingBy: glanceLoop) - tongueStart, hold: tongueHold)
    }

    /// A lick, `x` seconds after it starts, held out for `hold` seconds. The tongue pops out with a springy
    /// overshoot, stretching about 10% past full before settling, and slips back in slowly at first, then quickly.
    private static func lick(_ x: Double, hold: Double) -> Double {
        guard x > 0 else { return 0 }
        if x < tongueOutTime {
            // Ease-out with overshoot ("back" easing).
            let p = x / tongueOutTime - 1, c = 1.70158
            return 1 + (c + 1) * p * p * p + c * p * p
        }
        let back = x - tongueOutTime - hold
        guard back > 0 else { return 1 }
        guard back < tongueInTime else { return 0 }
        // Ease-in: slow to start, quick at the end.
        let p = back / tongueInTime
        return 1 - p * p * p
    }

    /// The wagging tail at `t`. Each point along it swings about the base, the further out the wider and the later,
    /// so the tail bends as it goes and its tip whips through after the base turns, like a spring. The wag also
    /// drifts a little in pace and swells and calms in strength, so it never settles into a metronome.
    private static func tailPath(at t: Double) -> Path {
        let phase = t * 2 * .pi * wagHz + 0.6 * sin(t * 2 * .pi / 3.1)
        let strength = 0.85 + 0.25 * sin(t * 2 * .pi / 4.7)
        // Swing (times wagDegrees) and lag (radians) of the two control points and the tip.
        let reach: [(swing: Double, lag: Double)] = [(1.0, 0.0), (1.4, 0.6), (1.8, 1.15)]
        let base = tailRest[0]
        let p = zip(tailRest.dropFirst(), reach).map { point, r -> CGPoint in
            let a = -sin(phase - r.lag) * wagDegrees * r.swing * strength * .pi / 180
            let dx = point.x - base.x, dy = point.y - base.y
            return CGPoint(x: base.x + dx * cos(a) - dy * sin(a), y: base.y + dx * sin(a) + dy * cos(a))
        }
        // A tapering shape round that centreline: thick at the root, narrowing to a soft point at the tip.
        let c = [base, p[0], p[1], p[2]]
        func point(_ s: Double) -> CGPoint {
            let u = 1 - s
            let w = [u * u * u, 3 * u * u * s, 3 * u * s * s, s * s * s]
            return CGPoint(x: zip(w, c).reduce(0) { $0 + $1.0 * $1.1.x }, y: zip(w, c).reduce(0) { $0 + $1.0 * $1.1.y })
        }
        func direction(_ s: Double) -> CGVector {
            let u = 1 - s
            let dx = 3 * u * u * (c[1].x - c[0].x) + 6 * u * s * (c[2].x - c[1].x) + 3 * s * s * (c[3].x - c[2].x)
            let dy = 3 * u * u * (c[1].y - c[0].y) + 6 * u * s * (c[2].y - c[1].y) + 3 * s * s * (c[3].y - c[2].y)
            let l = max(hypot(dx, dy), 0.0001)
            return CGVector(dx: dx / l, dy: dy / l)
        }
        let steps = 24
        var left: [CGPoint] = [], right: [CGPoint] = []
        for i in 0...steps {
            let s = Double(i) / Double(steps)
            let half = tailRootWidth / 2 * pow(1 - s, 0.8) + 0.35
            let q = point(s), d = direction(s)
            left.append(CGPoint(x: q.x - d.dy * half, y: q.y + d.dx * half))
            right.append(CGPoint(x: q.x + d.dy * half, y: q.y - d.dx * half))
        }
        let tip = point(1), d = direction(1)
        var path = Path()
        path.addLines(left)
        // Round off the point just slightly.
        path.addQuadCurve(to: right[steps], control: CGPoint(x: tip.x + d.dx * 0.9, y: tip.y + d.dy * 0.9))
        path.addLines(right.reversed())
        path.closeSubpath()
        return path
    }

    /// How long a tap keeps him happy, easing in and out included.
    private static let happyLength = 1.6
    private static let happyTurn = 0.16   // seconds to change eyes, each way

    /// How happy he is `x` seconds after a tap: 0 his usual eyes, 1 upside-down U's.
    private static func happiness(since x: Double) -> Double {
        guard x > 0, x < happyLength else { return 0 }
        let k = min(1, x / happyTurn, (happyLength - x) / happyTurn)
        return k * k * (3 - 2 * k)
    }

    private static func draw(in g: inout GraphicsContext, size: CGSize, time t: Double, sinceTap: Double?) {
        let happy = sinceTap.map(happiness(since:)) ?? 0
        // Petted, his tongue pops out too, slipping back in just as his eyes open again.
        let tapLick = sinceTap.map { lick($0, hold: happyLength - tongueOutTime - tongueInTime) } ?? 0
        let vb = viewBox
        let s = min(size.width / vb.width, size.height / vb.height)
        g.translateBy(x: (size.width - vb.width * s) / 2, y: (size.height - vb.height * s) / 2)
        g.scaleBy(x: s, y: s)
        g.translateBy(x: -vb.minX, y: -vb.minY)

        let round = { (w: CGFloat) in StrokeStyle(lineWidth: w, lineCap: .round, lineJoin: .round) }

        // Back to front: tail, haunches and back paws, chest and front legs, then the head.
        g.fill(tailPath(at: t), with: .color(furShade))

        g.fill(haunches, with: .color(furShade))
        g.fill(backPaws, with: .color(cream))
        // Toe lines stop short of the floor, and are clipped to their paws so no end pokes out.
        var backFeet = g
        backFeet.clip(to: backPaws)
        backFeet.stroke(backToes, with: .color(creamShade), style: round(0.75))

        // Glancing away, the head tips and the eyes look where he's looking.
        let (look, gaze, tilt) = glance(at: t)
        let headTurn = CGAffineTransform(translationX: neck.x, y: neck.y)
            .rotated(by: tilt * look * .pi / 180)
            .translatedBy(x: -neck.x, y: -neck.y)

        g.fill(body, with: .color(fur))
        var chest = g
        chest.clip(to: body)
        chest.fill(bib, with: .color(.white))
        chest.stroke(frontToes, with: .color(furShade), style: round(0.75))
        g.fill(collar, with: .color(collarRed))
        g.stroke(buckle, with: .color(buckleYellow), lineWidth: 1.1)
        g.stroke(buckleProng, with: .color(buckleYellow), style: round(0.8))

        var h = g
        h.concatenate(headTurn)
        h.fill(head, with: .color(furShade))
        var faceContext = h
        faceContext.clip(to: head)
        faceContext.fill(face, with: .color(fur))
        faceContext.fill(blaze, with: .color(.white))
        // The tongue grows down out of the smile, under the mouth line.
        let lick = max(tongueOut(at: t), tapLick)
        if lick > 0.01 {
            var tongueContext = h
            tongueContext.clip(to: belowSmile)
            tongueContext.translateBy(x: tongueRoot.x, y: tongueRoot.y)
            tongueContext.scaleBy(x: 0.7 + 0.3 * lick, y: lick)
            tongueContext.translateBy(x: -tongueRoot.x, y: -tongueRoot.y)
            tongueContext.fill(tongue, with: .color(tongueColor))
            tongueContext.stroke(tongueCrease, with: .color(tongueShade), style: round(0.22 * headScale))
        }
        h.stroke(mouth, with: .color(eyeBrown), style: round(0.42 * headScale))
        h.fill(nose, with: .color(eyeBrown))

        let phase = t.truncatingRemainder(dividingBy: blinkEvery) - (blinkEvery - blinkLength)
        let lid = phase > 0 ? max(0.1, abs(phase - blinkLength / 2) / (blinkLength / 2)) : 1
        // Going happy, the pills squash shut like a blink, then the upside-down U's rise out of the closed line.
        let open = max(0, 1 - 2 * happy), arch = max(0, 2 * happy - 1)
        for c in eyeCenters {
            let e = CGPoint(x: c.x + gaze.width * look, y: c.y + gaze.height * look)
            let r = eyeRadius
            if open > 0 {
                // Tall pills, squashing to a short dash as he blinks.
                let w = r * 1.5, ht = max(r * 0.25, r * 2.2 * lid * open)
                h.fill(Path(roundedRect: CGRect(x: e.x - w / 2, y: e.y - ht / 2, width: w, height: ht), cornerRadius: min(w, ht) / 2),
                       with: .color(eyeBrown))
            } else {
                // Happy: a small upside-down U, its ends running straight down (a round top on upright sides).
                let a = 0.8 * r, foot = e.y + 0.6 * r, lift = 1.6 * r * arch
                var u = Path()
                u.move(to: CGPoint(x: e.x - a, y: foot))
                u.addCurve(to: CGPoint(x: e.x + a, y: foot),
                           control1: CGPoint(x: e.x - a, y: foot - lift), control2: CGPoint(x: e.x + a, y: foot - lift))
                h.stroke(u, with: .color(eyeBrown), style: round(0.48 * headScale))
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
    static let welcomeWidth: CGFloat = 244
    /// How far below its spot in the layout it sits on those screens, with its rings on the welcome screen.
    static let welcomeDrop: CGFloat = 80
}
