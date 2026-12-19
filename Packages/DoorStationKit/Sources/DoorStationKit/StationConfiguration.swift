import Foundation

/// Everything needed to open the gate.
public struct StationConfiguration: Codable, Equatable, Sendable {
    public var address: StationAddress
    public var credential: StationCredential
    public var relay: Relay
    public var gateName: String

    public init(
        address: StationAddress,
        credential: StationCredential,
        relay: Relay,
        gateName: String
    ) {
        self.address = address
        self.credential = credential
        self.relay = relay
        self.gateName = gateName
    }
}
