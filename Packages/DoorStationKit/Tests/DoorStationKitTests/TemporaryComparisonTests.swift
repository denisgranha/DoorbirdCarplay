#if os(macOS)
import XCTest

final class TemporaryComparisonTests: XCTestCase, URLSessionTaskDelegate {
    func urlSession(_ s: URLSession, task: URLSessionTask, didReceive c: URLAuthenticationChallenge,
                    completionHandler h: @escaping (URLSession.AuthChallengeDisposition, URLCredential?) -> Void) {
        c.previousFailureCount == 0
            ? h(.useCredential, URLCredential(user: "abcdef0006", password: task.taskDescription!, persistence: .none))
            : h(.performDefaultHandling, nil)
    }
    func testURLSessionAlone() async throws {
        let root = (0..<5).reduce(URL(fileURLWithPath: #filePath)) { u, _ in u.deletingLastPathComponent() }
        for (i, password) in ["secret", "contraseña", "precio€"].enumerated() {
            let server = Process()
            server.executableURL = URL(fileURLWithPath: "/usr/bin/env")
            server.arguments = ["python3", root.appendingPathComponent("tools/mock_station.py").path, "--port", "\(8200 + i)", "--password=\(password)"]
            try server.run()
            try await Task.sleep(for: .seconds(2))
            let status: Int = await withCheckedContinuation { done in
                let session = URLSession(configuration: .ephemeral)
                let task = session.dataTask(with: URL(string: "http://127.0.0.1:\(8200 + i)/bha-api/info.cgi")!) { _, r, _ in
                    done.resume(returning: (r as? HTTPURLResponse)?.statusCode ?? 0)
                }
                task.taskDescription = password
                task.delegate = self
                task.resume()
            }
            server.terminate()
            print("failed COMPARE urlsession \(password) -> \(status)")
        }
    }
}
#endif
