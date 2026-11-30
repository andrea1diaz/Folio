import Foundation
import SwiftData
import Testing

@testable import Folio

@MainActor
struct ImportSessionTests {
    private final class BundleToken {}

    private let container: ModelContainer
    private let storage = LibraryStorage(root: FileManager.default.temporaryDirectory.appendingPathComponent("ImportSessionTests-\(UUID().uuidString)"))

    init() throws {
        container = try AppModelContainer.make(inMemory: true)
    }

    /// Answers every Fable request with a page for `title` and counts the requests.
    private final class FakeFable: HTTPClient, @unchecked Sendable {
        private let lock = NSLock()
        private let title: String
        private var count = 0

        init(title: String) {
            self.title = title
        }

        var requests: Int { lock.withLock { count } }

        func send(_ request: URLRequest) async throws -> HTTPResponse {
            lock.withLock { count += 1 }
            let html = #"<script type="application/ld+json">{"name":"\#(title)","aggregateRating":{"ratingValue":4.5,"reviewCount":9}}</script>"#
            return HTTPResponse(data: Data(html.utf8), status: 200)
        }
    }

    private struct NoToken: TokenStore {
        func token() -> String? { nil }
        func save(_ token: String) -> Bool { true }
        func remove() {}
    }

    private func fixture() throws -> URL {
        try #require(Bundle(for: BundleToken.self).url(forResource: "minimal", withExtension: "epub"))
    }

    @Test func aNewBookIsLookedUpOnceItIsImported() async throws {
        let context = container.mainContext
        defer { try? FileManager.default.removeItem(at: storage.root) }
        let session = ImportSession(client: FakeFable(title: "Test Book"), tokens: NoToken())

        await session.importFiles([try fixture()], context: context, storage: storage)

        let book = try #require(try context.fetch(FetchDescriptor<Book>()).first)
        let fable = BookDataStore.snapshots(for: book.id, context: context).first { $0.source == .fable }
        #expect(fable?.score == 4.5)
        #expect(!session.isImporting)
    }

    @Test func aDuplicateIsNotLookedUpAgain() async throws {
        let context = container.mainContext
        defer { try? FileManager.default.removeItem(at: storage.root) }
        let client = FakeFable(title: "Test Book")
        let session = ImportSession(client: client, tokens: NoToken())
        await session.importFiles([try fixture()], context: context, storage: storage)
        let afterFirst = client.requests

        await session.importFiles([try fixture()], context: context, storage: storage)

        #expect(afterFirst > 0)
        #expect(client.requests == afterFirst)
    }
}
