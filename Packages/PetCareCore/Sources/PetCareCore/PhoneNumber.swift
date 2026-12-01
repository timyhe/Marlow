import Foundation

/// A phone number in E.164 form, such as "+19175550101". This is the only place a typed
/// number is normalized.
public struct PhoneNumber: Hashable, Codable, Sendable, CustomStringConvertible {
    public let e164: String

    /// Normalizes what a person typed, such as "(917) 555-0101" or "+1 917 555 0101".
    /// A number without a leading "+" is read as a national number in `defaultCountryCode`.
    /// Nil when the text cannot be a valid number.
    public init?(_ typed: String, defaultCountryCode: String = "1") {
        var text = Substring(typed.trimmingCharacters(in: .whitespaces))
        let international = text.first == "+"
        if international { text = text.dropFirst() }

        let separators: Set<Character> = [" ", "-", ".", "(", ")"]
        guard text.allSatisfy({ $0.isASCIIDigit || separators.contains($0) }) else { return nil }
        var digits = String(text.filter(\.isASCIIDigit))

        if !international {
            if defaultCountryCode == "1" {
                // North American numbers are ten digits, optionally typed with a leading 1.
                if digits.count == 11, digits.first == "1" { digits.removeFirst() }
                guard digits.count == 10, digits.first != "0", digits.first != "1" else { return nil }
            } else if digits.first == "0" {
                digits.removeFirst()   // the trunk prefix most other countries dial nationally
            }
            digits = defaultCountryCode + digits
        }
        self.init(e164: "+" + digits)
    }

    /// Accepts only a number already in E.164 form, as stored in the database.
    public init?(e164: String) {
        let digits = e164.dropFirst()
        guard e164.first == "+", (8...15).contains(digits.count),
              digits.allSatisfy(\.isASCIIDigit), digits.first != "0" else { return nil }
        self.e164 = e164
    }

    public var description: String { e164 }

    public init(from decoder: Decoder) throws {
        let text = try decoder.singleValueContainer().decode(String.self)
        guard let number = PhoneNumber(e164: text) else {
            throw DecodingError.dataCorrupted(.init(codingPath: decoder.codingPath,
                                                    debugDescription: "Expected an E.164 number, got \(text)"))
        }
        self = number
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(e164)
    }
}

private extension Character {
    var isASCIIDigit: Bool { ("0"..."9").contains(self) }
}

