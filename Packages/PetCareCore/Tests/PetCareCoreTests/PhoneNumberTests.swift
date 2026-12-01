import Foundation
import Testing
@testable import PetCareCore

@Suite("Phone numbers")
struct PhoneNumberTests {
    @Test(arguments: ["(917) 555-0101", "917-555-0101", "+1 917 555 0101", "917.555.0101",
                      "9175550101", "1 917 555 0101", "  917 555 0101 "])
    func typedNumbersBecomeE164(typed: String) {
        #expect(PhoneNumber(typed)?.e164 == "+19175550101")
    }

    @Test(arguments: ["", "555-0101", "917-555-01010", "call me", "917-555-O101", "+0 917 555 0101",
                      "+1", "+1234567", "+1234567890123456", "(017) 555-0101", "++19175550101"])
    func junkIsRejected(typed: String) {
        #expect(PhoneNumber(typed) == nil)
    }

    @Test func otherCountryCodes() {
        #expect(PhoneNumber("+44 20 7946 0958")?.e164 == "+442079460958")
        #expect(PhoneNumber("020 7946 0958", defaultCountryCode: "44")?.e164 == "+442079460958")
    }

    @Test func storedNumbersMustAlreadyBeE164() throws {
        #expect(try decode([PhoneNumber].self, #"["+19175550101"]"#).map(\.e164) == ["+19175550101"])
        #expect(try encode([PhoneNumber("917-555-0101")!]) == #"["+19175550101"]"#)
        #expect(throws: DecodingError.self) { try decode([PhoneNumber].self, #"["(917) 555-0101"]"#) }
    }
}
