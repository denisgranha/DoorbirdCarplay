#if os(macOS)
import XCTest
@testable import DoorStationKit

/// Runs the real network code against `tools/mock_station.py`, because a stub
/// cannot show whether URLSession answers the station's Digest challenge.
final class URLSessionTransportTests: XCTestCase {
    private static let base = "http://127.0.0.1:8123/bha-api/"
    private var server: Process!

    private let good = StationCredential(username: "abcdef0006", password: "secret")
    private let bad = StationCredential(username: "abcdef0006", password: "wrong")

    override func setUp() async throws {
        try await startServer(password: good.password)
    }

    override func tearDown() {
        stopServer()
    }

    private func startServer(password: String) async throws {
        let repository = (0..<5).reduce(URL(fileURLWithPath: #filePath)) { url, _ in
            url.deletingLastPathComponent()
        }
        server = Process()
        server.executableURL = URL(fileURLWithPath: "/usr/bin/env")
        server.arguments = [
            "python3", repository.appendingPathComponent("tools/mock_station.py").path,
            "--port", "8123", "--password=\(password)",
        ]
        try server.run()

        for _ in 0..<50 {
            if (try? await get("info.cgi", nil)) != nil { return }
            try await Task.sleep(for: .milliseconds(100))
        }
        XCTFail("The mock station did not start")
    }

    private func stopServer() {
        server.terminate()
        server.waitUntilExit()
    }

    private func get(_ path: String, _ credential: StationCredential?) async throws -> HTTPReply {
        try await URLSessionTransport().get(URL(string: Self.base + path)!, credential: credential)
    }

    func testLogsInWithDigest() async throws {
        let reply = try await get("info.cgi", good)
        XCTAssertEqual(reply.status, 200)
        XCTAssertEqual(try StationInfo(json: reply.body).relays.count, 2)
    }

    func testSignsTheRelayQuery() async throws {
        let reply = try await get("open-door.cgi?r=ghijkl@1", good)
        XCTAssertEqual(reply.status, 200)
    }

    func testReportsAWrongPasswordAsAStatus() async throws {
        let reply = try await get("info.cgi", bad)
        XCTAssertEqual(reply.status, 401)
    }

    /// curl signs the UTF-8 bytes of the password, and the station accepts that.
    func testLogsInWithSpecialCharacters() async throws {
        for password in ["a b:c", #"q"uo\te"#, "&%+#=@/?!$", "contraseña", "precio€"] {
            stopServer()
            try await startServer(password: password)
            let credential = StationCredential(username: good.username, password: password)
            let reply = try await get("info.cgi", credential)
            XCTAssertEqual(reply.status, 200, password)
        }
    }

    func testExposesTheRealmWithoutCredentials() async throws {
        let reply = try await get("info.cgi", nil)
        XCTAssertEqual(reply.status, 401)
        XCTAssertEqual(reply.authenticateHeader?.contains("realm=\"DoorBird Station\""), true)
    }

    func testWorksAgainOnTheSameSession() async throws {
        let transport = URLSessionTransport()
        for path in ["info.cgi", "image.cgi"] {
            let reply = try await transport.get(URL(string: Self.base + path)!, credential: good)
            XCTAssertEqual(reply.status, 200, path)
        }
    }
}
#endif
