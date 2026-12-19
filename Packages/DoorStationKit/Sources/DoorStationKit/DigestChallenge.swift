import CryptoKit
import Foundation

/// Answers an HTTP Digest challenge (RFC 7616 with MD5, which the station uses).
///
/// URLSession could do this, but it signs passwords such as "contraseña" in
/// Latin-1, while the station expects UTF-8 and rejects them.
struct DigestChallenge: Equatable {
    let realm: String
    let nonce: String
    let opaque: String?

    /// Nil for other schemes, above all Basic, which would expose the password.
    init?(header: String) {
        guard header.lowercased().hasPrefix("digest ") else { return nil }

        var fields: [String: String] = [:]
        for match in header.matches(of: #/(\w+)=(?:"([^"]*)"|([^\s,"]+))/#) {
            fields[match.1.lowercased()] = String(match.2 ?? match.3 ?? "")
        }
        let qualities = fields["qop"]?.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }
        guard let realm = fields["realm"],
              let nonce = fields["nonce"],
              fields["algorithm", default: "MD5"].uppercased() == "MD5",
              qualities?.contains("auth") == true
        else { return nil }

        self.realm = realm
        self.nonce = nonce
        opaque = fields["opaque"]
    }

    /// The `Authorization` header for one GET request.
    func authorization(
        uri: String,
        credential: StationCredential,
        clientNonce: String = UUID().uuidString
    ) -> String {
        let count = "00000001"
        let user = Self.md5("\(credential.username):\(realm):\(credential.password)")
        let request = Self.md5("GET:\(uri)")
        let response = Self.md5("\(user):\(nonce):\(count):\(clientNonce):auth:\(request)")

        var fields = [
            #"username="\#(credential.username)""#,
            #"realm="\#(realm)""#,
            #"nonce="\#(nonce)""#,
            #"uri="\#(uri)""#,
            "algorithm=MD5",
            "qop=auth",
            "nc=\(count)",
            #"cnonce="\#(clientNonce)""#,
            #"response="\#(response)""#,
        ]
        if let opaque { fields.append(#"opaque="\#(opaque)""#) }
        return "Digest " + fields.joined(separator: ", ")
    }

    private static func md5(_ text: String) -> String {
        Insecure.MD5.hash(data: Data(text.utf8))
            .map { String(format: "%02x", $0) }
            .joined()
    }
}
