import Foundation

/// A relay as the station names it: `1` for its own relays, or `abcdef@1` for a
/// relay on a paired device, such as a door controller or an indoor monitor.
public struct Relay: Codable, Hashable, Identifiable, Sendable {
    public let id: String

    public init(id: String) {
        self.id = id
    }

    public var displayName: String {
        let parts = id.split(separator: "@")
        guard parts.count == 2 else {
            return String(localized: "Door station relay \(id)", bundle: .module)
        }
        return String(localized: "Relay \(String(parts[1])) on \(String(parts[0]))", bundle: .module)
    }
}

/// The parts of `info.cgi` that the app uses.
public struct StationInfo: Equatable, Sendable {
    public let deviceType: String?
    public let firmware: String?
    public let relays: [Relay]
}

extension StationInfo {
    init(json: Data) throws {
        guard let version = try JSONDecoder().decode(Envelope.self, from: json).bha.version.first else {
            throw DecodingError.valueNotFound(
                Envelope.Version.self,
                .init(codingPath: [], debugDescription: "VERSION is empty")
            )
        }
        deviceType = version.deviceType
        firmware = version.firmware
        relays = (version.relays ?? []).map(Relay.init(id:))
    }

    private struct Envelope: Decodable {
        let bha: Body

        enum CodingKeys: String, CodingKey { case bha = "BHA" }

        struct Body: Decodable {
            let version: [Version]

            enum CodingKeys: String, CodingKey { case version = "VERSION" }
        }

        struct Version: Decodable {
            let deviceType: String?
            let firmware: String?
            let relays: [String]?

            enum CodingKeys: String, CodingKey {
                case deviceType = "DEVICE-TYPE"
                case firmware = "FIRMWARE"
                case relays = "RELAYS"
            }
        }
    }
}
