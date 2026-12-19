import XCTest
@testable import DoorStationKit

/// Answers from a closure and records what was asked.
private actor StubTransport: HTTPTransport {
    private(set) var urls: [URL] = []
    private let reply: @Sendable (URL, StationCredential?) throws -> HTTPReply

    init(reply: @escaping @Sendable (URL, StationCredential?) throws -> HTTPReply) {
        self.reply = reply
    }

    func get(_ url: URL, credential: StationCredential?) async throws -> HTTPReply {
        urls.append(url)
        return try reply(url, credential)
    }
}

final class DoorStationClientTests: XCTestCase {
    private let address = StationAddress("192.168.1.50")!
    private let credential = StationCredential(username: "abcdef0006", password: "secret")

    private func client(_ transport: StubTransport) -> DoorStationClient {
        DoorStationClient(address: address, credential: credential, transport: transport)
    }

    func testReadsRelaysOfARealReply() async throws {
        let json = #"{"BHA": {"RETURNCODE": "1", "VERSION": [{"FIRMWARE": "000155", "BUILD_NUMBER": "17763450", "WIFI_MAC_ADDR": "1CCAE3000000", "RELAYS": ["1", "ghijkl@1"], "DEVICE-TYPE": "DoorBird D1101V-F"}]}}"#
        let transport = StubTransport { _, _ in HTTPReply(status: 200, body: Data(json.utf8)) }

        let info = try await client(transport).info()

        XCTAssertEqual(info.deviceType, "DoorBird D1101V-F")
        XCTAssertEqual(info.relays, [Relay(id: "1"), Relay(id: "ghijkl@1")])
    }

    func testAcceptsOldFirmwareWithoutRelays() async throws {
        let json = #"{"BHA": {"RETURNCODE": "1", "VERSION": [{"FIRMWARE": "000096"}]}}"#
        let transport = StubTransport { _, _ in HTTPReply(status: 200, body: Data(json.utf8)) }
        let info = try await client(transport).info()
        XCTAssertEqual(info.relays, [])
    }

    func testReportsAnUnreadableReply() async {
        let transport = StubTransport { _, _ in HTTPReply(status: 200, body: Data("<html>".utf8)) }
        await assertThrows(.unexpectedResponse(status: 200)) { _ = try await self.client(transport).info() }
    }

    func testTriggersTheRelayExactlyOnce() async throws {
        let transport = StubTransport { _, _ in HTTPReply(status: 200) }
        try await client(transport).trigger(Relay(id: "ghijkl@1"))

        let urls = await transport.urls
        XCTAssertEqual(urls.map(\.absoluteString), ["http://192.168.1.50/bha-api/open-door.cgi?r=ghijkl@1"])
    }

    func testDoesNotRetryAfterATimeout() async {
        let transport = StubTransport { _, _ in throw DoorStationError.timedOut }
        await assertThrows(.timedOut) { try await self.client(transport).trigger(Relay(id: "1")) }
        let count = await transport.urls.count
        XCTAssertEqual(count, 1)
    }

    func testMapsStatusCodes() async {
        let cases: [(Int, DoorStationError)] = [
            (204, .permissionDenied), (401, .unauthorized), (423, .temporarilyLocked),
            (503, .busy), (500, .unexpectedResponse(status: 500)),
        ]
        for (status, expected) in cases {
            let transport = StubTransport { _, _ in HTTPReply(status: status) }
            await assertThrows(expected) { try await self.client(transport).checkAccess() }
        }
    }

    func testScannerKeepsOnlyDoorBirdsAndSendsNoCredentials() async throws {
        let transport = StubTransport { url, credential in
            XCTAssertNil(credential)
            switch url.host {
            case "192.168.1.50":
                return HTTPReply(status: 401, authenticateHeader: #"Digest realm="DoorBird Station", qop="auth""#)
            case "192.168.1.51":
                return HTTPReply(status: 401, authenticateHeader: #"Basic realm="Camera""#)
            default:
                throw DoorStationError.unreachable
            }
        }
        let candidates = (40...90).compactMap { StationAddress("192.168.1.\($0)") }

        let found = await StationScanner(transport: transport).scan(candidates)

        XCTAssertEqual(found, [address])
        let count = await transport.urls.count
        XCTAssertEqual(count, candidates.count)
    }

    private func assertThrows(
        _ expected: DoorStationError,
        line: UInt = #line,
        _ body: () async throws -> Void
    ) async {
        do {
            try await body()
            XCTFail("Expected \(expected)", line: line)
        } catch {
            XCTAssertEqual(error as? DoorStationError, expected, line: line)
        }
    }
}
