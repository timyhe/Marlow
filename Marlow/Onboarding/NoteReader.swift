import FoundationModels
import PDFKit
import UIKit
import Vision

/// A care note picked to fill in a new pet: a photo of it, or a file.
enum CareNote {
    case image(UIImage)
    case file(URL)
}

/// Reads a care note into the answers pet creation asks for. Everything happens on this phone, with
/// the system's text recognition and language model, so the note is never sent anywhere.
enum NoteReader {
    /// Whether this phone can read notes. Needs Apple Intelligence, turned on.
    static var isAvailable: Bool { SystemLanguageModel.default.isAvailable }

    enum Failure: LocalizedError {
        case noText, notCareNotes

        var errorDescription: String? {
            switch self {
            case .noText: "We couldn't find any writing on it. Try a sharper photo, with the whole note in view."
            case .notCareNotes: "We couldn't find a routine or pet details in it."
            }
        }
    }

    static func read(_ note: CareNote) async throws -> NoteScanResult {
        // The model reads about 4,000 tokens at once; a care note fits well within this.
        let text = String(try await text(of: note).trimmingCharacters(in: .whitespacesAndNewlines).prefix(6000))
        guard !text.isEmpty else { throw Failure.noText }
        let session = LanguageModelSession(instructions: """
            You copy facts about a pet out of a care note its owner wrote. Only use what the note says. \
            Leave text empty, and optional values out, when the note doesn't say.
            """)
        let note = try await session.respond(to: "The care note:\n\n\(text)", generating: ScannedNote.self,
                                             options: GenerationOptions(temperature: 0)).content
        let result = NoteScanResult(note)
        guard !result.name.isEmpty || !result.routine.isEmpty else { throw Failure.notCareNotes }
        return result
    }

    // MARK: Text

    private static func text(of note: CareNote) async throws -> String {
        switch note {
        case .image(let image):
            return try await recognize(image)
        case .file(let url):
            let scoped = url.startAccessingSecurityScopedResource()
            defer { if scoped { url.stopAccessingSecurityScopedResource() } }
            let data = try Data(contentsOf: url)
            if let image = UIImage(data: data) { return try await recognize(image) }
            if let pdf = PDFDocument(data: data) { return try await text(of: pdf) }
            return try NSAttributedString(data: data, options: [:], documentAttributes: nil).string
        }
    }

    /// A PDF's own text, or what's written on its pages if it's a scan.
    private static func text(of pdf: PDFDocument) async throws -> String {
        if let text = pdf.string, !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return text }
        var pages: [String] = []
        for i in 0..<min(pdf.pageCount, 4) {
            guard let page = pdf.page(at: i) else { continue }
            let size = page.bounds(for: .mediaBox).size
            pages.append(try await recognize(page.thumbnail(of: CGSize(width: size.width * 2, height: size.height * 2), for: .mediaBox)))
        }
        return pages.joined(separator: "\n")
    }

    private static func recognize(_ image: UIImage) async throws -> String {
        // Redrawn upright, since recognition ignores how the photo is turned.
        guard let cgImage = image.resized(maxSide: 3000).cgImage else { return "" }
        var request = RecognizeTextRequest()
        request.recognitionLevel = .accurate
        return try await request.perform(on: cgImage)
            .compactMap { $0.topCandidates(1).first?.string }
            .joined(separator: "\n")
    }
}

// MARK: - What the model fills in

@Generable
private struct ScannedNote {
    @Guide(description: "The pet's name")
    var name: String
    var species: ScannedSpecies
    var breed: String
    @Guide(description: "Age in whole years")
    var age: Int?
    var size: ScannedSize?
    @Guide(description: "Every feeding, medication, walk and other daily task in the note, from morning to night. Skip none, including dinner and bedtime")
    var tasks: [ScannedTask]
    @Guide(description: "The vet clinic's name")
    var vetClinic: String
    var vetPhone: String
    @Guide(description: "Foods the pet must not eat, one per entry")
    var mustNotEat: [String]
    @Guide(description: "Health conditions and medication only, not foods or routine. Empty if there are none")
    var medical: String
}

@Generable
private enum ScannedSpecies { case dog, cat, other }

@Generable
private enum ScannedSize { case small, medium, large, extraLarge }

@Generable
private enum ScannedKind { case food, water, medication, bathroom, walk, play, litter, treat, grooming, other }

