import Foundation

/// A client for the parts of the DoorBird LAN API that the app needs.
/// Reference: https://www.doorbird.com/downloads/api_lan.pdf
public struct DoorStationClient: Sendable {
    private let address: StationAddress
    private let credential: StationCredential
    private let transport: any HTTPTransport

    public init(
        address: StationAddress,
        credential: StationCredential,
        transport: any HTTPTransport = URLSessionTransport()
    ) {
        self.address = address
        self.credential = credential
        self.transport = transport
    }

    /// Reads the model and the relays this user may trigger.
    public func info() async throws -> StationInfo {
        let reply = try await get("info.cgi")
        do {
            return try StationInfo(json: reply.body)
        } catch {
            throw DoorStationError.unexpectedResponse(status: reply.status)
        }
    }

    /// Checks the connection, the user and "Watch always" without moving the gate.
    ///
    /// The live image needs the same permission as opening the gate.
    public func checkAccess() async throws {
        _ = try await get("image.cgi")
    }

    /// Triggers the relay. This moves a real gate, so it is never retried.
    public func trigger(_ relay: Relay) async throws {
        _ = try await get("open-door.cgi", query: [URLQueryItem(name: "r", value: relay.id)])
    }

    private func get(_ endpoint: String, query: [URLQueryItem] = []) async throws -> HTTPReply {
        let url = Endpoint.url(address: address, path: endpoint, query: query)
        let reply = try await transport.get(url, credential: credential)
        switch reply.status {
        case 200: return reply
        case 204: throw DoorStationError.permissionDenied
        case 401: throw DoorStationError.unauthorized
        case 423: throw DoorStationError.temporarilyLocked
        case 503: throw DoorStationError.busy
        default: throw DoorStationError.unexpectedResponse(status: reply.status)
        }
    }
}

enum Endpoint {
    static func url(address: StationAddress, path: String, query: [URLQueryItem] = []) -> URL {
        var components = URLComponents()
        components.scheme = "http"
        components.host = address.description
        components.path = "/bha-api/" + path
        components.queryItems = query.isEmpty ? nil : query
        guard let url = components.url else {
            preconditionFailure("A validated address and a fixed path always form a URL")
        }
        return url
    }
}
