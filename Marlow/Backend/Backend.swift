import Foundation
import Supabase

/// The one place the app talks to Supabase. Reads select the tables (Row Level Security limits
/// them to the signed-in person's pets); every write is one database function, called with `rpc`.
/// Nothing outside this file imports Supabase.
final class Backend: Sendable {
    static let shared = Backend()

    /// The dev project. The publishable key is meant to ship in the app; what it can do is
    /// limited by the database's policies and functions.
    private static let url = URL(string: "https://qlubjvzgxsgffqrkqrns.supabase.co")!
    private static let publishableKey = "sb_publishable_rDzPWqnxMR9kFF-uRZqQkg_I1vd0ilo"

    private let client = SupabaseClient(
        supabaseURL: Backend.url,
        supabaseKey: Backend.publishableKey,
        options: SupabaseClientOptions(
            db: .init(decoder: .database),
            // The stored session is used right away, so a signed-in launch never flashes the
            // welcome screen; an expired one is refreshed, or signed out if that fails.
            // Kept where the widget can read it too (see SessionStorage).
            // The widget refreshes only when a request needs it, never on a timer of its own.
            auth: .init(storage: SessionStorage(),
                        autoRefreshToken: !Bundle.main.bundlePath.hasSuffix(".appex"),
                        emitLocalSessionAsInitialSession: true),
            // A request that gets no data for 15s fails, rather than after URLSession's default 60s, so
            // a connection that's there but not working doesn't hold up the tries behind the skeleton.
            // It counts silence, not total time: a long upload that keeps moving is fine.
            global: .init(session: Backend.session)
        )
    )

    private static let session: URLSession = {
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 15
        return URLSession(configuration: configuration)
    }()

    private var photos: StorageFileApi { client.storage.from("photos") }

    // MARK: Sign-in

