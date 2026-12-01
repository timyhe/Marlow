import Foundation
import PetCareDomain

/// The prototype's demo world: Brian owns Felix (a Goldendoodle) with co-owner Kayla, Andrew is
/// pet-sitting this week, and Maya has an open invite. Kayla owns Mochi (a tabby) and Brian is her
/// regular sitter. Dates are relative to `now`, so the demo always looks like it's happening this
/// week. Every record starts at revision 1, as if saved once.
public enum SampleData {
    public static let brian = UserID(uuidString: "5EED0000-0000-4000-8000-000000000001")!
    public static let andrew = UserID(uuidString: "5EED0000-0000-4000-8000-000000000002")!
    public static let kayla = UserID(uuidString: "5EED0000-0000-4000-8000-000000000003")!

    public static let felix = PetID(uuidString: "5EED0000-0000-4000-8000-0000000000F1")!
    public static let mochi = PetID(uuidString: "5EED0000-0000-4000-8000-0000000000F2")!

    /// The code in the demo invite link. Andrew already joined with it, so in the demo,
    /// "joining" with it means signing in as Andrew.
    public static let demoInviteCode = "FX7K2Q"

    public static func snapshot(now: Date = Date(), timeZone: TimeZone = .current) -> CareSnapshot {
        let today = LocalDate(now, in: timeZone)
        var snapshot = CareSnapshot(users: users.map(saved))
        add(felix(today: today, now: now, timeZone: timeZone), to: &snapshot)
        add(mochi(today: today, timeZone: timeZone), to: &snapshot)
        return snapshot
    }

    static let users: [UserProfile] = [
        UserProfile(id: brian, displayName: "Brian", phone: "(917) 555-0101",
                    avatar: .bundled("avatar-brian"), avatarColor: AvatarColor(rawValue: "orange")),
        UserProfile(id: andrew, displayName: "Andrew", avatar: .bundled("avatar-andrew"),
                    avatarColor: AvatarColor(rawValue: "purple")),
        UserProfile(id: kayla, displayName: "Kayla", phone: "(917) 555-0123",
                    avatar: .bundled("avatar-kayla"), avatarColor: AvatarColor(rawValue: "teal")),
    ]

    private struct Pet {
        var profile: PetProfile
        var notes: [InstructionNote] = []
        var contacts: [EmergencyContact] = []
        var team: [CareTeamMember]
        var invitations: [Invitation] = []
        var tasks: [CareTask]
        var occurrences: [TaskOccurrence]
        var updates: [PetUpdate] = []
    }

    private static func add(_ pet: Pet, to snapshot: inout CareSnapshot) {
        snapshot.pets.append(saved(pet.profile))
        snapshot.notes += pet.notes.enumerated().map { saved(sorted($0.element, $0.offset)) }
        snapshot.contacts += pet.contacts.enumerated().map { saved(sorted($0.element, $0.offset)) }
        snapshot.team += pet.team.map(saved)
        snapshot.invitations += pet.invitations.map(saved)
        snapshot.tasks += pet.tasks.map(saved)
        snapshot.occurrences += pet.occurrences
        snapshot.updates += pet.updates
    }

    private static func saved<T: Revisioned>(_ record: T) -> T {
        var record = record
        record.revision = 1
        return record
    }

    private static func sorted(_ note: InstructionNote, _ order: Int) -> InstructionNote {
        var note = note
        note.sortOrder = order
        return note
    }

    private static func sorted(_ contact: EmergencyContact, _ order: Int) -> EmergencyContact {
        var contact = contact
        contact.sortOrder = order
        return contact
    }

    /// Puts tasks in time order (keeping ties as listed) and numbers the routine.
    private static func routine(_ tasks: [CareTask]) -> [CareTask] {
        let midnight = TimeOfDay(hour: 0, minute: 0)
        return tasks.enumerated()
            .sorted { ($0.element.firstTime ?? midnight, $0.offset) < ($1.element.firstTime ?? midnight, $1.offset) }
            .enumerated()
            .map { index, pair in
                var task = pair.element
                task.routineOrder = index
                return task
            }
    }

    private static func daily(_ hour: Int, _ minute: Int = 0) -> [TaskSchedule] {
        [.weekly(at: TimeOfDay(hour: hour, minute: minute))]
    }

    /// Every slot of `task` on `day`, with a completion from `complete`.
    private static func done(_ task: CareTask, on day: LocalDate, in timeZone: TimeZone,
                             _ complete: (Date) -> TaskOccurrence.Completion) -> [TaskOccurrence] {
        task.occurrences(on: day, in: timeZone, recorded: []).map { slot in
            var slot = slot
            slot.completion = complete(slot.due)
            return slot
        }
    }

    // MARK: Felix

