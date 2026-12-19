import DoorStationKit
import Foundation
import Observation

/// The state of the guided setup. Nothing is stored until the relay is chosen.
@MainActor
@Observable
final class SetupModel {
    enum Connection: Equatable {
        case none
        case working
        case connected(StationInfo)
        case failed(String)
    }

    var step = SetupStep.welcome
    var username: String { didSet { if username != oldValue { forgetStation() } } }
    var password: String { didSet { if password != oldValue { forgetStation() } } }
    var manualAddress: String
    var gateName: String
    var relay: Relay?
    private(set) var address: StationAddress?
    private(set) var connection = Connection.none
    /// Shown after a failure, so that a wrong device is easy to spot.
    private(set) var triedAddresses: [StationAddress] = []

    init(configuration: StationConfiguration?) {
        username = configuration?.credential.username ?? ""
        password = configuration?.credential.password ?? ""
        manualAddress = configuration?.address.description ?? ""
        gateName = configuration?.gateName ?? String(localized: "Garage")
        relay = configuration?.relay
    }

    var usernameCheck: UsernameCheck { UsernameCheck(username) }

    /// Pasting often adds a space or a line break, which the field does not show.
    var passwordHasOuterSpaces: Bool {
        password != password.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var relays: [Relay] {
        guard case .connected(let info) = connection else { return [] }
        return info.relays
    }

    /// The configuration so far, or nil while something is missing.
    var configuration: StationConfiguration? {
        guard case .connected = connection, let address, let relay else { return nil }
        let name = gateName.trimmingCharacters(in: .whitespaces)
        return StationConfiguration(
            address: address,
            credential: credential,
            relay: relay,
            gateName: name.isEmpty ? String(localized: "Garage") : name
        )
    }

    var canContinue: Bool {
        switch step {
        case .welcome, .createUser, .remoteAccess, .carPlay: true
        case .credentials: usernameCheck == .valid && !password.isEmpty
        case .station: if case .connected = connection { true } else { false }
        case .relay: configuration != nil
        }
    }

    /// Finds the DoorBird devices of the network and keeps the one that knows
    /// the user. An indoor monitor answers as well, but rejects the user.
    func searchStation() async {
        connection = .working
        await connect(to: await StationScanner().scan())
    }

    func useManualAddress() async {
        guard let address = StationAddress(manualAddress) else {
            connection = .failed(String(localized: "Enter a local address such as 192.168.1.50."))
            return
        }
        connection = .working
        await connect(to: [address])
    }

    private var credential: StationCredential {
        StationCredential(username: username, password: password)
    }

    private func connect(to candidates: [StationAddress]) async {
        triedAddresses = candidates
        do {
            accept(try await StationConnector(credential: credential).connect(to: candidates))
        } catch {
            connection = .failed(error.localizedDescription)
        }
    }

    private func accept(_ station: StationConnector.Station) {
        let info = station.info
        address = station.address
        manualAddress = station.address.description
        if let relay, !info.relays.contains(relay) { self.relay = nil }
        if relay == nil, info.relays.count == 1 { relay = info.relays.first }
        connection = .connected(info)
    }

    private func forgetStation() {
        address = nil
        connection = .none
    }
}
