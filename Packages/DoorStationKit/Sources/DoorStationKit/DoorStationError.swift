import Foundation

public enum DoorStationError: Error, Codable, Equatable, Sendable {
    case notConfigured
    case stationNotFound
    case unauthorized
    /// The password is right, but this firmware lists the relays only to API operators.
    case apiOperatorMissing
    /// The user is valid but lacks "Watch always".
    case permissionDenied
    case temporarilyLocked
    case busy
    case unreachable
    /// No answer in time. The order may or may not have been carried out.
    case timedOut
    case unexpectedResponse(status: Int)
}

extension DoorStationError: LocalizedError {
    public var errorDescription: String? {
        switch self {
        case .notConfigured:
            String(localized: "Finish the setup in the app first.", bundle: .module)
        case .stationNotFound:
            String(localized: "No door station found. Check that the iPhone is on your home Wi-Fi and that Local Network access is allowed in Settings, then search again.", bundle: .module)
        case .unauthorized:
            String(localized: "The station rejected this username or password. Type the password again, and check that you created the user on the door station, not on the indoor monitor.", bundle: .module)
        case .apiOperatorMissing:
            String(localized: "The password is right, but the API operator permission is missing. Turn it on for this user in the DoorBird app, save, and try again.", bundle: .module)
        case .permissionDenied:
            String(localized: "The user is valid but may not open the gate. Turn on \"Watch always\" for it in the DoorBird app.", bundle: .module)
        case .temporarilyLocked:
            String(localized: "Too many wrong passwords. Wait one minute and try again.", bundle: .module)
        case .busy:
            String(localized: "The station is busy. Try again in a few seconds.", bundle: .module)
        case .unreachable:
            String(localized: "Cannot reach the station. Check your Wi-Fi or VPN.", bundle: .module)
        case .timedOut:
            String(localized: "The station did not answer. Look at the gate before trying again.", bundle: .module)
        case .unexpectedResponse(let status):
            String(localized: "Unexpected answer from the station (\(String(status))).", bundle: .module)
        }
    }

    /// Two or three words, for the widget.
    public var shortDescription: String {
        switch self {
        case .notConfigured: String(localized: "Set up in the app", bundle: .module)
        case .unauthorized: String(localized: "User rejected", bundle: .module)
        case .permissionDenied, .apiOperatorMissing: String(localized: "Permission missing", bundle: .module)
        case .temporarilyLocked, .busy: String(localized: "Try again soon", bundle: .module)
        case .stationNotFound, .unreachable: String(localized: "No connection", bundle: .module)
        case .timedOut: String(localized: "No answer", bundle: .module)
        case .unexpectedResponse: String(localized: "Station error", bundle: .module)
        }
    }
}