    private static func felix(today: LocalDate, now: Date, timeZone: TimeZone) -> Pet {
        let pet = felix
        let brianM = CareTeamMember(petID: pet, userID: brian, terms: MembershipTerms(role: .admin), joinedAt: now)
        let kaylaM = CareTeamMember(
            petID: pet, userID: kayla,
            terms: MembershipTerms(role: .coOwner, notifications: .init(completionAlerts: true, photoFrequency: .none),
                                   grants: [.editTasks, .seeHomeDetails]),
            joinedAt: now)
        let andrewM = CareTeamMember(
            petID: pet, userID: andrew,
            terms: .petSitter(AccessWindow(start: today.adding(days: -1), end: today.adding(days: 3), earlyAccessDays: 3),
                              notifications: .init(completionAlerts: true, photoFrequency: .daily)),
            joinedAt: now)
        let andrewInvite = Invitation(petID: pet, code: demoInviteCode, name: "Andrew",
                                      avatarColor: AvatarColor(rawValue: "purple"), terms: andrewM.terms,
                                      invitedBy: brianM.id, createdAt: now, acceptedBy: andrew)
        let mayaInvite = Invitation(petID: pet, code: "MY4P9R", name: "Maya", avatarColor: AvatarColor(rawValue: "pink"),
                                    terms: MembershipTerms(role: .regularSitter, notifications: .init(photoFrequency: .everyVisit)),
                                    invitedBy: brianM.id, createdAt: now)

        let tasks = routine([
            CareTask(petID: pet, kind: .medication, title: "Joint supplement", amount: TaskAmount(parsing: "1 chew"),
                     instructions: "Give with breakfast. He'll take it right from your hand — chews are in the jar next to the coffee maker.",
                     schedules: daily(8, 15), isStrict: true),
            CareTask(petID: pet, kind: .food, title: "Breakfast", amount: TaskAmount(parsing: "1 cup kibble"),
                     instructions: "Kibble is in the bin under the sink, scoop inside. Once a day only — he will beg. Stay strong!",
                     schedules: daily(8, 15), isStrict: true),
            CareTask(petID: pet, kind: .water, title: "Last water", amount: TaskAmount(parsing: "Fill bowl"),
                     instructions: "Top up his bowl, then pick it up at 8 PM. No water after 8 so he sleeps through the night.",
                     schedules: daily(19, 45), isStrict: true),
            CareTask(petID: pet, kind: .bathroom, title: "Morning potty",
                     instructions: "Quick trip out front. He likes the tree by the hydrant.", schedules: daily(8)),
            CareTask(petID: pet, kind: .walk, title: "Walk", amount: TaskAmount(parsing: "30 min"),
                     instructions: "Harness + leash are on the hook by the door. Pulls a little at first, then settles. Friendly with people, a bit shy with big dogs.",
                     schedules: daily(12)),
            CareTask(petID: pet, kind: .play, title: "Park & social time", amount: TaskAmount(parsing: "30 min"),
                     instructions: "The dog run at Gantry Plaza is his favorite. Recall is good — say \"Felix, come!\" and show a treat.",
                     schedules: daily(15, 30)),
            CareTask(petID: pet, kind: .bathroom, title: "Afternoon potty", schedules: daily(17)),
            CareTask(petID: pet, kind: .treat, title: "Treats", amount: TaskAmount(parsing: "1–2 biscuits"),
                     instructions: "A couple of treats a day are fine. Biscuits are in the top kitchen drawer.",
                     schedules: daily(18)),
            CareTask(petID: pet, kind: .bathroom, title: "Bedtime potty", schedules: daily(20)),
        ])

        // The last three days are done, mostly by Andrew; today is done up to 20 minutes ago.
        var occurrences: [TaskOccurrence] = []
        for (index, task) in tasks.enumerated() {
            for daysAgo in 1...3 {
                occurrences += done(task, on: today.adding(days: -daysAgo), in: timeZone) { due in
                    var completion = TaskOccurrence.Completion(
                        by: daysAgo == 3 ? brianM.id : andrewM.id,
                        at: due.addingTimeInterval(minutes(jitter(index, daysAgo, upTo: 14))),
                        quickAnswer: task.kind.quickAnswers.first)
                    if task.kind == .play && daysAgo == 1 {
                        completion.photo = .sample(1)
                        completion.note = "Played fetch for ages, then napped in the sun."
                    }
                    return completion
                }
            }
            occurrences += done(task, on: today, in: timeZone) { due in
                TaskOccurrence.Completion(by: andrewM.id, at: due.addingTimeInterval(minutes(jitter(index, 0, upTo: 10))),
                                          quickAnswer: task.kind.quickAnswers.first)
            }
            .filter { $0.due.addingTimeInterval(minutes(20)) < now }
        }

        let yesterday = today.adding(days: -1), twoDaysAgo = today.adding(days: -2)
        let updates = [
            PetUpdate(petID: pet, at: TimeOfDay(hour: 16, minute: 10).on(yesterday, in: timeZone), by: andrewM.id,
                      text: "Felix made a new best friend at the dog run!", mood: .playful,
                      photos: [.sample(0), .sample(1)]),
            PetUpdate(petID: pet, at: TimeOfDay(hour: 21, minute: 30).on(yesterday, in: timeZone), by: andrewM.id,
                      text: "Out like a light.", mood: .sleepy, photos: [.sample(2)]),
            PetUpdate(petID: pet, at: TimeOfDay(hour: 9, minute: 5).on(twoDaysAgo, in: timeZone), by: andrewM.id,
                      text: "Settled in great! Ate all his breakfast.", mood: .happy, photos: [.sample(3)]),
        ]

        let profile = PetProfile(
            id: pet, name: "Felix", species: .dog, breed: "Goldendoodle",
            birthMonth: BirthMonth(age: 8, on: now, in: timeZone), size: .medium,
            timeZoneID: timeZone.identifier, photo: .bundled("pet-felix"),
            avatarColor: AvatarColor(rawValue: "orange"),
            mustNotEat: ["Chocolate", "Grapes & raisins", "Cooked bones", "Onions & garlic"],
            medical: "Mild arthritis in his back legs — joint supplement every morning. No allergies.",
            vet: VetInfo(clinic: "LIC Animal Hospital", phone: "(718) 555-0142",
                         address: "10-40 Jackson Ave, Long Island City", permission: .anytime),
            home: HomeAccess(address: "27-14 Jackson Ave, Apt 5C\nLong Island City, NY",
                             entry: "Key is in the lockbox on the front gate",
                             notes: "Spare key with the doorman — ask for Luis.")
        )
        return Pet(
            profile: profile,
            notes: [
                InstructionNote(petID: pet, topic: .personality, title: "Personality",
                                body: "Easy-going and loves everyone. A little shy around big dogs at first."),
                InstructionNote(petID: pet, topic: .bedtime, title: "Bedtime",
                                body: "Sleeps in his bed in the living room. Lights out around 10 PM."),
                InstructionNote(petID: pet, topic: .walks, title: "Leash & walks",
                                body: "Harness on the hook by the door. Keep him leashed except in the dog run."),
            ],
            contacts: [
                EmergencyContact(petID: pet, name: "Brian", relation: "Owner", phone: "(917) 555-0101"),
                EmergencyContact(petID: pet, name: "Kayla", relation: "Co-owner", phone: "(917) 555-0123"),
            ],
            team: [brianM, kaylaM, andrewM],
            invitations: [andrewInvite, mayaInvite],
            tasks: tasks, occurrences: occurrences, updates: updates)
    }

