import Foundation
import Testing
@testable import PetCareCore

// Each fixture is a row as PostgREST returns it, with the column names from
// supabase/migrations and the database's own text formats.

let ownerID = PersonID(uuidString: "0b7f3c1e-2d4a-4e5f-8a9b-1c2d3e4f5a01")!
let sitterID = PersonID(uuidString: "0b7f3c1e-2d4a-4e5f-8a9b-1c2d3e4f5a02")!
let felixID = PetID(uuidString: "5e1a7b2c-3d4e-4f60-9a1b-2c3d4e5f6a01")!
let breakfastID = TaskID(uuidString: "9c2b8a7d-6e5f-4a3b-8c1d-0e9f8a7b6c01")!

let personRow = #"""
{"id":"0b7f3c1e-2d4a-4e5f-8a9b-1c2d3e4f5a02","phone":"+19175550102","name":"Andrew",
 "photo_path":"people/0b7f3c1e/avatar.jpg","created_at":"2026-11-30T17:03:12.345678+00:00","deleted_at":null}
"""#

let deletedPersonRow = #"""
{"id":"0b7f3c1e-2d4a-4e5f-8a9b-1c2d3e4f5a03","phone":null,"name":"","photo_path":null,
 "created_at":"2026-10-01T09:00:00+00:00","deleted_at":"2026-11-29T21:15:42.5+00:00"}
"""#

let petRow = #"""
{"id":"5e1a7b2c-3d4e-4f60-9a1b-2c3d4e5f6a01","name":"Felix","species":"cat","breed":"Tabby",
 "born_on":"2018-03-01","size":"extra_large","time_zone":"America/New_York",
 "photo_path":"pets/5e1a7b2c/photo.jpg","must_not_eat":["Onions","Grapes"],
 "medical":"Thyroid pill with breakfast",
 "notes":[{"title":"Feeding","body":"Half a can, mixed with water"},{"title":"Hiding spots","body":"Under the bed"}],
 "vet_clinic":"Example Vet Clinic","vet_phone":"(917) 555-0199","vet_address":"1 Example St",
 "created_at":"2026-11-30T17:03:12.345678+00:00","color":"teal","vet_permission":"call_first",
 "contacts":[{"name":"Ann","relation":"Neighbor","phone":"(917) 555-0111"}]}
"""#

let relationRow = #"""
{"pet_id":"5e1a7b2c-3d4e-4f60-9a1b-2c3d4e5f6a01","person_id":"0b7f3c1e-2d4a-4e5f-8a9b-1c2d3e4f5a02",
 "role":"sitter","invited_by":"0b7f3c1e-2d4a-4e5f-8a9b-1c2d3e4f5a01",
 "joined_at":"2026-11-30T18:00:00.000001+00:00","created_at":"2026-11-30T17:03:12.345678+00:00",
 "starts_on":"2026-12-05","ends_on":"2026-12-08","can_edit_tasks":true,"sees_home":false,
 "notify_on_complete":false,"photo_frequency":"every_visit","check_in_out":true,
 "notifications_seen_at":"2026-11-30T18:00:00.000001+00:00"}
"""#

let taskRow = #"""
{"id":"9c2b8a7d-6e5f-4a3b-8c1d-0e9f8a7b6c01","pet_id":"5e1a7b2c-3d4e-4f60-9a1b-2c3d4e5f6a01",
 "kind":"food","title":"Breakfast","instructions":"Half a can","due_time":"08:15:00",
 "created_at":"2026-11-30T17:03:12.345678+00:00","deleted_at":null,
 "amount":"1 cup","time_sensitive":true,"photo_paths":["care/5e1a7b2c/bowl.jpg"],
 "repeats":"weekly","weekday":3,"once_on":null}
"""#

let deletedTaskRow = #"""
{"id":"9c2b8a7d-6e5f-4a3b-8c1d-0e9f8a7b6c02","pet_id":"5e1a7b2c-3d4e-4f60-9a1b-2c3d4e5f6a01",
 "kind":"walk","title":"","instructions":"","due_time":"18:00:00",
 "created_at":"2026-11-01T12:00:00+00:00","deleted_at":"2026-11-29T21:15:42.123456+00:00",
 "amount":"","time_sensitive":false,"photo_paths":[],"repeats":"once","weekday":null,"once_on":"2026-12-24"}
