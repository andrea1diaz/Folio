import Foundation
import OSLog

/// Fable's public book page, found by ISBN-13, or by Kindle ASIN for books Fable lists only by it, read without an account.
nonisolated struct FableProvider: Sendable {
    let client: any HTTPClient

    /// The page the book was found on last time comes first, then its ISBN and ASIN.
    func fetch(_ query: BookQuery, page: String? = nil) async -> BookDataOutcome {
        let ids = [query.isbn.count == 13 ? query.isbn : "", query.asin].filter { !$0.isEmpty }
        let urls = [page.flatMap(Self.fableURL)].compactMap { $0 } + ids.compactMap { URL(string: "https://fable.co/book/\($0)") }
        for url in urls {
            let outcome = await fetch(url, title: query.title)
            if outcome != .notFound { return outcome }
        }
        return .notFound
    }

    private static func fableURL(_ page: String) -> URL? {
        URL(string: page).flatMap { $0.host == "fable.co" && $0.scheme == "https" ? $0 : nil }
    }

    private func fetch(_ url: URL, title: String) async -> BookDataOutcome {
        do {
            let response = try await client.send(URLRequest(url: url))
            if response.status == 404 { return .notFound }
            guard (200..<300).contains(response.status), let html = String(data: response.data, encoding: .utf8) else { return .failed }
            guard let page = FableExtractor.extract(html: html, pageURL: url.absoluteString),
                BookMatcher.titlesMatch(title, page.title), !page.data.isEmpty
            else { return .notFound }
            return .found(page.data)
        } catch {
            if !error.isCancellation { AppLog.network.error("Fable lookup failed: \(error.localizedDescription, privacy: .public)") }
            return .failed
        }
    }
}
