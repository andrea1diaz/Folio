import Foundation
import Observation
import SwiftData
import SwiftUI

/// A book's public data on the details screen: what is stored, shown at once, and a lookup each time the screen opens or
/// the person pulls down. Owned by the screen, so the header and the book info section read the same snapshots.
@Observable
final class BookDataLookup {
    private(set) var snapshots: [BookDataSnapshot] = []
    private(set) var headline = BookHeadline()
    private(set) var agreement: [String] = []
    /// Sources that gave nothing to store this time: a token is missing or refused, or the source couldn't be reached.
    private(set) var notices: [BookDataSource: BookDataOutcome] = [:]
    private(set) var isLoading = false

    /// Shows what was stored for the book.
    func load(_ book: Book, context: ModelContext) {
        snapshots = BookDataStore.snapshots(for: book.id, context: context)
        headline = BookHeadline(snapshots)
        agreement = BookDataAgreement.shared(snapshots.filter(\.isFound).map { $0.moods + $0.tags })
    }

    /// Asks every source again and stores what they answer. Returns false when no source answered at all.
    @discardableResult
    func refresh(_ book: Book, tokens: any TokenStore, context: ModelContext) async -> Bool {
        guard !isLoading else { return true }
        isLoading = true
        defer { isLoading = false }
        let query = BookQuery(title: book.title, authors: book.authors, isbn: book.isbn)
        let results = await BookDataFetcher(tokens: tokens).fetch(query)
        guard !Task.isCancelled else { return true }
        BookDataStore.store(results, for: book.id, context: context)
        load(book, context: context)
        notices = results.filter { [.needsToken, .tokenRejected, .failed].contains($0.value) }
        return results.values.contains { if case .found = $0 { true } else { $0 == .notFound } }
    }
}

extension EnvironmentValues {
    /// Off in previews, so a preview never reaches the network.
    @Entry var looksUpBookData = true
}
