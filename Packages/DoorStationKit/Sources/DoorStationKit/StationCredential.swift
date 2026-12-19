import Foundation

/// The user created in the DoorBird app for this app alone.
public struct StationCredential: Codable, Equatable, Sendable {
    public let username: String
    public let password: String

    public init(username: String, password: String) {
        self.username = username
        self.password = password
    }
}

/// Catches the common username mistakes before any request is sent.
///
/// Usernames are the six characters of the device ID plus a four-digit number.
/// The number 0000 is always the administrator.
public enum UsernameCheck: Equatable, Sendable {
    case valid
    case administrator
    case malformed

    public init(_ username: String) {
        guard username.range(of: "^[A-Za-z0-9]{6}[0-9]{4}$", options: .regularExpression) != nil else {
            self = .malformed
            return
        }
        self = username.hasSuffix("0000") ? .administrator : .valid
    }
}
