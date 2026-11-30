import Foundation
import Observation
import SwiftData
import SwiftUI

/// A book's public data on the details screen: what is stored, shown at once, and a lookup each time the screen opens or
/// the person pulls down. Owned by the screen, so the header and the book info section read the same snapshots.
@Observable
final class BookDataLookup {
    private let client: any HTTPClient
    /// The lookup that is running and its book. It belongs to this object, not to the view task that started it, so a task
    /// cancelled while the screen settles neither drops the answers nor blocks the next caller for that book.
    @ObservationIgnored private var running: (bookID: UUID, task: Task<Bool, Never>)?

    private(set) var snapshots: [BookDataSnapshot] = []
    private(set) var headline = BookHeadline()
    private(set) var agreement: [String] = []
    /// Sources that gave nothing to store this time: a token is missing or refused, or the source couldn't be reached.
    private(set) var notices: [BookDataSource: BookDataOutcome] = [:]
    private(set) var isLoading = false
    /// Hidden when no source found the book, unless a token needs fixing, a source couldn't be reached or a first lookup
    /// is still running.
    private(set) var showsBookInfo = false
    /// No source answered the last lookup and nothing is stored, so the screen can say so instead of waiting.
    private(set) var couldNotReach = false

    init(client: any HTTPClient = URLSessionClient()) {
        self.client = client
    }

    /// Shows what was stored for the book.
    func load(_ book: Book, context: ModelContext) {
        snapshots = BookDataStore.snapshots(for: book.id, context: context)
        headline = BookHeadline(snapshots)
        agreement = BookDataAgreement.shared(snapshots.filter(\.isFound).map { $0.moods + $0.tags })
        updateVisibility()
    }

    private func updateVisibility() {
        let needsAttention = notices.values.contains { $0 == .needsToken || $0 == .tokenRejected || $0 == .failed }
        showsBookInfo = snapshots.contains(where: \.isFound) || needsAttention || (isLoading && snapshots.isEmpty)
        couldNotReach = !isLoading && snapshots.isEmpty && notices.values.contains(.failed)
    }

    /// One lookup per book at a time, shared by every caller. Returns false when no source answered at all.
    @discardableResult
    func refresh(_ book: Book, tokens: any TokenStore, context: ModelContext) async -> Bool {
        if let running, running.bookID == book.id { return await running.task.value }
        let bookID = book.id
        let task = Task {
            let answered = await perform(book, tokens: tokens, context: context)
            if running?.bookID == bookID { running = nil }
            return answered
        }
        running = (bookID, task)
        return await task.value
    }

    private func perform(_ book: Book, tokens: any TokenStore, context: ModelContext) async -> Bool {
        isLoading = true
        updateVisibility()
        defer {
            isLoading = false
            updateVisibility()
        }
        let bookID = book.id
        let firstMatch = !BookDataStore.snapshots(for: bookID, context: context).contains(where: \.isFound)
        let query = BookQuery(title: book.title, authors: book.authors, isbn: book.isbn)
        let results = await BookDataFetcher(client: client, tokens: tokens).fetch(query)
        // The book can be deleted while the sources answer.
        guard !book.isDeleted, book.modelContext != nil else { return false }
        BookDataStore.store(results, for: bookID, context: context)
        if firstMatch { useMatchedTitle(from: results, for: book, context: context) }
        notices = results.filter { [.needsToken, .tokenRejected, .failed].contains($0.value) }
        load(book, context: context)
        return results.values.contains { if case .found = $0 { true } else { $0 == .notFound } }
    }

    /// The first time a source finds the book, its title becomes the source's own, without a series, when that is
    /// shorter: "Book: extra info (series)" becomes "Book". Later lookups leave the title alone, so a rename sticks.
    private func useMatchedTitle(from results: [BookDataSource: BookDataOutcome], for book: Book, context: ModelContext) {
        let matched = BookDataSource.allCases.lazy.compactMap { source -> String? in
            guard case .found(let data) = results[source] else { return nil }
            let title = BookMatcher.shownTitle(fromSource: data.matchedTitle)
            return title.isEmpty ? nil : title
        }.first
        guard let matched, matched.count < book.title.count, BookMatcher.titlesMatch(book.title, matched) else { return }
        BookActions.rename(book, to: matched, context: context)
    }
}

extension EnvironmentValues {
    /// Off in previews, so a preview never reaches the network.
    @Entry var looksUpBookData = true
}