"""#

let occurrenceRow = #"""
{"task_id":"9c2b8a7d-6e5f-4a3b-8c1d-0e9f8a7b6c01","day":"2026-11-30",
 "claimed_by":"0b7f3c1e-2d4a-4e5f-8a9b-1c2d3e4f5a02","claimed_at":"2026-11-30T13:01:00.5+00:00",
 "completed_by":"0b7f3c1e-2d4a-4e5f-8a9b-1c2d3e4f5a02","completed_at":"2026-11-30T13:20:45.654321+00:00",
 "note":"Slowly today","answer":"Ate it all","photo_paths":["care/5e1a7b2c/done.jpg"],
 "completed_time_edited_at":"2026-11-30T14:02:00+00:00","actual_completed_at":"2026-11-30T13:50:10.5+00:00"}
"""#

let homeRow = #"""
{"pet_id":"5e1a7b2c-3d4e-4f60-9a1b-2c3d4e5f6a01","address":"1 Example St","entry":"Side door","code":"1234",
 "wifi_name":"Felix","wifi_password":"meow","notes":""}
"""#

let updateRow = #"""
{"id":"7d1a7b2c-3d4e-4f60-9a1b-2c3d4e5f6a01","pet_id":"5e1a7b2c-3d4e-4f60-9a1b-2c3d4e5f6a01",
 "posted_by":"0b7f3c1e-2d4a-4e5f-8a9b-1c2d3e4f5a02","kind":"post","text":"Napping","mood":"Sleepy",
 "photo_paths":[],"created_at":"2026-11-30T17:03:12.345678+00:00"}
