import Foundation
import OSLog
import Security

/// Where the Hardcover token is kept.
nonisolated protocol TokenStore: Sendable {
    func token() -> String?
    /// False when the token couldn't be kept, in which case the previous one stays.
    func save(_ token: String) -> Bool
    func remove()
}

/// The token in the Keychain, never in the store, a file or the logs.
nonisolated struct KeychainTokenStore: TokenStore {
    static let hardcover = KeychainTokenStore(account: "hardcover-token")

    let account: String

    private var match: [String: Any] {
        [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: "Folio", kSecAttrAccount as String: account]
    }

    func token() -> String? {
        var query = match
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne
        var result: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess, let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    func save(_ token: String) -> Bool {
        let data = Data(token.utf8)
        var status = SecItemUpdate(match as CFDictionary, [kSecValueData as String: data] as CFDictionary)
        if status == errSecItemNotFound {
            var item = match
            item[kSecValueData as String] = data
            item[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
            status = SecItemAdd(item as CFDictionary, nil)
        }
        if status != errSecSuccess { AppLog.data.error("Saving the token failed with status \(status)") }
        return status == errSecSuccess
    }

    func remove() {
        SecItemDelete(match as CFDictionary)
    }
}
