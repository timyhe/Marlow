#if DEBUG
import Foundation
import PetCareCore

/// Felix and Mochi, the sample pets from before the backend. Added from the debug panel to the
/// signed-in account and saved to Supabase like any pet you create: details, routines with amounts,
/// color, vet permission, contacts and Getting in.
extension AppStore {
    private struct SampleTask {
        var kind: TaskKind
        var title: String
        var hour: Int
        var minute: Int
        var amount = ""
        var instructions = ""
        var isTimeSensitive = false
    }

    private struct SamplePet {
        var pet: Pet
        var tasks: [SampleTask]
        var color: PetColor
        var vetPermission: VetPermission
        var contacts: [PetContact]
        /// Added to the shared Getting in details, for this pet only.
        var homeNotes: String
    }

    /// The Getting in details both sample pets share.
    private static let sampleHome = HomeAccess(petID: PetID(), address: "27-14 Jackson Ave, Apt 5C\nLong Island City, NY",
                                               entry: "Lockbox on the front gate", code: "4821",
                                               wifiName: "FelixFanClub", wifiPassword: "goodboy2024")

    /// Whether both sample pets are on your account. Matched by name and breed, so your own pet
    /// called Felix doesn't count as the sample one.
    var hasSamplePets: Bool {
        [Self.felix, Self.mochi].allSatisfy { sample in
            pets.contains { $0.name == sample.pet.name && $0.breed == sample.pet.breed }
        }
    }

    /// Adds Felix and Mochi to your account, skipping one that's already there.
    func addSamplePets() async throws {
        for sample in [Self.felix, Self.mochi]
        where !pets.contains(where: { $0.name == sample.pet.name && $0.breed == sample.pet.breed }) {
            var pet = sample.pet
            pet.color = sample.color
            pet.vetPermission = sample.vetPermission
            pet.contacts = sample.contacts
            let id = try await createPet(pet, routine: sample.tasks.map {
                Backend.NewTask(kind: $0.kind, title: $0.title, instructions: $0.instructions,
                                dueTime: TimeOfDay(hour: $0.hour, minute: $0.minute), amount: $0.amount,
                                timeSensitive: $0.isTimeSensitive)
            }, photo: nil)
            var home = homes[id] ?? Self.sampleHome
            home.petID = id
            if home.address.isEmpty {
                for field in HomeAccess.fields { home[keyPath: field] = Self.sampleHome[keyPath: field] }
            }
            if !sample.homeNotes.isEmpty { home.notes = sample.homeNotes }
            await saveHome(home)
        }
    }

    private static func samplePet(name: String, species: Species, breed: String, age: Int, size: PetSize,
                                  notes: [PetNote], mustNotEat: [String], medical: String,
                                  vetClinic: String, vetPhone: String, vetAddress: String) -> Pet {
        Pet(id: PetID(), name: name, species: species, breed: breed, bornOn: Pet.bornOn(yearsAgo: age),
            size: size, timeZone: TimeZone.current.identifier, photoPath: nil, mustNotEat: mustNotEat,
            medical: medical, notes: notes, vetClinic: vetClinic, vetPhone: vetPhone,
            vetAddress: vetAddress, createdAt: Date())
    }

    private static var felix: SamplePet {
        SamplePet(
            pet: samplePet(
                name: "Felix", species: .dog, breed: "Goldendoodle", age: 8, size: .medium,
                notes: [
                    PetNote(title: "Personality", body: "Easy-going and loves everyone. A little shy around big dogs at first."),
                    PetNote(title: "Bedtime", body: "Sleeps in his bed in the living room. Lights out around 10 PM."),
                    PetNote(title: "Leash & walks", body: "Harness on the hook by the door. Keep him leashed except in the dog run."),
                ],
                mustNotEat: ["Chocolate", "Grapes & raisins", "Cooked bones", "Onions & garlic"],
                medical: "Mild arthritis in his back legs — joint supplement every morning. No allergies.",
                vetClinic: "LIC Animal Hospital", vetPhone: "(718) 555-0142",
                vetAddress: "10-40 Jackson Ave, Long Island City"),
            tasks: [
                SampleTask(kind: .bathroom, title: "Morning potty", hour: 8, minute: 0,
                           instructions: "Quick trip out front. He likes the tree by the hydrant."),
                SampleTask(kind: .medication, title: "Joint supplement", hour: 8, minute: 15, amount: "1 chew",
                           instructions: "Give with breakfast. He'll take it right from your hand — chews are in the jar next to the coffee maker.",
                           isTimeSensitive: true),
                SampleTask(kind: .food, title: "Breakfast", hour: 8, minute: 15, amount: "1 cup kibble",
                           instructions: "Kibble is in the bin under the sink, scoop inside. Once a day only — he will beg. Stay strong!",
                           isTimeSensitive: true),
                SampleTask(kind: .walk, title: "Walk", hour: 12, minute: 0, amount: "30 min",
                           instructions: "Harness + leash are on the hook by the door. Pulls a little at first, then settles. Friendly with people, a bit shy with big dogs."),
                SampleTask(kind: .play, title: "Park & social time", hour: 15, minute: 30, amount: "30 min",
                           instructions: "The dog run at Gantry Plaza is his favorite. Recall is good — say \"Felix, come!\" and show a treat."),
                SampleTask(kind: .bathroom, title: "Afternoon potty", hour: 17, minute: 0),
                SampleTask(kind: .treat, title: "Treats", hour: 18, minute: 0, amount: "1–2 biscuits",
                           instructions: "A couple of treats a day are fine. Biscuits are in the top kitchen drawer."),
                SampleTask(kind: .water, title: "Last water", hour: 19, minute: 45, amount: "Fill bowl",
                           instructions: "Top up his bowl, then pick it up at 8 PM. No water after 8 so he sleeps through the night.",
                           isTimeSensitive: true),
                SampleTask(kind: .bathroom, title: "Bedtime potty", hour: 20, minute: 0),
            ],
            color: .orange,
            vetPermission: .anytime,
            contacts: [PetContact(name: "Luis", relation: "Doorman", phone: "(917) 555-0188")],
            homeNotes: "Spare key with the doorman — ask for Luis.")
    }

    private static var mochi: SamplePet {
        SamplePet(
            pet: samplePet(
                name: "Mochi", species: .cat, breed: "Tabby", age: 4, size: .small,
                notes: [PetNote(title: "Feeding", body: "Automatic feeder dispenses at 7 AM and 6 PM. Just make sure it isn't jammed.")],
                mustNotEat: ["Lilies (toxic!)", "Milk"], medical: "",
                vetClinic: "LIC Animal Hospital", vetPhone: "(718) 555-0142", vetAddress: ""),
            tasks: [
                SampleTask(kind: .litter, title: "Scoop litter", hour: 9, minute: 0,
                           instructions: "Litter box is in the bathroom. Bags and scoop are on the shelf above.",
                           isTimeSensitive: true),
                SampleTask(kind: .water, title: "Clean water bowl", hour: 9, minute: 0, amount: "Rinse & refill",
                           instructions: "Rinse the fountain bowl and refill with filtered water from the fridge."),
                SampleTask(kind: .play, title: "Play time", hour: 19, minute: 0, amount: "15 min",
                           instructions: "She loves the feather wand (in the basket by the couch). The automatic feeder handles meals."),
            ],
            color: .teal,
            vetPermission: .callFirst,
            contacts: [],
            homeNotes: "")
    }
}
#endif
