import Foundation
import OSLog

/// Open Library's title and author search, used only to find an ISBN-13 when the EPUB has none, since Fable and Hardcover
/// look books up by ISBN.
nonisolated struct OpenLibrarySearch: Sendable {
    let client: any HTTPClient

    nonisolated enum ISBNSearch: Equatable, Sendable {
        case found(String)
        case none
        case failed
    }

    /// The ISBN-13 of the search result that matches the title and authors.
    func findISBN(title: String, authors: [String]) async -> ISBNSearch {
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
            guard let title = doc["title"] as? String,
                let isbn = (doc["isbn"] as? [String])?.lazy.compactMap({ ISBN.normalized(from: $0) }).first
            else { return nil }
            return BookMatcher.Candidate(title: title, authors: doc["author_name"] as? [String] ?? [], isbn: isbn)
        }
        return BookMatcher.bestMatch(title: title, authors: authors, in: candidates).map { .found($0.isbn) } ?? .none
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
