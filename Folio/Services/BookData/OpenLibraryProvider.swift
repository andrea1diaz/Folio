import Foundation
import OSLog

/// Open Library: subjects for an ISBN, and a title and author search that finds an ISBN-13 when the EPUB has none.
nonisolated struct OpenLibraryProvider: Sendable {
    let client: any HTTPClient

    private static let subjectLimit = 12

    func fetch(_ query: BookQuery) async -> BookDataOutcome {
        guard query.isbn.count == 13,
            let url = URL(string: "https://openlibrary.org/api/books?bibkeys=ISBN:\(query.isbn)&format=json&jscmd=data")
        else { return .notFound }
        guard let object = await json(from: url) else { return .failed }
        guard let book = (object as? [String: Any])?["ISBN:\(query.isbn)"] as? [String: Any] else { return .notFound }
        let subjects = (book["subjects"] as? [[String: Any]] ?? []).compactMap { $0["name"] as? String }
        var data = FetchedBookData(sourceURL: book["url"] as? String ?? "")
        data.tags = Self.cleaned(subjects)
        return data.isEmpty ? .notFound : .found(data)
    }

    nonisolated enum ISBNSearch: Equatable, Sendable {
        case found(String)
        case none
        case failed
    }

    /// The ISBN-13 of the search result that matches the title and authors.
    func findISBN(title: String, authors: [String]) async -> ISBNSearch {
        var components = URLComponents(string: "https://openlibrary.org/search.json")
        components?.queryItems = [
            URLQueryItem(name: "title", value: title),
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

    /// Open Library's own bookkeeping subjects are not about the book.
    static func cleaned(_ subjects: [String]) -> [String] {
        var seen = Set<String>()
        let kept =
            subjects
            .filter { !$0.localizedCaseInsensitiveContains("open library") && !$0.lowercased().hasPrefix("nyt:") }
            .filter { seen.insert($0.lowercased()).inserted }
        return Array(kept.prefix(subjectLimit))
    }
}
