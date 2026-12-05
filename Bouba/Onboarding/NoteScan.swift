import SwiftUI
import UIKit

// MARK: - Scan result (pretend)

/// MOCK DATA: what "reading" a care note produces. No backend reads notes yet, so every scan returns
/// this sample. The pet it fills in is real once created (name, routine, vet and medical go to Supabase),
/// but the vet permission is mock data like the rest of `VetPermission`.
struct NoteScanResult {
    var species: Species
    var name: String
    var breed: String
    var age: Int
    var size: PetSize
    var routine: [RoutineSuggestion]
    var vetName: String
    var vetPhone: String
    var permission: VetPermission
    var mustNotEat: [String]
    var medical: String

    static let sample = NoteScanResult(
        species: .dog,
        name: "Biscuit",
        breed: "Goldendoodle",
        age: 4,
        size: .medium,
        routine: [
            .init(id: "scan-potty-am", kind: .bathroom, title: "Morning potty", hour: 7, minute: 0, amount: ""),
            .init(id: "scan-breakfast", kind: .food, title: "Breakfast", hour: 7, minute: 30, amount: "1 cup + pumpkin"),
            .init(id: "scan-meds", kind: .medication, title: "Apoquel", hour: 7, minute: 30, amount: "1 pill with food"),
            .init(id: "scan-walk", kind: .walk, title: "Park loop", hour: 12, minute: 30, amount: "30 min"),
            .init(id: "scan-potty-pm", kind: .bathroom, title: "Afternoon potty", hour: 16, minute: 0, amount: ""),
            .init(id: "scan-dinner", kind: .food, title: "Dinner", hour: 18, minute: 0, amount: "1 cup"),
            .init(id: "scan-potty-bed", kind: .bathroom, title: "Last potty", hour: 22, minute: 0, amount: ""),
            .init(id: "scan-play", kind: .play, title: "Tug and fetch", hour: 15, minute: 0, amount: "15 min", selectedByDefault: false),
        ],
        vetName: "Brooklyn Paws Veterinary",
        vetPhone: "(718) 555-0142",
        permission: .callFirst,
        mustNotEat: ["Grapes", "Chocolate"],
        medical: "Apoquel daily for itchy skin"
    )
}

// MARK: - Picking the note

enum NoteSource: Identifiable {
    case camera, photos, files
    var id: Self { self }
}

/// The system camera. SwiftUI has no camera view of its own.
struct CameraPicker: UIViewControllerRepresentable {
    var onPick: (UIImage) -> Void
    @Environment(\.dismiss) private var dismiss

    static var isAvailable: Bool { UIImagePickerController.isSourceTypeAvailable(.camera) }

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ controller: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: CameraPicker
        init(_ parent: CameraPicker) { self.parent = parent }

        func imagePickerController(_ picker: UIImagePickerController,
                                   didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let image = info[.originalImage] as? UIImage { parent.onPick(image) }
            parent.dismiss()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}

// MARK: - Scanning screen

/// "Reads" the chosen note: a paper note with a purple laser sweeping over it, then hands back the result.
struct NoteScanView: View {
    var onCancel: () -> Void
    var onFinish: (NoteScanResult) -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var statusIndex = 0
    @State private var done = false

    private static let statuses = [
        "Reading the handwriting",
        "Finding the daily routine",
        "Picking out vet details",
        "Almost there",
    ]

    var body: some View {
        NavigationStack { content }
    }

    private var content: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 16)

            ScanningNote(isScanning: !done, reduceMotion: reduceMotion)
                .frame(maxWidth: 220)
                // Purple sparkles on the note's top-right corner mark the reading as automatic.
                .overlay(alignment: .topTrailing) {
                    Image("sparkles")
                        .font(.system(size: 30, weight: .semibold))
                        .foregroundStyle(Self.scanColor)
                        .rotationEffect(.degrees(-2.5))
                        .offset(x: 14, y: 4)
                        .accessibilityHidden(true)
                }
                // The check pops in over the middle of the note when it's done, upright even though the paper is tilted.
                .overlay {
                    if done {
                        doneCheck
                            .transition(reduceMotion ? .opacity
                                        : .scale(scale: 0.4).combined(with: .opacity))
                    }
                }
                .animation(reduceMotion ? .boubaFade : .spring(duration: 0.45, bounce: 0.4), value: done)

