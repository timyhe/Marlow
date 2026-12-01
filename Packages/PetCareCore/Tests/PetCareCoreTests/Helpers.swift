import Foundation
@testable import PetCareCore

let newYork = TimeZone(identifier: "America/New_York")!
let tokyo = TimeZone(identifier: "Asia/Tokyo")!

/// An instant written as wall-clock time plus UTC offset, e.g. "2026-03-08T03:30:00-04:00".
func instant(_ iso: String) -> Date {
    try! Date(iso, strategy: .iso8601)
}

func t(_ hour: Int, _ minute: Int = 0) -> TimeOfDay { TimeOfDay(hour: hour, minute: minute) }

func date(_ year: Int, _ month: Int, _ day: Int) -> LocalDate {
    LocalDate(year: year, month: month, day: day)
}

func decode<T: Decodable>(_ type: T.Type, _ json: String) throws -> T {
    try JSONDecoder.database.decode(type, from: Data(json.utf8))
}

func encode<T: Encodable>(_ value: T) throws -> String {
    String(decoding: try JSONEncoder.database.encode(value), as: UTF8.self)
}