    // MARK: Mochi

    private static func mochi(today: LocalDate, timeZone: TimeZone) -> Pet {
        let pet = mochi
        let kaylaM = CareTeamMember(petID: pet, userID: kayla, terms: MembershipTerms(role: .admin))
        let brianM = CareTeamMember(petID: pet, userID: brian,
                                    terms: MembershipTerms(role: .regularSitter, notifications: .init(photoFrequency: .everyVisit)))

        let tasks = routine([
            CareTask(petID: pet, kind: .litter, title: "Scoop litter",
                     instructions: "Litter box is in the bathroom. Bags and scoop are on the shelf above.",
                     schedules: daily(9), isStrict: true),
            CareTask(petID: pet, kind: .water, title: "Clean water bowl", amount: TaskAmount(parsing: "Rinse & refill"),
                     instructions: "Rinse the fountain bowl and refill with filtered water from the fridge.",
                     schedules: daily(9)),
            CareTask(petID: pet, kind: .play, title: "Play time", amount: TaskAmount(parsing: "15 min"),
                     instructions: "She loves the feather wand (in the basket by the couch). The automatic feeder handles meals.",
                     schedules: daily(19)),
        ])
        let occurrences = tasks.flatMap { task in
            done(task, on: today.adding(days: -1), in: timeZone) { TaskOccurrence.Completion(by: brianM.id, at: $0) }
        }

        let profile = PetProfile(
            id: pet, name: "Mochi", species: .cat, breed: "Tabby",
            birthMonth: BirthMonth(age: 4, on: today.start(in: timeZone), in: timeZone), size: .small,
            timeZoneID: timeZone.identifier, avatarColor: AvatarColor(rawValue: "teal"),
            mustNotEat: ["Lilies (toxic!)", "Milk"],
            vet: VetInfo(clinic: "LIC Animal Hospital", phone: "(718) 555-0142", permission: .callFirst),
            home: HomeAccess(address: "27-14 Jackson Ave, Apt 5C\nLong Island City, NY",
                             entry: "Lockbox on the front gate")
        )
        return Pet(
            profile: profile,
            notes: [InstructionNote(petID: pet, topic: .feeding, title: "Feeding",
                                    body: "Automatic feeder dispenses at 7 AM and 6 PM. Just make sure it isn't jammed.")],
            contacts: [EmergencyContact(petID: pet, name: "Kayla", relation: "Owner", phone: "(917) 555-0123")],
            team: [kaylaM, brianM], tasks: tasks, occurrences: occurrences)
    }

    // MARK: Helpers

    private static func minutes(_ count: Int) -> TimeInterval { TimeInterval(count * 60) }

    /// A stable stand-in for "a few minutes late", so the demo looks lived-in but reproducible.
    private static func jitter(_ index: Int, _ day: Int, upTo limit: Int) -> Int {
        (index * 7 + day * 5 + 3) % (limit + 1)
    }
}
