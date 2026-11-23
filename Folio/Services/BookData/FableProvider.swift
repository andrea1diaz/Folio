import Foundation
import OSLog

/// Fable's public book page, found by ISBN-13 and read without an account.
nonisolated struct FableProvider: Sendable {
    let client: any HTTPClient

    func fetch(_ query: BookQuery) async -> BookDataOutcome {
        guard query.isbn.count == 13, let url = URL(string: "https://fable.co/book/\(query.isbn)") else { return .notFound }
        do {
            let response = try await client.send(URLRequest(url: url))
            if response.status == 404 { return .notFound }
            guard (200..<300).contains(response.status), let html = String(data: response.data, encoding: .utf8) else { return .failed }
            guard let page = FableExtractor.extract(html: html, pageURL: url.absoluteString),
                BookMatcher.titlesMatch(query.title, page.title), !page.data.isEmpty
            else { return .notFound }
            return .found(page.data)
        } catch {
            if !error.isCancellation { AppLog.network.error("Fable lookup failed: \(error.localizedDescription, privacy: .public)") }
            return .failed
        }
    }
}
