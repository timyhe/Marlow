import Foundation
import Supabase

/// Where the sign-in session is kept: a keychain group the app and its widget share, so the widget
/// can complete tasks as you. Both read the session from here on every request, so a token one of
/// them refreshes is the one the other uses next.
struct SessionStorage: AuthLocalStorage {
    /// Supabase's own service name, kept so items stay recognizable.
    private static let service = "supabase.gotrue.swift"

    /// "<team>.com.prototype.marlow.shared", from the entitlements both targets carry. Nil when the
    /// prefix is missing from Info.plist, which keeps the session app-only rather than losing it.
    private static let group: String? = {
        guard let prefix = Bundle.main.object(forInfoDictionaryKey: "AppIdentifierPrefix") as? String,
              !prefix.isEmpty, !prefix.hasPrefix("$(") else { return nil }
        return prefix + "com.prototype.marlow.shared"
    }()

    private let shared = KeychainLocalStorage(service: service, accessGroup: group)
    /// Where builds before the widget kept the session (the app's own group).
    private let legacy = KeychainLocalStorage(service: service, accessGroup: nil)

    func store(key: String, value: Data) throws {
        try shared.store(key: key, value: value)
    }

    func retrieve(key: String) throws -> Data? {
        if let value = try shared.retrieve(key: key) { return value }
        // Moves a session saved before the widget existed, so updating doesn't sign anyone out.
        // Only the app has it to move; the widget finds nothing until the app has run once.
        guard Self.group != nil, let value = try? legacy.retrieve(key: key) else { return nil }
        try? legacy.remove(key: key)
        try? shared.store(key: key, value: value)
        return value
    }

    func remove(key: String) throws {
        try shared.remove(key: key)
    }
}
