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

    /// What iOS hands over when a number is pasted or autofilled from Contacts or Messages.
    @Test(arguments: ["+1\u{00A0}(917)\u{00A0}555-0101", "(917) 555\u{2011}0101", "917\u{2013}555\u{2014}0101",
                      "\u{202A}+1 (917) 555-0101\u{202C}", "\u{200E}(917) 555-0101", "\u{2068}917 555 0101\u{2069}",
                      "\u{FEFF}9175550101", "\u{FF0B}1 \u{FF08}917\u{FF09} 555 0101", "917\u{202F}555\u{2009}0101",
                      "917\u{2212}555\u{2212}0101", "\u{00A0}917 555 0101\u{00A0}"])
    func pastedNumbersBecomeE164(pasted: String) {
        #expect(PhoneNumber(pasted)?.e164 == "+19175550101")
    }

    @Test(arguments: ["", "555-0101", "917-555-01010", "call me", "917-555-O101", "+0 917 555 0101",
                      "+1", "+1234567", "+1234567890123456", "(017) 555-0101", "++19175550101",
                      "917 555 0101 x12", "917\u{00A0}555\u{00A0}O101"])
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
