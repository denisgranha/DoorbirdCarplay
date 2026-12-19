import XCTest
@testable import DoorStationKit

final class StationConnectorTests: XCTestCase {
    private let station = StationAddress("192.168.1.50")!
    private let monitor = StationAddress("192.168.1.60")!
    private let info = Data(#"{"BHA": {"VERSION": [{"RELAYS": ["1"]}]}}"#.utf8)

    /// The monitor rejects everything; the station answers with the given statuses.
    private func connect(
        to candidates: [StationAddress],
        infoStatus: Int = 200,
        imageStatus: Int = 200
    ) async throws -> StationConnector.Station {
        let station = station, info = info
        let transport = StubTransport { url, _ in
            guard url.host == station.description else { return HTTPReply(status: 401) }
            return url.path.hasSuffix("info.cgi")
                ? HTTPReply(status: infoStatus, body: info)
                : HTTPReply(status: imageStatus)
        }
        return try await StationConnector(
            credential: StationCredential(username: "abcdef0006", password: "secret"),
            transport: transport,
            pause: .zero
        ).connect(to: candidates)
    }

    func testPicksTheStationAndSkipsTheMonitor() async throws {
        let found = try await connect(to: [monitor, station])
        XCTAssertEqual(found.address, station)
        XCTAssertEqual(found.info.relays, [Relay(id: "1")])
    }

    func testTellsAMissingAPIOperatorFromAWrongPassword() async {
        await assertFailure(.apiOperatorMissing) {
            try await self.connect(to: [self.station, self.monitor], infoStatus: 401)
        }
        await assertFailure(.unauthorized) {
            try await self.connect(to: [self.station, self.monitor], infoStatus: 401, imageStatus: 401)
        }
    }

    func testReportsAMissingWatchAlways() async {
        for infoStatus in [200, 401] {
            await assertFailure(.permissionDenied) {
                try await self.connect(to: [self.station], infoStatus: infoStatus, imageStatus: 204)
            }
        }
    }

    func testReportsAnEmptySearch() async {
        await assertFailure(.stationNotFound) { try await self.connect(to: []) }
    }

    private func assertFailure(
        _ expected: DoorStationError,
        line: UInt = #line,
        _ body: () async throws -> StationConnector.Station
    ) async {
        do {
            _ = try await body()
            XCTFail("Expected \(expected)", line: line)
        } catch {
            XCTAssertEqual(error as? DoorStationError, expected, line: line)
        }
    }
}
