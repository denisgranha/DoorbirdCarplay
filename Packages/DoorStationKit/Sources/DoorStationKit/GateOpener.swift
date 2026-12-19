import Foundation

/// Opens the configured gate. The app, the widget and Siri all go through here.
public enum GateOpener {
    public static func open() async throws {
        guard let configuration = ConfigurationStore.load() else {
            throw DoorStationError.notConfigured
        }
        try await DoorStationClient(
            address: configuration.address,
            credential: configuration.credential
        ).trigger(configuration.relay)
    }
}