@Generable
private struct ScannedTask {
    var kind: ScannedKind
    @Guide(description: "A name of one to three words, such as Breakfast or Morning walk")
    var title: String
    @Guide(description: "When it's done, copied exactly from the note, such as 7:30, 6pm or noon")
    var time: String
    @Guide(description: "How much or how long, such as 1 cup or 30 min. Empty if the note doesn't say")
    var amount: String
}

private extension NoteScanResult {
    init(_ note: ScannedNote) {
        // The model sometimes says it doesn't know instead of leaving text empty.
        func clean(_ text: String) -> String {
            let text = text.trimmingCharacters(in: .whitespacesAndNewlines)
            return ["unknown", "none", "n/a", "not specified", "no amount"].contains(text.lowercased()) ? "" : text
        }
        let species: Species = switch note.species {
        case .dog: .dog
        case .cat: .cat
        case .other: .other
        }
        let size: PetSize? = switch note.size {
        case .small: .small
        case .medium: .medium
        case .large: .large
        case .extraLarge: .extraLarge
        case nil: nil
        }
        self.init(
            species: species,
            name: clean(note.name),
            breed: clean(note.breed),
            age: note.age.flatMap { (1...30).contains($0) ? $0 : nil },
            size: size,
            routine: note.tasks.enumerated().compactMap { i, task in
                let title = task.title.lowercased()
                // Vet details and foods to avoid have their own places; they aren't things to do.
                guard !clean(task.title).isEmpty, title != "vet", !title.contains("vet appointment"),
                      !title.contains("not eat") else { return nil }
                let time = NotedTime(task.time, title: task.title)
                return RoutineSuggestion(id: "scan-\(i)", kind: TaskKind(titled: title) ?? task.kind.taskKind, title: clean(task.title),
                                         hour: time.hour, minute: time.minute, amount: clean(task.amount))
            },
            vetName: clean(note.vetClinic),
            vetPhone: clean(note.vetPhone),
            mustNotEat: note.mustNotEat.map(clean).filter { !$0.isEmpty },
            medical: clean(note.medical)
        )
    }
}

/// A time of day as people write it in a note. The model copies it and this works it out, since a
/// small model gets the conversion wrong.
private struct NotedTime {
    var hour = 9
    var minute = 0

    init(_ written: String, title: String) {
        let text = written.lowercased()
        let words = text + " " + title.lowercased()
        func says(_ options: String...) -> Bool { options.contains { words.contains($0) } }

        if let match = text.firstMatch(of: #/(\d{1,2})(?:[:.](\d{2}))?\s*(a|p)?/#),
           let hour = Int(match.1), hour < 24 {
            self.hour = hour
            minute = min(match.2.flatMap { Int($0) } ?? 0, 59)
            if match.3 == "p" || (match.3 == nil && hour < 12 && says("dinner", "supper", "evening", "night", "bed", "afternoon")) {
                if hour < 12 { self.hour += 12 }
            } else if match.3 == "a", hour == 12 {
                self.hour = 0
            }
        } else if says("afternoon") {   // before "noon", which it contains
            hour = 15
        } else if says("noon", "lunch", "midday") {
            hour = 12
        } else if says("dinner", "supper", "evening") {
            hour = 18
        } else if says("bed", "night") {
            hour = 21
        } else if says("morning", "breakfast") {
            hour = 8
        }
    }
}

private extension TaskKind {
    /// The kind a task's name gives away, which is surer than the model's pick.
    init?(titled title: String) {
        let names: [(TaskKind, [String])] = [
            (.litter, ["litter"]), (.bathroom, ["potty", "pee"]), (.walk, ["walk"]), (.water, ["water"]),
            (.medication, ["pill", "medication", "meds"]), (.food, ["breakfast", "lunch", "dinner", "supper"]),
        ]
        guard let match = names.first(where: { $0.1.contains { title.contains($0) } }) else { return nil }
        self = match.0
    }
}

private extension ScannedKind {
    var taskKind: TaskKind {
        switch self {
        case .food: .food
        case .water: .water
        case .medication: .medication
        case .bathroom: .bathroom
        case .walk: .walk
        case .play: .play
        case .litter: .litter
        case .treat: .treat
        case .grooming: .grooming
        case .other: .custom
        }
    }
}