            Spacer(minLength: 16)

            // Title and subtitle swap together as one block, drifting up as they cross-fade.
            ZStack {
                if done {
                    statusText(title: "Got it", subtitle: "Let's check what we found.")
                        .transition(textSwap)
                } else {
                    statusText(title: "Scanning note…", subtitle: Self.statuses[statusIndex])
                        .transition(textSwap)
                }
            }
            .animation(.spring(duration: 0.5, bounce: 0), value: done)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 24)
            .padding(.bottom, 56)
            .accessibilityElement(children: .combine)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(OnboardingBackground())
        .toolbar {
            // Kept in place and faded out when done, so the toolbar never collapses and shifts the note.
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel", icon: "cross") { onCancel() }
                    .tint(Color.primary)
                    .opacity(done ? 0 : 1)
                    .disabled(done)
                    .animation(.boubaFade, value: done)
            }
        }
        .boubaFeedback(.boubaPrimary, trigger: done)
        .task { await run() }
    }

    private var doneCheck: some View {
        Image("check-circle")
            .font(.system(size: 64, weight: .semibold))
            .foregroundStyle(Self.scanColor)
            // White disc behind so the check reads cleanly on the paper.
            .background(Circle().fill(.white).padding(6))
            .shadow(color: Self.scanColor.opacity(0.35), radius: 14, y: 6)
    }

    /// Reading a note is the app's one automatic step, so it's purple rather than brand orange.
    static let scanColor = BoubaPalette.purple

    private var textSwap: AnyTransition {
        reduceMotion ? .opacity
            : .asymmetric(insertion: .opacity.combined(with: .offset(y: 10)),
                          removal: .opacity.combined(with: .offset(y: -10)))
    }

    private func statusText(title: String, subtitle: String) -> some View {
        VStack(spacing: 8) {
            Text(title).boubaFont(.largeTitle)
            Text(subtitle)
                .font(.boubaSecondary(.body))
                .foregroundStyle(Color.textSecondary)
                .contentTransition(.opacity)
                .animation(.boubaFade, value: subtitle)
        }
    }

    /// Steps through the status lines, then finishes. Pretend timing until the backend does the reading.
    private func run() async {
        for i in Self.statuses.indices {
            statusIndex = i
            try? await Task.sleep(for: .seconds(1.1))
            if Task.isCancelled { return }
        }
        done = true
        try? await Task.sleep(for: .seconds(1.2))
        if Task.isCancelled { return }
        onFinish(.sample)
    }
}

/// A taped-down sheet of ruled paper with a scanner laser.
private struct ScanningNote: View {
    var isScanning: Bool
    var reduceMotion: Bool

    private static let paper = Color(red: 1.0, green: 0.976, blue: 0.91)
    private static let rule = Color(red: 0.55, green: 0.70, blue: 0.86).opacity(0.45)
    private static let margin = Color(red: 0.93, green: 0.42, blue: 0.42).opacity(0.55)
    private static let lineHeight: CGFloat = 20
    private static let topInset: CGFloat = 32

    var body: some View {
        paper
            .aspectRatio(0.74, contentMode: .fit)
            .overlay { laser(.glow) }
            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
            .overlay(alignment: .top) { tape }
            // The beam sits outside the clip so it reaches past the paper's edges.
            .overlay { laser(.beam) }
            .rotationEffect(.degrees(-2.5))
            // Paper sitting on a surface: a soft wide shadow and a tight contact shadow.
            .shadow(color: .black.opacity(0.10), radius: 18, y: 12)
            .shadow(color: .black.opacity(0.12), radius: 2, y: 1)
            .padding(.vertical, 16)
            .accessibilityHidden(true)
    }

