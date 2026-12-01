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

    private static let bookFields = "title slug rating ratings_count description cached_tags"
    private static let editionsQuery = """
        query($isbns: [String!]!) { editions(where: {isbn_13: {_in: $isbns}}, limit: 10) { book { \(bookFields) } } }
        """
    private static let slugQuery = """
        query($slug: String!) { books(where: {slug: {_eq: $slug}}, limit: 1) { \(bookFields) } }
        """
    private static let pagePrefix = "https://hardcover.app/books/"

    /// The book page it was found on last time comes first, then its ISBN.
    func fetch(_ query: BookQuery, page: String? = nil) async -> BookDataOutcome {
        if let slug = page.flatMap(Self.slug) {
            let outcome = await send(Self.slugQuery, variables: ["slug": slug], title: query.title)
            if outcome != .notFound { return outcome }
        }
        return await fetch(query, isbns: [query.isbn])
    }

    /// Every ISBN in one request, the first edition whose book has the library's title kept.
    func fetch(_ query: BookQuery, isbns: [String]) async -> BookDataOutcome {
        guard tokens.token()?.isEmpty == false else { return .needsToken }
        let isbns = isbns.filter { $0.count == 13 }
        guard !isbns.isEmpty else { return .notFound }
        return await send(Self.editionsQuery, variables: ["isbns": isbns], title: query.title)
    }

    private static func slug(_ page: String) -> String? {
        guard page.hasPrefix(pagePrefix) else { return nil }
        let slug = String(page.dropFirst(pagePrefix.count))
        return slug.isEmpty ? nil : slug
    }

    private func send(_ query: String, variables: [String: Any], title: String) async -> BookDataOutcome {
        guard let token = tokens.token(), !token.isEmpty else { return .needsToken }
        guard let url = URL(string: "https://api.hardcover.app/v1/graphql") else { return .notFound }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue(token.hasPrefix("Bearer ") ? token : "Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        guard let body = try? JSONSerialization.data(withJSONObject: ["query": query, "variables": variables]) else { return .failed }
        request.httpBody = body
        do {
            let response = try await client.send(request)
            if response.status == 401 || response.status == 403 { return .tokenRejected }
            guard (200..<300).contains(response.status) else { return .failed }
            return Self.parse(response.data, title: title)
        } catch {
            if !error.isCancellation { AppLog.network.error("Hardcover lookup failed: \(error.localizedDescription, privacy: .public)") }
            return .failed
        }
    }

    /// The first book whose title matches the library's, from editions or from a book found by its slug: an EPUB can carry
    /// another book's ISBN.
    static func parse(_ data: Data, title: String) -> BookDataOutcome {
        guard let root = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] else { return .failed }
        if root["errors"] != nil { return .failed }
        let answer = root["data"] as? [String: Any]
        let books = (answer?["editions"] as? [[String: Any]])?.compactMap { $0["book"] as? [String: Any] } ?? answer?["books"] as? [[String: Any]] ?? []
        guard let book = books.first(where: { ($0["title"] as? String).map { BookMatcher.titlesMatch(title, $0) } ?? false }),
            let found = book["title"] as? String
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
