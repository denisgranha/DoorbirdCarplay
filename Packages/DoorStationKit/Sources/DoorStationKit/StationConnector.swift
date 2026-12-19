import Foundation

/// Finds the device that knows the user among several candidates.
///
/// An indoor monitor answers like a door station, but rejects the user.
public struct StationConnector: Sendable {
    public struct Station: Equatable, Sendable {
        public let address: StationAddress
        public let info: StationInfo
    }

    private let credential: StationCredential
    private let transport: any HTTPTransport
    private let pause: Duration

    /// - Parameter pause: the station accepts about one API request per second.
    public init(
        credential: StationCredential,
        transport: any HTTPTransport = URLSessionTransport(),
        pause: Duration = .milliseconds(1200)
    ) {
        self.credential = credential
        self.transport = transport
        self.pause = pause
    }

    public func connect(to candidates: [StationAddress]) async throws -> Station {
        var failure = DoorStationError.stationNotFound
        for address in candidates {
            let client = DoorStationClient(address: address, credential: credential, transport: transport)
            do {
                let info = try await client.info()
                try await Task.sleep(for: pause)
                try await client.checkAccess()
                return Station(address: address, info: info)
            } catch DoorStationError.unauthorized {
                try await Task.sleep(for: pause)
                try await checkForMissingAPIOperator(client)
                failure = .unauthorized
            } catch let error as DoorStationError where error.isAboutConnection {
                // Keep a rejection: it says more than another device being silent.
                if failure != .unauthorized { failure = error }
            }
        }
        throw failure
    }

    /// Some firmware versions reject a valid user in `info.cgi` unless it is an
    /// API operator. The live image tells that case apart from a wrong password.
    private func checkForMissingAPIOperator(_ client: DoorStationClient) async throws {
        do {
            try await client.checkAccess()
        } catch DoorStationError.permissionDenied {
            throw DoorStationError.permissionDenied
        } catch is DoorStationError {
            return
        }
        throw DoorStationError.apiOperatorMissing
    }
}

private extension DoorStationError {
    /// True when the device did not answer as a station that knows the user.
    var isAboutConnection: Bool {
        switch self {
        case .unreachable, .timedOut, .unexpectedResponse: true
        default: false
        }
    }
}
