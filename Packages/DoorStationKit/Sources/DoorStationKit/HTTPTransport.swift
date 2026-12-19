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

    public func get(_ url: URL, credential: StationCredential?) async throws -> HTTPReply {
        do {
            let (body, response) = try await session.data(
                for: URLRequest(url: url),
                delegate: DigestAuthenticator(credential: credential)
            )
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

/// Answers Digest challenges only.
///
/// Requests travel over plain HTTP inside the local network or the VPN, so the
/// password must never be sent with Basic authentication, which would expose it.
private final class DigestAuthenticator: NSObject, URLSessionTaskDelegate {
    private let credential: StationCredential?

    init(credential: StationCredential?) {
        self.credential = credential
    }

    func urlSession(
        _ session: URLSession,
        task: URLSessionTask,
        didReceive challenge: URLAuthenticationChallenge,
        completionHandler: @escaping (URLSession.AuthChallengeDisposition, URLCredential?) -> Void
    ) {
        guard challenge.protectionSpace.authenticationMethod == NSURLAuthenticationMethodHTTPDigest else {
            completionHandler(.rejectProtectionSpace, nil)
            return
        }
        // One attempt per request: repeated failures lock the user out of the station.
        guard let credential, challenge.previousFailureCount == 0 else {
            completionHandler(.performDefaultHandling, nil)
            return
        }
        completionHandler(
            .useCredential,
            URLCredential(user: credential.username, password: credential.password, persistence: .none)
        )
    }

    /// The station never redirects, so a redirect is not followed.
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
