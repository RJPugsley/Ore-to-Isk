import Foundation
import Security

struct KeychainError: LocalizedError {
    let status: OSStatus

    var errorDescription: String? {
        (SecCopyErrorMessageString(status, nil) as String?) ?? "Keychain error \(status)"
    }
}

/// Generic-password items in the login keychain.
/// Service "com.oretoisk.app" (the bundle ID), accounts access_token / refresh_token / expires_at.
enum Keychain {
    static let service = "com.oretoisk.app"

    private static func baseQuery(_ account: String) -> [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
        ]
    }

    static func set(_ value: String, for account: String) throws {
        let data = Data(value.utf8)
        let query = baseQuery(account)
        let status = SecItemUpdate(query as CFDictionary, [kSecValueData as String: data] as CFDictionary)

        if status == errSecItemNotFound {
            var add = query
            add[kSecValueData as String] = data
            add[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlock
            let addStatus = SecItemAdd(add as CFDictionary, nil)
            guard addStatus == errSecSuccess else { throw KeychainError(status: addStatus) }
        } else if status != errSecSuccess {
            throw KeychainError(status: status)
        }
    }

    static func get(_ account: String) -> String? {
        if case .success(let value) = read(account) { return value }
        return nil
    }

    enum ReadResult {
        case success(String)
        case notFound
        case failed(OSStatus)       // e.g. the user pressed Deny
    }

    /// Like `get`, but tells "there's no such item" apart from "macOS wouldn't let us read it".
    static func read(_ account: String) -> ReadResult {
        var query = baseQuery(account)
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne

        var result: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        if status == errSecItemNotFound { return .notFound }
        guard status == errSecSuccess, let data = result as? Data,
              let text = String(data: data, encoding: .utf8) else { return .failed(status) }
        return .success(text)
    }

    static func delete(_ account: String) {
        SecItemDelete(baseQuery(account) as CFDictionary)
    }
}

/// Every character's EVE login in ONE Keychain item (account "logins", JSON), read once when the
/// app opens and kept in memory (29 Nov 2026, user). macOS asks for permission per Keychain item –
/// it used to be three items per character, read again on every ESI call – so now there's at most
/// one question per app start, and none once you've pressed "Always Allow" for this build.
/// Adding a character writes the same item, which the app is already allowed to use by then.
final class LoginStore: @unchecked Sendable {
    static let shared = LoginStore()
    static let account = "logins"

    struct Login: Codable {
        var access: String
        var refresh: String?
        var expires: Double
    }

    private let lock = NSLock()
    private var logins: [Int: Login]?
    /// macOS refused the read (Deny): nothing is written back, so the saved logins aren't overwritten.
    private var readRefused = false

    func login(_ characterID: Int) -> Login? {
        lock.lock(); defer { lock.unlock() }
        return loaded()[characterID]
    }

    func hasLogin(_ characterID: Int) -> Bool { login(characterID)?.refresh != nil }

    /// Changes one character's login and saves the lot.
    func update(_ characterID: Int, _ change: (inout Login?) -> Void) throws {
        lock.lock(); defer { lock.unlock() }
        var all = loaded(retryRefused: true)
        var entry = all[characterID]
        change(&entry)
        all[characterID] = entry
        logins = all
        try save(all)
    }

    func remove(_ characterID: Int) {
        try? update(characterID) { $0 = nil }
    }

    /// Start Fresh: forget every login.
    func removeAll() {
        lock.lock(); defer { lock.unlock() }
        logins = [:]
        readRefused = false
        Keychain.delete(Self.account)
    }

    // MARK: - Private (lock held)

    /// After a Deny, reads don't ask again (pages check logins all the time); only a change –
    /// logging in, adding a character – asks once more.
    private func loaded(retryRefused: Bool = false) -> [Int: Login] {
        if let logins, !(readRefused && retryRefused) { return logins }
        switch Keychain.read(Self.account) {
        case .success(let text):
            let decoded = (try? JSONDecoder().decode([String: Login].self, from: Data(text.utf8))) ?? [:]
            var result: [Int: Login] = [:]
            for (key, value) in decoded { if let id = Int(key) { result[id] = value } }
            // Logins made while access was refused stay on top of what was saved.
            if let logins { result.merge(logins) { _, new in new } }
            logins = result
            readRefused = false
        case .notFound:
            logins = moveSeparateItems()
            readRefused = false
        case .failed:
            if logins == nil { logins = [:] }
            readRefused = true      // ask again only when a login is saved
        }
        return logins ?? [:]
    }

    private func save(_ all: [Int: Login]) throws {
        if readRefused { return }   // don't overwrite logins we weren't allowed to read
        var byKey: [String: Login] = [:]
        for (id, login) in all { byKey[String(id)] = login }
        let data = try JSONEncoder().encode(byKey)
        if byKey.isEmpty {
            Keychain.delete(Self.account)
        } else {
            try Keychain.set(String(decoding: data, as: UTF8.self), for: Self.account)
        }
    }

    /// Before 29 Nov each character had three items ("<id>.access_token", ".refresh_token",
    /// ".expires_at"). Read them one last time, save them as the single item, delete the old ones.
    private func moveSeparateItems() -> [Int: Login] {
        var result: [Int: Login] = [:]
        for character in Roster.all {
            let id = character.id
            guard let access = Keychain.get("\(id).access_token") else { continue }
            let refresh = Keychain.get("\(id).refresh_token")
            let expires = Keychain.get("\(id).expires_at").flatMap(Double.init) ?? 0
            result[id] = Login(access: access, refresh: refresh, expires: expires)
        }
        guard !result.isEmpty else { return result }
        do {
            try save(result)
            for id in result.keys {
                for part in ["access_token", "refresh_token", "expires_at"] { Keychain.delete("\(id).\(part)") }
            }
        } catch {
            // Couldn't write the new item – keep the old ones and try again next start.
        }
        return result
    }
}