    /// The signed-in account's phone number in E.164 form, or nil when signed out. The current
    /// state comes first, then every change.
    func accountChanges() -> AsyncStream<String?> {
        AsyncStream { continuation in
            let task = Task {
                for await (_, session) in client.auth.authStateChanges {
                    continuation.yield(session.map { "+" + ($0.user.phone ?? "").trimmingPlus })
                }
                continuation.finish()
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    }

    func sendCode(to phone: PhoneNumber) async throws {
        try await run { try await client.auth.signInWithOTP(phone: phone.e164) }
    }

    func verify(_ phone: PhoneNumber, code: String) async throws {
        try await run { _ = try await client.auth.verifyOTP(phone: phone.e164, token: code, type: .sms) }
    }

    func signOut() async {
        // Local sign-out still happens when the server can't be reached.
        try? await client.auth.signOut(scope: .local)
    }

    /// Texts a code to a new number for the signed-in account. The number changes once
    /// `confirmPhoneChange` accepts it.
    func requestPhoneChange(to phone: PhoneNumber) async throws {
        try await run { _ = try await client.auth.update(user: UserAttributes(phone: phone.e164)) }
    }

    func confirmPhoneChange(to phone: PhoneNumber, code: String) async throws {
        try await run { _ = try await client.auth.verifyOTP(phone: phone.e164, token: code, type: .phoneChange) }
    }

    // MARK: Reads

    struct Snapshot {
        var pets: [Pet]
        var relations: [PetRelation]
        var people: [Person]
        var tasks: [CareTask]
        var occurrences: [TaskOccurrence]
        var invites: [Invite]
        var homes: [HomeAccess]
        var updates: [PetUpdate]
    }

    /// Everything the signed-in person can see. Occurrences and updates are limited to
    /// recent days, which is all the app shows.
    func snapshot(occurrencesSince since: LocalDate) async throws -> Snapshot {
        try await run {
            async let pets: [Pet] = client.from("pets").select().order("created_at").execute().value
            async let relations: [PetRelation] = client.from("pet_relations").select().order("created_at").execute().value
            async let people: [Person] = client.from("people").select().execute().value
            async let tasks: [CareTask] = client.from("care_tasks").select().is("deleted_at", value: nil).execute().value
            async let occurrences: [TaskOccurrence] = client.from("task_occurrences").select()
                .gte("day", value: since.description).execute().value
            async let invites: [Invite] = client.rpc("my_invites").execute().value
            async let homes: [HomeAccess] = client.from("home_access").select().execute().value
            async let updates: [PetUpdate] = client.from("pet_updates").select()
                .gte("created_at", value: since.description).order("created_at").execute().value
            return try await Snapshot(pets: pets, relations: relations, people: people, tasks: tasks,
                                      occurrences: occurrences, invites: invites,
                                      homes: homes, updates: updates)
        }
    }

    /// Fires whenever a row the signed-in person can see changes in pets, their teams, routines
    /// or completions. Ends when the task reading it is cancelled.
    func changes() -> AsyncStream<Void> {
        AsyncStream { continuation in
            let channel = client.channel("changes-\(UUID().uuidString)")
            let stream = channel.postgresChange(AnyAction.self, schema: "public")
            let task = Task {
                do {
                    try await channel.subscribeWithError()
                } catch {
                    // The store follows again when the app next comes to the front.
                    continuation.finish()
                    return
                }
                for await _ in stream { continuation.yield() }
                continuation.finish()
            }
            continuation.onTermination = { [client] _ in
                task.cancel()
                Task { await client.removeChannel(channel) }
            }
        }
    }

    /// What the widget shows: your pets, their routines and today's completions. Lighter than
    /// `snapshot`, since a widget has little time and memory.
    func widgetSnapshot(occurrencesSince since: LocalDate) async throws -> (pets: [Pet], tasks: [CareTask], occurrences: [TaskOccurrence]) {
        try await run {
            async let pets: [Pet] = client.from("pets").select().order("created_at").execute().value
            async let tasks: [CareTask] = client.from("care_tasks").select().is("deleted_at", value: nil).execute().value
            async let occurrences: [TaskOccurrence] = client.from("task_occurrences").select()
                .gte("day", value: since.description).execute().value
            return try await (pets, tasks, occurrences)
        }
    }

    /// Whether a session is stored, without loading anything.
    var isSignedIn: Bool { client.auth.currentSession != nil }

    // MARK: Writes: you

    func updateProfile(name: String, photoPath: String?) async throws {
        try await call("update_profile", ["name": .string(name), "photo_path": .orNull(photoPath)])
    }

    func deleteAccount() async throws {
        try await call("delete_account", [:])
    }

    // MARK: Writes: pets

    struct NewTask {
        var kind: TaskKind
        var title: String
        var instructions: String
        var dueTime: TimeOfDay
        var amount = ""
        var timeSensitive = false
        var photoPaths: [String] = []
        var repeats: Repeats = .daily
        /// Weekly only: ISO day, 1 = Monday.
        var weekday: Int? = nil
        /// Once only: the day, in the pet's time zone.
        var onceOn: LocalDate? = nil

        /// The fields as the database functions take them; the schedule fields that don't apply are null.
        fileprivate var params: [String: AnyJSON] {
            ["kind": .string(kind.rawValue), "title": .string(title), "instructions": .string(instructions),
             "due_time": .string(dueTime.description), "amount": .string(amount),
             "time_sensitive": .bool(timeSensitive), "photo_paths": .array(photoPaths.map { .string($0) }),
             "repeats": .string(repeats.rawValue),
             "weekday": repeats == .weekly ? weekday.map { .integer($0) } ?? .null : .null,
             "once_on": repeats == .once ? .orNull(onceOn?.description) : .null]
        }
    }

    func createPet(_ pet: Pet, routine: [NewTask]) async throws -> PetID {
        var params = Self.petFields(pet)
        params["routine"] = .array(routine.map { .object($0.params) })
        let id: UUID = try await callReturning("create_pet", params)
        return PetID(id)
    }

    func updatePet(_ pet: Pet) async throws {
        var params = Self.petFields(pet)
        params["pet_id"] = .string(pet.id.description)
        params["photo_path"] = .orNull(pet.photoPath)
        try await call("update_pet", params)
    }

    func deletePet(_ pet: PetID) async throws {
        try await call("delete_pet", ["pet_id": .string(pet.description)])
    }

    private static func petFields(_ pet: Pet) -> [String: AnyJSON] {
        [
            "name": .string(pet.name),
            "species": .string(pet.species.rawValue),
            "breed": .string(pet.breed),
            "born_on": .string(pet.bornOn.description),
            "size": .string(pet.size.rawValue),
            "time_zone": .string(pet.timeZone),
            "must_not_eat": .array(pet.mustNotEat.map { .string($0) }),
            "medical": .string(pet.medical),
            "notes": .array(pet.notes.map { .object(["title": .string($0.title), "body": .string($0.body)]) }),
            "vet_clinic": .string(pet.vetClinic),
            "vet_phone": .string(pet.vetPhone),
            "vet_address": .string(pet.vetAddress),
            "color": .orNull(pet.color?.stored),
            "vet_permission": .orNull(pet.vetPermission?.stored),
            "contacts": .array(pet.contacts.map {
                .object(["name": .string($0.name), "relation": .string($0.relation), "phone": .string($0.phone)])
            }),
        ]
    }

    func setHome(_ home: HomeAccess) async throws {
        try await call("set_home_access", [
            "pet_id": .string(home.petID.description), "address": .string(home.address), "entry": .string(home.entry),
            "code": .string(home.code), "wifi_name": .string(home.wifiName),
            "wifi_password": .string(home.wifiPassword), "notes": .string(home.notes),
        ])
    }

    // MARK: Writes: care team

    func invite(to pet: PetID, phone: PhoneNumber, name: String, role: Role, terms: SitterTerms) async throws {
        try await call("invite", ["pet_id": .string(pet.description), "phone": .string(phone.e164),
                                  "name": .string(name), "role": .string(role.rawValue),
                                  "terms": role == .sitter ? Self.json(terms) : .object([:])])
    }

    func setTerms(_ terms: SitterTerms, of person: PersonID, on pet: PetID) async throws {
        try await call("set_sitter_terms", ["pet_id": .string(pet.description), "person_id": .string(person.description),
                                            "terms": Self.json(terms)])
    }

    private static func json(_ terms: SitterTerms) -> AnyJSON {
        .object([
            "starts_on": .orNull(terms.stay?.start.description), "ends_on": .orNull(terms.stay?.end.description),
            "can_edit_tasks": .bool(terms.canEditTasks), "sees_home": .bool(terms.seesHome),
            "notify_on_complete": .bool(terms.notifyOnComplete),
            "photo_frequency": .orNull(terms.photoFrequency.stored), "check_in_out": .bool(terms.checkInOut),
        ])
    }

    func acceptInvite(to pet: PetID) async throws {
        try await call("accept_invite", ["pet_id": .string(pet.description)])
    }

    func setRole(_ role: Role, of person: PersonID, on pet: PetID) async throws {
        try await call("set_role", ["pet_id": .string(pet.description), "person_id": .string(person.description),
                                    "role": .string(role.rawValue)])
    }

    func removeMember(_ person: PersonID, from pet: PetID) async throws {
        try await call("remove_member", ["pet_id": .string(pet.description), "person_id": .string(person.description)])
    }

    // MARK: Writes: routine

    func createTask(on pet: PetID, _ task: NewTask) async throws {
        try await call("create_task", task.params.merging(["pet_id": .string(pet.description)]) { $1 })
    }

    func updateTask(_ id: TaskID, _ task: NewTask) async throws {
        try await call("update_task", task.params.merging(["task_id": .string(id.description)]) { $1 })
    }

    func deleteTask(_ id: TaskID) async throws {
        try await call("delete_task", ["task_id": .string(id.description)])
    }

    // MARK: Writes: a task on a day

    func claim(_ occurrence: OccurrenceID) async throws {
        try await call("claim", Self.occurrenceParams(occurrence))
    }

    func release(_ occurrence: OccurrenceID) async throws {
        try await call("release", Self.occurrenceParams(occurrence))
    }

    func complete(_ occurrence: OccurrenceID) async throws {
        try await call("complete", Self.occurrenceParams(occurrence))
    }

    func setDetails(note: String, answer: String, photoPaths: [String], on occurrence: OccurrenceID) async throws {
        var params = Self.occurrenceParams(occurrence)
        params["note"] = .string(note)
        params["answer"] = .string(answer)
        params["photo_paths"] = .array(photoPaths.map { .string($0) })
        try await call("set_completion_details", params)
    }

    /// Changes when a task you completed was done (set_completion_time, migration 0006).
    func setCompletionTime(_ time: Date, on occurrence: OccurrenceID) async throws {
        var params = Self.occurrenceParams(occurrence)
        params["completed_at"] = .string(ISO8601DateFormatter().string(from: time))
        try await call("set_completion_time", params)
    }

    func resetCompletionTime(on occurrence: OccurrenceID) async throws {
        try await call("reset_completion_time", Self.occurrenceParams(occurrence))
    }

    func undoCompletion(_ occurrence: OccurrenceID) async throws {
        try await call("undo_completion", Self.occurrenceParams(occurrence))
    }

    private static func occurrenceParams(_ occurrence: OccurrenceID) -> [String: AnyJSON] {
        ["task_id": .string(occurrence.taskID.description), "day": .string(occurrence.day.description)]
    }

    // MARK: Writes: updates

    func postUpdate(_ update: PetUpdate) async throws {
        try await call("post_update", ["pet_id": .string(update.petID.description), "kind": .string(update.kind.rawValue),
                                       "text": .string(update.text), "mood": .string(update.mood),
                                       "photo_paths": .array(update.photoPaths.map { .string($0) })])
    }

    func deleteUpdate(_ id: UpdateID) async throws {
        try await call("delete_update", ["update_id": .string(id.description)])
    }

    func markNotificationsSeen(on pet: PetID) async throws {
        try await call("mark_notifications_seen", ["pet_id": .string(pet.description)])
    }

    // MARK: Photos

    /// Where a photo is kept, which decides who can see and add it: `pets` (the pet's own photo),
    /// `care` (photos on its tasks, completions and updates) and `people` (yours).
    enum PhotoFolder: String {
        case pets, care, people
    }

    /// A new path for a photo belonging to a pet or person.
    static func photoPath(in folder: PhotoFolder, of owner: UUID) -> String {
        "\(folder.rawValue)/\(owner.uuidString.lowercased())/\(UUID().uuidString.lowercased()).jpg"
    }

    func upload(_ jpeg: Data, to path: String) async throws {
        try await run { _ = try await photos.upload(path, data: jpeg, options: FileOptions(contentType: "image/jpeg")) }
    }

    func download(_ path: String) async throws -> Data {
        try await run { try await photos.download(path: path) }
    }

    /// Deletes photos that are no longer used. Best effort: a leftover file only costs storage.
    func removePhotos(_ paths: [String]) async {
        guard !paths.isEmpty else { return }
        _ = try? await photos.remove(paths: paths)
    }

    /// Deletes every photo of a pet or person. Do it before deleting them: afterwards nobody has
    /// permission to.
    func removeAllPhotos(in folder: PhotoFolder, of owner: UUID) async {
        let prefix = "\(folder.rawValue)/\(owner.uuidString.lowercased())"
        while let files = try? await photos.list(path: prefix, options: SearchOptions(limit: 100)), !files.isEmpty {
            let removed = try? await photos.remove(paths: files.map { "\(prefix)/\($0.name)" })
            guard let removed, !removed.isEmpty else { return }
        }
    }

    // MARK: Calls

    private func call(_ function: String, _ params: [String: AnyJSON]) async throws {
        try await run { _ = try await client.rpc(function, params: params).execute() }
    }

    private func callReturning<T: Decodable>(_ function: String, _ params: [String: AnyJSON]) async throws -> T {
        try await run { try await client.rpc(function, params: params).execute().value }
    }

    /// Runs a request and turns whatever it throws into a `BackendError`.
    private func run<T>(_ body: () async throws -> T) async throws -> T {
        do {
            return try await body()
        } catch let error as PostgrestError {
            throw BackendError(code: error.message)
        } catch let error as AuthError {
            throw BackendError(auth: error)
        } catch let error as URLError {
            throw BackendError(code: error.code == .cancelled ? "cancelled" : "offline")
        } catch is CancellationError {
            throw BackendError(code: "cancelled")
        } catch {
            throw BackendError(code: "unknown", detail: error.localizedDescription)
        }
    }
}

/// A pet the signed-in person has been invited to and not joined yet: enough for "Meet <pet>".
struct Invite: Decodable, Hashable, Identifiable {
    var petID: PetID
    var petName: String
    var species: Species
    var breed: String
    var photoPath: String?
    var color: PetColor?
    var role: Role
    /// The days a sitter is invited for; nil when there's no end.
    var startsOn: LocalDate?
    var endsOn: LocalDate?
    var invitedBy: PersonID?
    var invitedByName: String
    var invitedAt: Date

    var id: PetID { petID }
}

/// What went wrong, as the short code the database function raised (such as `last_owner`), with
/// a sentence to show for it.
struct BackendError: LocalizedError, Equatable {
    var code: String
    var detail: String?

    init(code: String, detail: String? = nil) {
        self.code = code
        self.detail = detail
    }

    init(auth error: AuthError) {
        let text = error.localizedDescription.lowercased()
        if text.contains("expired") || text.contains("invalid") && text.contains("token") {
            self.init(code: "wrong_code")
        } else if text.contains("already") && text.contains("registered") {
            self.init(code: "phone_taken")
        } else if text.contains("phone") && (text.contains("provider") || text.contains("disabled")) {
            self.init(code: "phone_sign_in_off")
        } else if text.contains("rate") || text.contains("seconds") {
            self.init(code: "too_many_codes")
        } else {
            self.init(code: "unknown", detail: error.localizedDescription)
        }
    }

    var errorDescription: String? {
        switch code {
        case "offline": "You're offline. Check your connection and try again."
        case "wrong_code": "That code didn't work. Check it, or send a new one."
        case "too_many_codes": "Too many codes sent. Wait a minute, then try again."
        case "phone_sign_in_off": "Phone sign-in isn't turned on for Marlow yet."
        case "not_signed_in": "You've been signed out. Sign in again."
        case "name_required": "Add a name first."
        case "title_required": "Every task needs a name."
        case "invalid_phone": "That doesn't look like a phone number."
        case "already_on_team": "They're already on this pet's care team."
        case "last_owner": "A pet always needs an owner. Make someone else an owner first, or delete the pet."
        case "not_an_owner": "Only owners can do that."
        case "phone_taken": "Someone else already uses that number."
        case "not_a_member", "pet_not_found": "You're no longer on this pet's care team."
        case "not_on_team": "They're no longer on this pet's care team."
        case "no_invite": "That invite was withdrawn."
        case "task_not_found", "task_deleted": "That task was removed from the routine."
        case "before_task_created": "That task wasn't in the routine yet on that day."
        case "future_day": "Tasks can't be completed ahead of time."
        case "not_scheduled": "That task isn't on the routine that day."
        case "invalid_repeats", "invalid_weekday", "invalid_once_on": "Pick when the task repeats."
        case "already_completed": "Someone already completed that."
        case "already_claimed": "Someone else is already on it."
        case "not_claimed": "Nobody is on that task anymore."
        case "not_completed": "That task isn't completed anymore."
        case "future_time": "That time hasn't happened yet."
        case "wrong_day": "Pick a time on the day the task was for."
        case "not_allowed": "Only the person who did it, or an owner, can change that."
        case "invalid_time_zone", "invalid_notes", "invalid_routine", "invalid_photo_path", "invalid_contacts":
            "Something about that didn't save. Try again."
        default: detail ?? "Something went wrong. Try again."
        }
    }
}

private extension AnyJSON {
    static func orNull(_ text: String?) -> AnyJSON {
        text.map { .string($0) } ?? .null
    }
}

private extension DatabaseEnum {
    /// The database's text for this value. Nil for one this build doesn't know, which leaves what's
    /// stored as it is.
    var stored: String? { self == .unknown ? nil : rawValue }
}

private extension String {
    /// Auth stores numbers without the leading "+".
    var trimmingPlus: String { hasPrefix("+") ? String(dropFirst()) : self }
}