    private var paper: some View {
        GeometryReader { geo in
            let lineCount = Int((geo.size.height - Self.topInset) / Self.lineHeight)
            ZStack(alignment: .topLeading) {
                Self.paper
                // A faint warm vignette so the paper doesn't read as a flat fill.
                RadialGradient(colors: [.clear, Color.brown.opacity(0.08)], center: .center,
                               startRadius: geo.size.width * 0.3, endRadius: geo.size.width * 0.9)

                // Ruled lines.
                ForEach(0..<max(lineCount, 0), id: \.self) { i in
                    Rectangle()
                        .fill(Self.rule)
                        .frame(height: 1)
                        .offset(y: Self.topInset + CGFloat(i + 1) * Self.lineHeight)
                }
                // Margin line.
                Rectangle()
                    .fill(Self.margin)
                    .frame(width: 1.5)
                    .offset(x: 24)

            }
        }
    }

    private var tape: some View {
        Rectangle()
            .fill(Color.white.opacity(0.55))
            .overlay(Rectangle().fill(Color(red: 0.95, green: 0.9, blue: 0.75).opacity(0.35)))
            .frame(width: 68, height: 20)
            .shadow(color: .black.opacity(0.06), radius: 1, y: 1)
            .rotationEffect(.degrees(4))
            .offset(y: -8)
    }

    private enum LaserPart { case glow, beam }

    /// How far the beam reaches past each side of the paper.
    private static let beamOverhang: CGFloat = 28

    /// The beam sweeps top to bottom and back, easing at each end, with a glow trailing behind it.
    /// Drawn in two parts: the glow stays on the paper, the beam reaches past it.
    private func laser(_ part: LaserPart) -> some View {
        GeometryReader { geo in
            TimelineView(.animation(paused: !isScanning || reduceMotion)) { context in
                let period = 2.4
                let t = context.date.timeIntervalSinceReferenceDate
                let phase = (t.truncatingRemainder(dividingBy: period)) / period
                // 0 → 1 → 0 with ease-in-out at the ends.
                let progress = reduceMotion ? 0.5 : (1 - cos(phase * 2 * .pi)) / 2
                let goingDown = phase < 0.5
                let y = geo.size.height * progress
                // The trail follows the beam's speed: full mid-sweep, nothing at the turn, so it never
                // flips from one side of the beam to the other in a single frame.
                let speed = reduceMotion ? 0 : abs(sin(phase * 2 * .pi))
                let trail: CGFloat = 70 * speed

                ZStack(alignment: .topLeading) {
                    if part == .glow {
                    // Glow trailing behind the beam.
                    LinearGradient(colors: [NoteScanView.scanColor.opacity(0), NoteScanView.scanColor.opacity(0.28)],
                                   startPoint: goingDown ? .top : .bottom,
                                   endPoint: goingDown ? .bottom : .top)
                        .frame(height: trail)
                        .offset(y: goingDown ? y - trail : y)
                        .opacity(speed)
                        .blendMode(.multiply)
                    } else {
                    // The beam: a soft purple glow with no hard core, fading out at both ends past the paper.
                    ZStack {
                        Capsule().fill(NoteScanView.scanColor.opacity(0.35)).frame(height: 18).blur(radius: 9)
                        Capsule().fill(NoteScanView.scanColor.opacity(0.7)).frame(height: 5).blur(radius: 2.5)
                    }
                    .frame(height: 3)
                        .mask {
                            LinearGradient(stops: [.init(color: .clear, location: 0),
                                                   .init(color: .black, location: 0.12),
                                                   .init(color: .black, location: 0.88),
                                                   .init(color: .clear, location: 1)],
                                           startPoint: .leading, endPoint: .trailing)
                                // Tall enough that the blur's soft edges are never trimmed.
                                .padding(.vertical, -40)
                        }
                        .frame(width: geo.size.width + Self.beamOverhang * 2)
                        .offset(x: -Self.beamOverhang, y: y - 1.5)
                    }
                }
                .opacity(isScanning ? 1 : 0)
            }
        }
        .animation(.boubaFade, value: isScanning)
        .allowsHitTesting(false)
    }
}

#Preview {
    NoteScanView(onCancel: {}, onFinish: { _ in })
}
