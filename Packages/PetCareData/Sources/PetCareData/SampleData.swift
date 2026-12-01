import Foundation
import PetCareDomain

/// The prototype's demo world: Brian owns Felix (a Goldendoodle) with co-owner Kayla, and has
/// Andrew pet-sitting this week; Kayla owns Mochi (a tabby) and Brian is her regular sitter.
/// Dates are relative to `now`, so the demo always looks like it's happening this week.
public enum SampleData {
    public static let brian = UserID(uuidString: "5EED0000-0000-4000-8000-000000000001")!
    public static let andrew = UserID(uuidString: "5EED0000-0000-4000-8000-000000000002")!
    public static let kayla = UserID(uuidString: "5EED0000-0000-4000-8000-000000000003")!

    public static let felix = PetID(uuidString: "5EED0000-0000-4000-8000-0000000000F1")!
    public static let mochi = PetID(uuidString: "5EED0000-0000-4000-8000-0000000000F2")!

    /// The invite code in the demo link, which joins Andrew to Felix.
    public static let demoInviteCode = "FX7K2Q"

    public static func snapshot(now: Date = Date(), timeZone: TimeZone = .current) -> CareSnapshot {
        let today = LocalDate(now, in: timeZone)
        var snapshot = CareSnapshot(users: users)
        add(felix(today: today, now: now, timeZone: timeZone), to: &snapshot)
        add(mochi(today: today, timeZone: timeZone), to: &snapshot)
        return snapshot
    }

    static let users: [UserProfile] = [
        UserProfile(id: brian, displayName: "Brian", phone: "(917) 555-0101",
                    avatar: .asset("avatar-brian"), avatarColor: AvatarColor(rawValue: "orange")),
        UserProfile(id: andrew, displayName: "Andrew", avatar: .asset("avatar-andrew"),
                    avatarColor: AvatarColor(rawValue: "purple")),
        UserProfile(id: kayla, displayName: "Kayla", phone: "(917) 555-0123",
                    avatar: .asset("avatar-kayla"), avatarColor: AvatarColor(rawValue: "teal")),
    ]

    private struct Pet {
        var profile: PetProfile
        var team: [CareTeamMember]
        var tasks: [CareTask]
        var occurrences: [TaskOccurrence]
        var updates: [PetUpdate]
    }

    private static func add(_ pet: Pet, to snapshot: inout CareSnapshot) {
        snapshot.pets.append(pet.profile)
        snapshot.team += pet.team
        snapshot.tasks += pet.tasks
        snapshot.occurrences += pet.occurrences
        snapshot.updates += pet.updates
    }

    /// Puts tasks in time order (keeping ties as listed) and numbers the routine.
    private static func routine(_ tasks: [CareTask]) -> [CareTask] {
        tasks.enumerated()
            .sorted { ($0.element.schedule.times.first ?? TimeOfDay(hour: 0, minute: 0), $0.offset)
                    < ($1.element.schedule.times.first ?? TimeOfDay(hour: 0, minute: 0), $1.offset) }
            .enumerated()
            .map { index, pair in
                var task = pair.element
                task.routineOrder = index
                return task
            }
    }

    private static func at(_ hour: Int, _ minute: Int = 0) -> TaskSchedule {
        .daily(at: TimeOfDay(hour: hour, minute: minute))
    }

    // MARK: Felix

