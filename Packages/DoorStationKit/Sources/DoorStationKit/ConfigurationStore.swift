import Foundation
import Security

/// Keeps the configuration in the Keychain, shared by the app and the widget.
///
/// Both targets list the same group first in their `keychain-access-groups`
/// entitlement, and the system uses that group when a query names none.
public enum ConfigurationStore {
    public struct KeychainError: LocalizedError {
        let status: OSStatus

        public var errorDescription: String? {
            let reason = SecCopyErrorMessageString(status, nil) as String? ?? String(status)
            return String(localized: "The Keychain refused the operation: \(reason)", bundle: .module)
        }
    }

    private static var item: [CFString: Any] {
        [
            kSecClass: kSecClassGenericPassword,
            kSecAttrService: "DoorStationKit.configuration",
            kSecAttrAccount: "default",
        ]
    }

    public static func load() -> StationConfiguration? {
        var query = item
        query[kSecReturnData] = true
        query[kSecMatchLimit] = kSecMatchLimitOne

        var result: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data
        else { return nil }
        return try? JSONDecoder().decode(StationConfiguration.self, from: data)
    }

    public static func save(_ configuration: StationConfiguration) throws {
        let attributes: [CFString: Any] = [
            kSecValueData: try JSONEncoder().encode(configuration),
            // Readable while the iPhone is locked in the car, and never in a backup.
            kSecAttrAccessible: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly,
        ]

        var status = SecItemUpdate(item as CFDictionary, attributes as CFDictionary)
        if status == errSecItemNotFound {
            let newItem = item.merging(attributes) { _, new in new }
            status = SecItemAdd(newItem as CFDictionary, nil)
        }
        guard status == errSecSuccess else { throw KeychainError(status: status) }
    }

    public static func delete() throws {
        let status = SecItemDelete(item as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw KeychainError(status: status)
        }
    }
}
