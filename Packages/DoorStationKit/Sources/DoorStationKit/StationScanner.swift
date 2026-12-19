import Foundation

/// Finds DoorBird devices by asking each local address for `info.cgi` without
/// credentials. A DoorBird answers 401 and names itself in the Digest realm.
public struct StationScanner: Sendable {
    private static let concurrentRequests = 32

    private let transport: any HTTPTransport

    public init(transport: any HTTPTransport = URLSessionTransport(timeout: 1.5)) {
        self.transport = transport
    }

    /// The result can hold several devices: indoor monitors may answer too.
    public func scan() async -> [StationAddress] {
        await scan(LocalNetwork.current().flatMap(\.neighbours))
    }

    func scan(_ candidates: [StationAddress]) async -> [StationAddress] {
        await withTaskGroup(of: StationAddress?.self) { group in
            var remaining = candidates.makeIterator()
            var found: [StationAddress] = []

            for _ in 0..<Self.concurrentRequests {
                guard let candidate = remaining.next() else { break }
                group.addTask { await isDoorBird(candidate) ? candidate : nil }
            }
            while let result = await group.next() {
                if let result { found.append(result) }
                if !Task.isCancelled, let candidate = remaining.next() {
                    group.addTask { await isDoorBird(candidate) ? candidate : nil }
                }
            }
            return found.sorted { $0.rawValue < $1.rawValue }
        }
    }

    private func isDoorBird(_ address: StationAddress) async -> Bool {
        let url = Endpoint.url(address: address, path: "info.cgi")
        guard let reply = try? await transport.get(url, credential: nil) else { return false }
        return reply.status == 401
            && reply.authenticateHeader?.localizedCaseInsensitiveContains("realm=\"DoorBird") == true
    }
}