    private static func felix(today: LocalDate, now: Date, timeZone: TimeZone) -> Pet {
        let pet = felix
        let brianM = CareTeamMember(petID: pet, userID: brian, name: "Brian", avatar: .asset("avatar-brian"),
                                    avatarColor: AvatarColor(rawValue: "orange"), role: .admin)
        let kaylaM = CareTeamMember(petID: pet, userID: kayla, name: "Kayla", avatar: .asset("avatar-kayla"),
                                    avatarColor: AvatarColor(rawValue: "teal"), role: .coOwner,
                                    notifications: .init(completionAlerts: true, photoFrequency: .none),
                                    canEditTasks: true)
        let andrewM = CareTeamMember(petID: pet, userID: andrew, name: "Andrew", avatar: .asset("avatar-andrew"),
                                     avatarColor: AvatarColor(rawValue: "purple"), role: .petSitter,
                                     accessStart: today.adding(days: -1), accessEnd: today.adding(days: 3),
                                     earlyAccessDays: 3,
                                     notifications: .init(completionAlerts: true, photoFrequency: .daily),
                                     inviteCode: demoInviteCode)
        let mayaM = CareTeamMember(petID: pet, name: "Maya", avatarColor: AvatarColor(rawValue: "pink"),
                                   role: .regularSitter, status: .invited,
                                   notifications: .init(photoFrequency: .everyVisit), inviteCode: "MY4P9R")

        let tasks = routine([
            CareTask(petID: pet, kind: .medication, title: "Joint supplement", amount: TaskAmount(parsing: "1 chew"),
                     instructions: "Give with breakfast. He'll take it right from your hand — chews are in the jar next to the coffee maker.",
                     schedule: at(8, 15), isStrict: true),
            CareTask(petID: pet, kind: .food, title: "Breakfast", amount: TaskAmount(parsing: "1 cup kibble"),
                     instructions: "Kibble is in the bin under the sink, scoop inside. Once a day only — he will beg. Stay strong!",
                     schedule: at(8, 15), isStrict: true),
            CareTask(petID: pet, kind: .water, title: "Last water", amount: TaskAmount(parsing: "Fill bowl"),
                     instructions: "Top up his bowl, then pick it up at 8 PM. No water after 8 so he sleeps through the night.",
                     schedule: at(19, 45), isStrict: true),
            CareTask(petID: pet, kind: .bathroom, title: "Morning potty",
                     instructions: "Quick trip out front. He likes the tree by the hydrant.", schedule: at(8)),
            CareTask(petID: pet, kind: .walk, title: "Walk", amount: TaskAmount(parsing: "30 min"),
                     instructions: "Harness + leash are on the hook by the door. Pulls a little at first, then settles. Friendly with people, a bit shy with big dogs.",
                     schedule: at(12)),
            CareTask(petID: pet, kind: .play, title: "Park & social time", amount: TaskAmount(parsing: "30 min"),
                     instructions: "The dog run at Gantry Plaza is his favorite. Recall is good — say \"Felix, come!\" and show a treat.",
                     schedule: at(15, 30)),
            CareTask(petID: pet, kind: .bathroom, title: "Afternoon potty", schedule: at(17)),
            CareTask(petID: pet, kind: .treat, title: "Treats", amount: TaskAmount(parsing: "1–2 biscuits"),
                     instructions: "A couple of treats a day are fine. Biscuits are in the top kitchen drawer.",
                     schedule: at(18)),
            CareTask(petID: pet, kind: .bathroom, title: "Bedtime potty", schedule: at(20)),
        ])

        // The last three days are done, mostly by Andrew; today is done up to 20 minutes ago.
        var occurrences: [TaskOccurrence] = []
        for (index, task) in tasks.enumerated() {
            for daysAgo in 1...3 {
                for due in task.schedule.dueTimes(on: today.adding(days: -daysAgo), in: timeZone) {
                    var completion = TaskOccurrence.Completion(
                        by: daysAgo == 3 ? brianM.id : andrewM.id,
                        at: due.addingTimeInterval(minutes(jitter(index, daysAgo, upTo: 14))),
                        quickAnswer: task.kind.quickOptions.first)
                    if task.kind == .play && daysAgo == 1 {
                        completion.photo = .sample(1)
                        completion.note = "Played fetch for ages, then napped in the sun."
                    }
                    occurrences.append(TaskOccurrence(taskID: task.id, due: due, completion: completion))
                }
            }
            for due in task.schedule.dueTimes(on: today, in: timeZone) where due.addingTimeInterval(minutes(20)) < now {
                occurrences.append(TaskOccurrence(taskID: task.id, due: due, completion: .init(
                    by: andrewM.id, at: due.addingTimeInterval(minutes(jitter(index, 0, upTo: 10))),
                    quickAnswer: task.kind.quickOptions.first)))
            }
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
            timeZoneID: timeZone.identifier, photo: .asset("pet-felix"),
            avatarColor: AvatarColor(rawValue: "orange"),
            mustNotEat: ["Chocolate", "Grapes & raisins", "Cooked bones", "Onions & garlic"],
            medical: "Mild arthritis in his back legs — joint supplement every morning. No allergies.",
            notes: [
                InstructionNote(topic: .personality, title: "Personality",
                                body: "Easy-going and loves everyone. A little shy around big dogs at first."),
                InstructionNote(topic: .bedtime, title: "Bedtime",
                                body: "Sleeps in his bed in the living room. Lights out around 10 PM."),
                InstructionNote(topic: .walks, title: "Leash & walks",
                                body: "Harness on the hook by the door. Keep him leashed except in the dog run."),
            ],
            contacts: [
                EmergencyContact(name: "Brian", relation: "Owner", phone: "(917) 555-0101"),
                EmergencyContact(name: "Kayla", relation: "Co-owner", phone: "(917) 555-0123"),
            ],
            vet: VetInfo(clinic: "LIC Animal Hospital", phone: "(718) 555-0142",
                         address: "10-40 Jackson Ave, Long Island City", permission: .anytime),
            home: HomeAccess(address: "27-14 Jackson Ave, Apt 5C\nLong Island City, NY",
                             entry: "Key is in the lockbox on the front gate",
                             notes: "Spare key with the doorman — ask for Luis.")
        )
        return Pet(profile: profile, team: [brianM, kaylaM, andrewM, mayaM], tasks: tasks,
                   occurrences: occurrences, updates: updates)
    }