"""#

func timestamp(_ text: String) throws -> Date {
    try decode([Date].self, "[\"\(text)\"]")[0]
}

/// Every migration, in order.
func migrationSQL() throws -> String {
    var root = URL(filePath: #filePath)
    for _ in 0..<5 { root.deleteLastPathComponent() }
    return try FileManager.default
        .contentsOfDirectory(at: root.appending(path: "supabase/migrations"), includingPropertiesForKeys: nil)
        .filter { $0.pathExtension == "sql" }
        .sorted { $0.lastPathComponent < $1.lastPathComponent }
        .map { try String(contentsOf: $0, encoding: .utf8) }
        .joined(separator: "\n")
}

/// The values a `check (column in (...))` constraint allows.
/// `latest` takes the last definition instead, for a check a later migration replaced.
func sqlValues(of column: String, latest: Bool = false) throws -> [String] {
    let matches = try migrationSQL().matches(of: try Regex("check \\(\(column) in\\s*\\(([^)]*)\\)"))
    let match = try #require(latest ? matches.last : matches.first)
    let list = try #require(match.output[1].substring)
    return list.split(separator: ",").map { $0.trimmingCharacters(in: .whitespacesAndNewlines.union(["'"])) }
}

/// The column names of `table` in the migrations, in order: the ones it was created with, then
/// the ones added later.
func sqlColumns(of table: String) throws -> [String] {
    let sql = try migrationSQL()
    let start = try #require(sql.firstRange(of: try Regex("create table (public\\.)?\(table) \\(\n")))
    let end = try #require(sql[start.upperBound...].range(of: "\n);"))
    let created = sql[start.upperBound..<end.lowerBound]
        .split(separator: "\n")
        .map { $0.trimmingCharacters(in: .whitespaces) }
        .filter { line in !["check", "primary key", "--", "("].contains { line.hasPrefix($0) } }
        .map { String($0.prefix { !$0.isWhitespace }) }
    // Later migrations' `alter table` statements, in order: `add column` appends, `drop column` removes.
    var columns = created
    for statement in sql.matches(of: try Regex("alter table (?:public\\.)?\(table)\\s([^;]*);")) {
        let body = try #require(statement.output[1].substring)
        for change in body.matches(of: /(add|drop) column (\w+)/) {
            if change.output.1 == "add" { columns.append(String(change.output.2)) }
            else { columns.removeAll { $0 == change.output.2 } }
        }
    }
    return columns
}

func jsonKeys(_ json: String) throws -> Set<String> {
    let object = try JSONSerialization.jsonObject(with: Data(json.utf8)) as? [String: Any]
    return Set(try #require(object).keys)
}

/// The struct's stored property names as database columns: `petID` becomes `pet_id`.
func columnNames<T>(of value: T) -> Set<String> {
    Set(Mirror(reflecting: value).children.compactMap(\.label).map { label in
        label.replacingOccurrences(of: "ID", with: "_id")
            .replacing(/[A-Z]/) { "_" + $0.output.lowercased() }
    })
}

/// Checks that the fixture and the struct both have exactly the table's columns, and that the
/// decoded row survives an encode and decode.
func checkRow<T: Codable & Equatable>(_ json: String, table: String, as type: T.Type) throws -> T {
    let columns = Set(try sqlColumns(of: table))
    #expect(try jsonKeys(json) == columns, "fixture for \(table)")
    let row = try decode(type, json)
    #expect(columnNames(of: row) == columns, "\(T.self) properties")
    #expect(try decode(type, encode(row)) == row)
    return row
}

@Suite("Rows match the SQL")
struct ModelCodingTests {
    @Test func sqlColumnsAreRead() throws {
        #expect(try sqlColumns(of: "task_occurrences") ==
                ["task_id", "day", "claimed_by", "claimed_at", "completed_by", "completed_at", "note",
                 "answer", "photo_paths", "completed_time_edited_at", "actual_completed_at"])
    }

    @Test func person() throws {
        let row = try checkRow(personRow, table: "people", as: Person.self)
        #expect(row == Person(id: sitterID, phone: PhoneNumber(e164: "+19175550102"), name: "Andrew",
                              photoPath: "people/0b7f3c1e/avatar.jpg",
                              createdAt: try timestamp("2026-11-30T17:03:12.345678+00:00"), deletedAt: nil))
    }

    @Test func deletedPerson() throws {
        let row = try checkRow(deletedPersonRow, table: "people", as: Person.self)
        #expect(row.phone == nil)
        #expect(row.name == "")
        #expect(row.isDeleted)
    }

    @Test func pet() throws {
        let row = try checkRow(petRow, table: "pets", as: Pet.self)
        #expect(row == Pet(id: felixID, name: "Felix", species: .cat, breed: "Tabby", bornOn: date(2018, 3, 1),
                           size: .extraLarge, timeZone: "America/New_York", photoPath: "pets/5e1a7b2c/photo.jpg",
                           mustNotEat: ["Onions", "Grapes"], medical: "Thyroid pill with breakfast",
                           notes: [PetNote(title: "Feeding", body: "Half a can, mixed with water"),
                                   PetNote(title: "Hiding spots", body: "Under the bed")],
                           vetClinic: "Example Vet Clinic", vetPhone: "(917) 555-0199", vetAddress: "1 Example St",
                           createdAt: try timestamp("2026-11-30T17:03:12.345678+00:00"),
                           color: .teal, vetPermission: .callFirst,
                           contacts: [PetContact(name: "Ann", relation: "Neighbor", phone: "(917) 555-0111")]))
    }

    @Test func petRelation() throws {
        let row = try checkRow(relationRow, table: "pet_relations", as: PetRelation.self)
        #expect(row == PetRelation(petID: felixID, personID: sitterID, role: .sitter, invitedBy: ownerID,
                                   joinedAt: try timestamp("2026-11-30T18:00:00.000001+00:00"),
                                   createdAt: try timestamp("2026-11-30T17:03:12.345678+00:00"),
                                   startsOn: date(2026, 12, 5), endsOn: date(2026, 12, 8), canEditTasks: true,
                                   seesHome: false, notifyOnComplete: false, photoFrequency: .everyVisit,
                                   checkInOut: true,
                                   notificationsSeenAt: try timestamp("2026-11-30T18:00:00.000001+00:00")))
        #expect(!row.hasEnded(on: date(2026, 12, 8)))
        #expect(row.hasEnded(on: date(2026, 12, 9)))
    }

    @Test func careTask() throws {
        let row = try checkRow(taskRow, table: "care_tasks", as: CareTask.self)
        #expect(row == CareTask(id: breakfastID, petID: felixID, kind: .food, title: "Breakfast",
                                instructions: "Half a can", dueTime: t(8, 15),
                                createdAt: try timestamp("2026-11-30T17:03:12.345678+00:00"), deletedAt: nil,
                                amount: "1 cup", timeSensitive: true, photoPaths: ["care/5e1a7b2c/bowl.jpg"],
                                repeats: .weekly, weekday: 3, onceOn: nil))
    }

    @Test func homeAccess() throws {
        let row = try checkRow(homeRow, table: "home_access", as: HomeAccess.self)
        #expect(row.wifiPassword == "meow")
    }

    @Test func petUpdate() throws {
        let row = try checkRow(updateRow, table: "pet_updates", as: PetUpdate.self)
        #expect(row.kind == .post)
        #expect(row.postedBy == sitterID)
    }

    @Test func deletedCareTask() throws {
        let row = try checkRow(deletedTaskRow, table: "care_tasks", as: CareTask.self)
        #expect(row.title == "")
        #expect(row.isDeleted)
        #expect(row.onceOn == date(2026, 12, 24))
    }

    @Test func taskOccurrence() throws {
        let row = try checkRow(occurrenceRow, table: "task_occurrences", as: TaskOccurrence.self)
        #expect(row == TaskOccurrence(taskID: breakfastID, day: date(2026, 11, 30),
                                      claimedBy: sitterID, claimedAt: try timestamp("2026-11-30T13:01:00.5+00:00"),
                                      completedBy: sitterID,
                                      completedAt: try timestamp("2026-11-30T13:20:45.654321+00:00"),
                                      note: "Slowly today", answer: "Ate it all", photoPaths: ["care/5e1a7b2c/done.jpg"],
                                      completedTimeEditedAt: try timestamp("2026-11-30T14:02:00+00:00"),
                                      actualCompletedAt: try timestamp("2026-11-30T13:50:10.5+00:00")))
        #expect(row.isTimeEdited)
        #expect(row.id == OccurrenceID(taskID: breakfastID, day: date(2026, 11, 30)))
    }

    @Test func timestampsKeepMicroseconds() throws {
        let expected = Date(timeIntervalSince1970: 1_796_058_192.345678)
        for text in ["2026-11-30T17:03:12.345678+00:00", "2026-11-30T12:03:12.345678-05:00",
                     "2026-11-30T17:03:12.345678Z"] {
            #expect(abs(try timestamp(text).timeIntervalSince(expected)) < 0.000_001, "\(text)")
        }
        #expect(try timestamp("2026-11-30T17:03:12+00:00") == Date(timeIntervalSince1970: 1_796_058_192))
        #expect(try encode([expected]) == #"["2026-11-30T17:03:12.345678+00:00"]"#)
        #expect(throws: DecodingError.self) { try timestamp("2026-11-30 17:03:12") }
    }
}

@Suite("Enums")
struct EnumTests {
    func checkUnknown<E: DatabaseEnum & CaseIterable>(_ type: E.Type) throws {
        #expect(E.allCases.first == .unknown)
        #expect(try decode([E].self, #"["added_by_a_newer_build"]"#) == [.unknown])
        #expect(throws: EncodingError.self) { try encode([E.unknown]) }
        for value in E.allCases where value != .unknown {
            #expect(try encode([value]) == "[\"\(value.rawValue)\"]")
        }
    }

    @Test func species() throws { try checkUnknown(Species.self) }
    @Test func petSize() throws { try checkUnknown(PetSize.self) }
    @Test func role() throws { try checkUnknown(Role.self) }
    @Test func taskKind() throws { try checkUnknown(TaskKind.self) }
    @Test func petColor() throws { try checkUnknown(PetColor.self) }
    @Test func vetPermission() throws { try checkUnknown(VetPermission.self) }
    @Test func photoFrequency() throws { try checkUnknown(PhotoFrequency.self) }
    @Test func updateKind() throws { try checkUnknown(UpdateKind.self) }

    @Test func unknownValueDoesNotFailTheRow() throws {
        let row = try decode(Pet.self, petRow.replacingOccurrences(of: #""species":"cat""#,
                                                                    with: #""species":"rabbit""#))
        #expect(row.species == .unknown)
        #expect(row.name == "Felix")
    }

    @Test func rawValuesAreTheDatabaseCheckLists() throws {
        #expect(try sqlValues(of: "species") == Species.allCases.dropFirst().map(\.rawValue))
        #expect(try sqlValues(of: "size") == PetSize.allCases.dropFirst().map(\.rawValue))
        #expect(try sqlValues(of: "role") == Role.allCases.dropFirst().map(\.rawValue))
        #expect(try sqlValues(of: "kind") == TaskKind.allCases.dropFirst().map(\.rawValue))
        #expect(try sqlValues(of: "repeats") == Repeats.allCases.dropFirst().map(\.rawValue))
        #expect(try sqlValues(of: "color", latest: true) == PetColor.allCases.dropFirst().map(\.rawValue))
        #expect(try sqlValues(of: "vet_permission") == VetPermission.allCases.dropFirst().map(\.rawValue))
        #expect(try sqlValues(of: "photo_frequency") == PhotoFrequency.allCases.dropFirst().map(\.rawValue))
    }
}
