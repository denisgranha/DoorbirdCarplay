import Foundation

/// A private IPv4 address (RFC 1918).
///
/// Public addresses are rejected on purpose: the station is meant to be reached
/// over the local network or a VPN, never through a port open to the internet.
public struct StationAddress: Hashable, Sendable, CustomStringConvertible {
    public let rawValue: UInt32

    public init?(rawValue: UInt32) {
        guard Self.isPrivate(rawValue) else { return nil }
        self.rawValue = rawValue
    }

    public init?(_ text: String) {
        let parts = text
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .split(separator: ".", omittingEmptySubsequences: false)
        guard parts.count == 4 else { return nil }

        var value: UInt32 = 0
        for part in parts {
            guard let octet = UInt8(part), String(octet) == part else { return nil }
            value = value << 8 | UInt32(octet)
        }
        self.init(rawValue: value)
    }

    public var description: String {
        [24, 16, 8, 0]
            .map { (shift: UInt32) in String(rawValue >> shift & 0xFF) }
            .joined(separator: ".")
    }

    private static func isPrivate(_ value: UInt32) -> Bool {
        value & 0xFF00_0000 == 0x0A00_0000        // 10.0.0.0/8
            || value & 0xFFF0_0000 == 0xAC10_0000 // 172.16.0.0/12
            || value & 0xFFFF_0000 == 0xC0A8_0000 // 192.168.0.0/16
    }
}

extension StationAddress: Codable {
    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        guard let address = StationAddress(try container.decode(String.self)) else {
            throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "Not a private IPv4 address"
            )
        }
        self = address
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(description)
    }
}
