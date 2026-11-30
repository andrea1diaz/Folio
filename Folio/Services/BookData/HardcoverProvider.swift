import Foundation
import OSLog

/// Hardcover's GraphQL API, with the token the person pasted in Settings.
nonisolated struct HardcoverProvider: Sendable {
    let client: any HTTPClient
    let tokens: any TokenStore

    private static let tagLimit = 12
    private static let moodLimit = 8
    private static let warningGroup = "Content Warning"
    private static let moodGroup = "Mood"
    private typealias Entry = (group: String, name: String, count: Int)

    private static let query = """
        query($isbn: String!) { editions(where: {isbn_13: {_eq: $isbn}}, limit: 1) { book { title slug rating ratings_count description cached_tags } } }
        """

    func fetch(_ query: BookQuery) async -> BookDataOutcome {
        guard let token = tokens.token(), !token.isEmpty else { return .needsToken }
        guard query.isbn.count == 13, let url = URL(string: "https://api.hardcover.app/v1/graphql") else { return .notFound }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue(token.hasPrefix("Bearer ") ? token : "Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        guard let body = try? JSONSerialization.data(withJSONObject: ["query": Self.query, "variables": ["isbn": query.isbn]]) else {
            return .failed
        }
        request.httpBody = body
        do {
            let response = try await client.send(request)
            if response.status == 401 || response.status == 403 { return .tokenRejected }
            guard (200..<300).contains(response.status) else { return .failed }
            return Self.parse(response.data, title: query.title)
        } catch {
            if !error.isCancellation { AppLog.network.error("Hardcover lookup failed: \(error.localizedDescription, privacy: .public)") }
            return .failed
        }
    }

    /// The edition's book, when its title matches the library's: an EPUB can carry another book's ISBN.
    static func parse(_ data: Data, title: String) -> BookDataOutcome {
        guard let root = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] else { return .failed }
        if root["errors"] != nil { return .failed }
        guard let editions = (root["data"] as? [String: Any])?["editions"] as? [[String: Any]],
            let book = editions.first?["book"] as? [String: Any], let found = book["title"] as? String,
            BookMatcher.titlesMatch(title, found)
        else { return .notFound }
        var result = FetchedBookData()
        result.matchedTitle = found
        if let slug = book["slug"] as? String { result.sourceURL = "https://hardcover.app/books/\(slug)" }
        result.score = (book["rating"] as? NSNumber)?.doubleValue
        result.ratingsCount = (book["ratings_count"] as? NSNumber)?.intValue
        result.synopsis = (book["description"] as? String).map(HTMLText.plain) ?? ""
        let groups = book["cached_tags"] as? [String: [[String: Any]]] ?? [:]
        let entries = groups.flatMap { group, tags in
            tags.compactMap { tag -> Entry? in
                guard let name = tag["tag"] as? String else { return nil }
                return (group, name, (tag["count"] as? NSNumber)?.intValue ?? 0)
            }
        }
        result.warnings = mostVoted(entries.filter { $0.group == warningGroup }).map { ContentWarning(name: $0.name, count: $0.count) }
        result.moods = ranked(entries.filter { $0.group == moodGroup }, limit: moodLimit).map(\.sentenceCased)
        result.tags = ranked(entries.filter { $0.group != warningGroup && $0.group != moodGroup }, limit: tagLimit)
        return result.isEmpty ? .notFound : .found(result)
    }

    /// Most voted first, ties by name.
    private static func mostVoted(_ entries: [Entry]) -> [Entry] {
        entries.sorted { ($0.count, $1.name) > ($1.count, $0.name) }
    }

    /// The names of the most voted entries, each once whatever its case.
    private static func ranked(_ entries: [Entry], limit: Int) -> [String] {
        var seen = Set<String>()
        return mostVoted(entries).map(\.name).filter { seen.insert($0.lowercased()).inserted }.prefix(limit).map { $0 }
    }
}
