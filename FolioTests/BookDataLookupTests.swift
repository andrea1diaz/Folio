import Foundation
import SwiftData
import Testing

@testable import Folio

@MainActor
struct BookDataLookupTests {
    private let container: ModelContainer

    init() throws {
        container = try AppModelContainer.make(inMemory: true)
    }

    /// Answers Fable with a page for `title`, or fails every request. With `holds`, each request waits until `open()`.
    private final class FakeFable: HTTPClient, @unchecked Sendable {
        private let lock = NSLock()
        private let title: String
        private let fails: Bool
        private var isOpen: Bool
        private var waiting: [CheckedContinuation<Void, Never>] = []
        private var watchers: [CheckedContinuation<Void, Never>] = []
        private var count = 0

        init(title: String, fails: Bool = false, holds: Bool = false) {
            self.title = title
            self.fails = fails
            isOpen = !holds
        }

        var requests: Int { lock.withLock { count } }

        /// Lets every waiting and later request through.
        func open() {
            let resumed = lock.withLock {
                isOpen = true
                defer { waiting = [] }
                return waiting
            }
            resumed.forEach { $0.resume() }
        }

        /// Returns once a request has arrived.
        func firstRequest() async {
            await withCheckedContinuation { continuation in
                let arrived = lock.withLock {
                    if count > 0 { return true }
                    watchers.append(continuation)
                    return false
                }
                if arrived { continuation.resume() }
            }
        }

        func send(_ request: URLRequest) async throws -> HTTPResponse {
            let watchers = lock.withLock {
                count += 1
                defer { self.watchers = [] }
                return self.watchers
            }
            watchers.forEach { $0.resume() }
            await withCheckedContinuation { continuation in
                let open = lock.withLock {
                    if isOpen { return true }
                    waiting.append(continuation)
                    return false
                }
                if open { continuation.resume() }
            }
            if fails { throw URLError(.notConnectedToInternet) }
            let html = #"<script type="application/ld+json">{"name":"\#(title)","aggregateRating":{"ratingValue":4.5,"reviewCount":9}}</script>"#
            return HTTPResponse(data: Data(html.utf8), status: 200)
        }
    }

    private struct NoToken: TokenStore {
        func token() -> String? { nil }
        func save(_ token: String) -> Bool { true }
        func remove() {}
    }

    private func book(_ title: String) -> Book {
        let book = Book(title: title)
        book.isbn = "9781649374042"
        container.mainContext.insert(book)
        return book
    }

    @Test func bookInfoHidesWhenNoSourceFoundTheBook() {
        let context = container.mainContext
        let book = book("Unknown")
        BookDataStore.store([.fable: .notFound, .hardcover: .notFound], for: book.id, context: context)
        let lookup = BookDataLookup()

        lookup.load(book, context: context)

        #expect(!lookup.showsBookInfo)
    }

    @Test func bookInfoShowsOnceASourceFoundIt() {
        let context = container.mainContext
        let book = book("Fourth Wing")
        BookDataStore.store([.fable: .found(FetchedBookData(score: 4.5)), .hardcover: .notFound], for: book.id, context: context)
        let lookup = BookDataLookup()

        lookup.load(book, context: context)

        #expect(lookup.showsBookInfo)
    }

    @Test func aFailedLookupKeepsBookInfoAndSaysTheSourcesWereUnreachable() async {
        let book = book("Fourth Wing")
        let lookup = BookDataLookup(client: FakeFable(title: "Fourth Wing", fails: true))

        let answered = await lookup.refresh(book, tokens: NoToken(), context: container.mainContext)

        #expect(!answered)
        #expect(lookup.showsBookInfo)
        #expect(lookup.couldNotReach)
        #expect(lookup.notices[.hardcover] == .needsToken)
    }

    @Test func aCancelledCallerStillStoresTheAnswersAndASecondCallerWaitsForThem() async {
        let context = container.mainContext
        let book = book("Fourth Wing: Special Edition (The Empyrean, #1)")
        let client = FakeFable(title: "Fourth Wing (The Empyrean, #1)", holds: true)
        let lookup = BookDataLookup(client: client)

        let first = Task { await lookup.refresh(book, tokens: NoToken(), context: context) }
        await client.firstRequest()
        first.cancel()
        client.open()
        // The first lookup can't finish before this call starts waiting for it: both run on the main actor.
        let answered = await lookup.refresh(book, tokens: NoToken(), context: context)

        #expect(answered)
        #expect(client.requests == 1)
        #expect(lookup.snapshots.first { $0.source == .fable }?.score == 4.5)
        #expect(book.title == "Fourth Wing")
        #expect(!lookup.isLoading)
    }

    @Test func onlyTheFirstMatchRenamesSoAManualRenameSticks() async {
        let context = container.mainContext
        let book = book("Fourth Wing: Special Edition")
        let lookup = BookDataLookup(client: FakeFable(title: "Fourth Wing"))

        await lookup.refresh(book, tokens: NoToken(), context: context)
        BookActions.rename(book, to: "Fourth Wing: My Copy", context: context)
        await lookup.refresh(book, tokens: NoToken(), context: context)

        #expect(book.title == "Fourth Wing: My Copy")
    }

    @Test func aSubtitleThatIsPartOfTheBooksNameStays() async {
        let book = book("2001: A Space Odyssey")
        let lookup = BookDataLookup(client: FakeFable(title: "2001: A Space Odyssey"))

        await lookup.refresh(book, tokens: NoToken(), context: container.mainContext)

        #expect(book.title == "2001: A Space Odyssey")
    }

    @Test func aTypedTitleSticksWhenANewIsbnIsLookedUpFromScratch() async {
        let context = container.mainContext
        let book = book("Fourth Wing")
        var draft = BookDetailsDraft(book)
        draft.title = "Fourth Wing: Signed"
        draft.isbn = "9781649374172"
        BookActions.updateDetails(of: book, to: draft, context: context)
        let lookup = BookDataLookup(client: FakeFable(title: "Fourth Wing"))

        await lookup.refresh(book, tokens: NoToken(), context: context)

        #expect(book.title == "Fourth Wing: Signed")
        #expect(lookup.snapshots.first { $0.source == .fable }?.isFound == true)
    }

    @Test func aLookupForTheOldIsbnIsDroppedAndTheNewOneRuns() async {
        let context = container.mainContext
        let book = book("Fourth Wing")
        let client = FakeFable(title: "Fourth Wing", holds: true)
        let lookup = BookDataLookup(client: client)

        let first = Task { await lookup.refresh(book, tokens: NoToken(), context: context) }
        await client.firstRequest()
        var draft = BookDetailsDraft(book)
        draft.isbn = "9781649374172"
        BookActions.updateDetails(of: book, to: draft, context: context)
        let second = Task { await lookup.refresh(book, tokens: NoToken(), context: context) }
        client.open()

        #expect(await first.value == false)
        #expect(await second.value)
        #expect(client.requests == 2)
        #expect(lookup.snapshots.first { $0.source == .fable }?.isFound == true)
    }
}
