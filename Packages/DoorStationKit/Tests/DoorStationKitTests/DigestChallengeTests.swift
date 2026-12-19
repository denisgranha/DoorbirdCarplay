import XCTest
@testable import DoorStationKit

final class DigestChallengeTests: XCTestCase {
    /// The example of RFC 2617, section 3.5.
    func testMatchesTheStandardExample() throws {
        let challenge = try XCTUnwrap(DigestChallenge(header: #"""
        Digest realm="testrealm@host.com", qop="auth,auth-int", nonce="dcd98b7102dd2f0e8b11d0f600bfb0c093", opaque="5ccc069c403ebaf9f0171e9517f40e41"
        """#))
        let header = challenge.authorization(
            uri: "/dir/index.html",
            credential: StationCredential(username: "Mufasa", password: "Circle Of Life"),
            clientNonce: "0a4f113b"
        )
        XCTAssertTrue(header.contains(#"response="6629fae49393a05397450978507c4ef1""#), header)
        XCTAssertTrue(header.contains(#"opaque="5ccc069c403ebaf9f0171e9517f40e41""#), header)
    }

    func testReadsTheChallengeOfARealStation() {
        let challenge = DigestChallenge(
            header: #"Digest realm="DoorBird Station", charset="UTF-8", algorithm=MD5, nonce="6b26d5db:8fd48c76", qop="auth""#
        )
        XCTAssertEqual(challenge?.realm, "DoorBird Station")
        XCTAssertEqual(challenge?.nonce, "6b26d5db:8fd48c76")
    }

    func testRefusesOtherSchemes() {
        for header in [
            #"Basic realm="DoorBird Station""#,
            #"Digest realm="x", nonce="y", qop="auth", algorithm=SHA-256"#,
            #"Digest realm="x", qop="auth""#,
        ] {
            XCTAssertNil(DigestChallenge(header: header), header)
        }
    }
}