    // MARK: Mochi

    private static func mochi(today: LocalDate, timeZone: TimeZone) -> Pet {
        let pet = mochi
        let kaylaM = CareTeamMember(petID: pet, userID: kayla, name: "Kayla", avatar: .asset("avatar-kayla"),
                                    avatarColor: AvatarColor(rawValue: "teal"), role: .admin)
        let brianM = CareTeamMember(petID: pet, userID: brian, name: "Brian", avatar: .asset("avatar-brian"),
                                    avatarColor: AvatarColor(rawValue: "orange"), role: .regularSitter,
                                    notifications: .init(photoFrequency: .everyVisit))

        let tasks = routine([
            CareTask(petID: pet, kind: .litter, title: "Scoop litter",
                     instructions: "Litter box is in the bathroom. Bags and scoop are on the shelf above.",
                     schedule: at(9), isStrict: true),
            CareTask(petID: pet, kind: .water, title: "Clean water bowl", amount: TaskAmount(parsing: "Rinse & refill"),
                     instructions: "Rinse the fountain bowl and refill with filtered water from the fridge.",
                     schedule: at(9)),
            CareTask(petID: pet, kind: .play, title: "Play time", amount: TaskAmount(parsing: "15 min"),
                     instructions: "She loves the feather wand (in the basket by the couch). The automatic feeder handles meals.",
                     schedule: at(19)),
        ])
        let occurrences: [TaskOccurrence] = tasks.flatMap { task in
            task.schedule.dueTimes(on: today.adding(days: -1), in: timeZone).map {
                TaskOccurrence(taskID: task.id, due: $0, completion: .init(by: brianM.id, at: $0))
            }
        }

        let profile = PetProfile(
            id: pet, name: "Mochi", species: .cat, breed: "Tabby",
            birthMonth: BirthMonth(age: 4, on: today.start(in: timeZone), in: timeZone), size: .small,
            timeZoneID: timeZone.identifier, avatarColor: AvatarColor(rawValue: "teal"),
            mustNotEat: ["Lilies (toxic!)", "Milk"],
            notes: [InstructionNote(topic: .feeding, title: "Feeding",
                                    body: "Automatic feeder dispenses at 7 AM and 6 PM. Just make sure it isn't jammed.")],
            contacts: [EmergencyContact(name: "Kayla", relation: "Owner", phone: "(917) 555-0123")],
            vet: VetInfo(clinic: "LIC Animal Hospital", phone: "(718) 555-0142", permission: .callFirst),
            home: HomeAccess(address: "27-14 Jackson Ave, Apt 5C\nLong Island City, NY",
                             entry: "Lockbox on the front gate")
        )
        return Pet(profile: profile, team: [kaylaM, brianM], tasks: tasks, occurrences: occurrences, updates: [])
    }

    // MARK: Helpers

    private static func minutes(_ count: Int) -> TimeInterval { TimeInterval(count * 60) }

    /// A stable stand-in for "a few minutes late", so the demo looks lived-in but reproducible.
    private static func jitter(_ index: Int, _ day: Int, upTo limit: Int) -> Int {
        (index * 7 + day * 5 + 3) % (limit + 1)
    }
}
