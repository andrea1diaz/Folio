import Foundation

nonisolated struct HTTPResponse: Sendable {
    let data: Data
    let status: Int
}

/// The network as the providers see it, so tests can answer without one.
nonisolated protocol HTTPClient: Sendable {
    func send(_ request: URLRequest) async throws -> HTTPResponse
}

extension Error {
    /// Leaving the screen cancels a lookup, which is not a failure worth logging.
    nonisolated var isCancellation: Bool {
        self is CancellationError || (self as? URLError)?.code == .cancelled
    }
}

nonisolated struct URLSessionClient: HTTPClient {
    func send(_ request: URLRequest) async throws -> HTTPResponse {
        var request = request
        request.timeoutInterval = 15
        request.setValue("Folio", forHTTPHeaderField: "User-Agent")
        let (data, response) = try await URLSession.shared.data(for: request)
        return HTTPResponse(data: data, status: (response as? HTTPURLResponse)?.statusCode ?? 0)
    }
}
