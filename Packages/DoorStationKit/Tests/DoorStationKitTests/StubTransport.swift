import Foundation
@testable import DoorStationKit

/// Answers from a closure and records what was asked.
actor StubTransport: HTTPTransport {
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
