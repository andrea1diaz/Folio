import Foundation
import OSLog

/// Open Library's title and author search, used only to find ISBN-13s: one when the EPUB has none, since Fable and Hardcover
/// look books up by ISBN, and the book's other editions when Fable has nothing for the one it has.
nonisolated struct OpenLibrarySearch: Sendable {
    let client: any HTTPClient

    nonisolated enum ISBNSearch: Equatable, Sendable {
        /// Every edition's ISBN-13, the one to use first.
        case found([String])
        case none
        case failed
    }

    /// The ISBN-13s of the search result that matches the title and authors.
    func findISBNs(title: String, authors: [String]) async -> ISBNSearch {
        var components = URLComponents(string: "https://openlibrary.org/search.json")
        components?.queryItems = [
            URLQueryItem(name: "title", value: BookMatcher.searchTitle(title)),
            URLQueryItem(name: "author", value: authors.first),
            URLQueryItem(name: "fields", value: "title,author_name,isbn"),
            URLQueryItem(name: "limit", value: "10"),
        ].filter { $0.value?.isEmpty == false }
        guard let url = components?.url else { return .none }
        guard let root = await json(from: url) as? [String: Any], let docs = root["docs"] as? [[String: Any]] else { return .failed }
        let candidates = docs.compactMap { doc -> BookMatcher.Candidate? in
            var seen = Set<String>()
            let editions = (doc["isbn"] as? [String] ?? []).compactMap { ISBN.normalized(from: $0) }.filter { seen.insert($0).inserted }
            guard let title = doc["title"] as? String, let isbn = editions.first else { return nil }
            return BookMatcher.Candidate(title: title, authors: doc["author_name"] as? [String] ?? [], isbn: isbn, editions: editions)
        }
        return BookMatcher.bestMatch(title: title, authors: authors, in: candidates).map { .found($0.editions) } ?? .none
    }

    private func json(from url: URL) async -> Any? {
        do {
            let response = try await client.send(URLRequest(url: url))
            guard (200..<300).contains(response.status) else { return nil }
            return try JSONSerialization.jsonObject(with: response.data)
        } catch {
            if !error.isCancellation { AppLog.network.error("Open Library lookup failed: \(error.localizedDescription, privacy: .public)") }
            return nil
        }
    }
}
