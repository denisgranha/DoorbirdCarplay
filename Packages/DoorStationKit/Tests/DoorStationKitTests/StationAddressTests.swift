import XCTest
@testable import DoorStationKit

final class StationAddressTests: XCTestCase {
    func testAcceptsPrivateAddresses() {
        for text in ["10.0.0.1", "172.16.0.1", "172.31.255.254", "192.168.1.50"] {
            XCTAssertEqual(StationAddress(text)?.description, text)
        }
    }

    func testTrimsWhitespace() {
        XCTAssertEqual(StationAddress(" 192.168.1.50\n")?.description, "192.168.1.50")
    }

    func testRejectsPublicAndMalformedAddresses() {
        for text in ["8.8.8.8", "172.32.0.1", "127.0.0.1", "192.168.1", "192.168.1.256",
                     "192.168.01.5", "192.168.1.+5", "example.com", ""] {
            XCTAssertNil(StationAddress(text), text)
        }
    }

    func testSurvivesCoding() throws {
        let address = try XCTUnwrap(StationAddress("192.168.1.50"))
        let data = try JSONEncoder().encode([address])
        XCTAssertEqual(try JSONDecoder().decode([StationAddress].self, from: data), [address])
    }
}

final class LocalNetworkTests: XCTestCase {
    func testListsNeighboursWithoutOwnNetworkAndBroadcastAddress() throws {
        let network = LocalNetwork(address: 0xC0A8_010A, netmask: 0xFFFF_FF00)
        let neighbours = network.neighbours.map(\.description)
        XCTAssertEqual(neighbours.count, 253)
        XCTAssertEqual(neighbours.first, "192.168.1.1")
        XCTAssertEqual(neighbours.last, "192.168.1.254")
        XCTAssertFalse(neighbours.contains("192.168.1.10"))
    }

    func testLimitsLargeNetworks() {
        let network = LocalNetwork(address: 0x0A00_050A, netmask: 0xFF00_0000)
        XCTAssertEqual(network.neighbours.first?.description, "10.0.5.1")
        XCTAssertEqual(network.neighbours.count, 253)
    }

    func testIgnoresPublicAndPointToPointNetworks() {
        XCTAssertTrue(LocalNetwork(address: 0x0808_0808, netmask: 0xFFFF_FF00).neighbours.isEmpty)
        XCTAssertTrue(LocalNetwork(address: 0x0A00_0001, netmask: 0xFFFF_FFFF).neighbours.isEmpty)
    }
}

final class UsernameCheckTests: XCTestCase {
    func testClassifiesUsernames() {
        XCTAssertEqual(UsernameCheck("abcdef0006"), .valid)
        XCTAssertEqual(UsernameCheck("abcdef0000"), .administrator)
        XCTAssertEqual(UsernameCheck("me@example.com"), .malformed)
        XCTAssertEqual(UsernameCheck(""), .malformed)
    }
}
