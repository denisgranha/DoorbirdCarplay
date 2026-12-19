import Foundation

public struct HTTPReply: Sendable {
    public let status: Int
    public let authenticateHeader: String?
    public let body: Data

    public init(status: Int, authenticateHeader: String? = nil, body: Data = Data()) {
        self.status = status
        self.authenticateHeader = authenticateHeader
        self.body = body
    }
}

/// The network seam: tests replace it with canned replies.
public protocol HTTPTransport: Sendable {
    func get(_ url: URL, credential: StationCredential?) async throws -> HTTPReply
}

public final class URLSessionTransport: HTTPTransport {
    private let session: URLSession

    public init(timeout: TimeInterval = 10) {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.timeoutIntervalForRequest = timeout
        configuration.timeoutIntervalForResource = timeout * 1.5
        configuration.requestCachePolicy = .reloadIgnoringLocalCacheData
        configuration.urlCredentialStorage = nil
        session = URLSession(configuration: configuration)
    }

    deinit {
        session.finishTasksAndInvalidate()
    }

    /// Asks without credentials first, and repeats the request signed only if the
    /// answer is a Digest challenge. The signed request is sent once.
    public func get(_ url: URL, credential: StationCredential?) async throws -> HTTPReply {
        let request = URLRequest(url: url)
        let reply = try await send(request)
        guard reply.status == 401,
              let credential,
              let challenge = reply.authenticateHeader.flatMap(DigestChallenge.init(header:))
        else { return reply }

        var signedRequest = request
        signedRequest.setValue(
            challenge.authorization(uri: url.requestTarget, credential: credential),
            forHTTPHeaderField: "Authorization"
        )
        return try await send(signedRequest)
    }

    private func send(_ request: URLRequest) async throws -> HTTPReply {
        do {
            let (body, response) = try await session.data(for: request, delegate: PassiveDelegate())
            guard let response = response as? HTTPURLResponse else {
                throw DoorStationError.unexpectedResponse(status: 0)
            }
            return HTTPReply(
                status: response.statusCode,
                authenticateHeader: response.value(forHTTPHeaderField: "WWW-Authenticate"),
                body: body
            )
        } catch let error as URLError {
            switch error.code {
            case .cancelled: throw CancellationError()
            // The order may already have left the phone in both cases.
            case .timedOut, .networkConnectionLost: throw DoorStationError.timedOut
            default: throw DoorStationError.unreachable
            }
        }
    }
}

private extension URL {
    /// The path and query exactly as they travel in the request line.
    var requestTarget: String {
        let components = URLComponents(url: self, resolvingAgainstBaseURL: false)
        let path = components?.percentEncodedPath ?? path
        return components?.percentEncodedQuery.map { "\(path)?\($0)" } ?? path
    }
}

/// Keeps URLSession from acting on its own: `get` answers the challenges, and
/// the station never redirects.
private final class PassiveDelegate: NSObject, URLSessionTaskDelegate {
    func urlSession(
        _ session: URLSession,
        task: URLSessionTask,
        didReceive challenge: URLAuthenticationChallenge,
        completionHandler: @escaping (URLSession.AuthChallengeDisposition, URLCredential?) -> Void
    ) {
        completionHandler(.performDefaultHandling, nil)
    }

    func urlSession(
        _ session: URLSession,
        task: URLSessionTask,
        willPerformHTTPRedirection response: HTTPURLResponse,
        newRequest request: URLRequest,
        completionHandler: @escaping (URLRequest?) -> Void
    ) {
        completionHandler(nil)
    }
}
