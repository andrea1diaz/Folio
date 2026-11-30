import Foundation
import Testing

@testable import Folio

struct BookDataProvidersTests {
    private final class BundleToken {}

    private func fixture(_ name: String) throws -> String {
        let url = try #require(Bundle(for: BundleToken.self).url(forResource: name, withExtension: "html"))
        return try String(contentsOf: url, encoding: .utf8)
    }

    /// Answers by URL, and records what was asked.
    private final class FakeClient: HTTPClient, @unchecked Sendable {
        var answers: [(match: String, response: HTTPResponse)] = []
        var error: Error?
        private(set) var requests: [URLRequest] = []

        func answer(_ match: String, _ body: String, status: Int = 200) {
            answers.append((match, HTTPResponse(data: Data(body.utf8), status: status)))
        }

        func send(_ request: URLRequest) async throws -> HTTPResponse {
            requests.append(request)
            if let error { throw error }
            let url = request.url?.absoluteString ?? ""
            return answers.first { url.contains($0.match) }?.response ?? HTTPResponse(data: Data(), status: 404)
        }
    }

    private struct MemoryTokens: TokenStore {
        var value: String?
        func token() -> String? { value }
        func save(_ token: String) -> Bool { true }
        func remove() {}
    }

    private let wing = BookQuery(title: "Fourth Wing", authors: ["Rebecca Yarros"], isbn: "9781649374042")

    @Test func fableExtractorReadsScoreSpiceWarningsAndTags() throws {
        let page = try #require(FableExtractor.extract(html: try fixture("fable-fourth-wing"), pageURL: "https://fable.co/book/x"))

        #expect(page.title == "Fourth Wing (The Empyrean, #1)")
        #expect(page.data.score == 4.548)
        #expect(page.data.ratingsCount == 79153)
        #expect(page.data.spice == "Spicy")
        #expect(page.data.spiceDetail == "Open-door romance. Some explicit descriptions of intimate scenes")
        #expect(page.data.warnings.map(\.name) == ["death", "violence", "war violence", "explicit sexual content"])
        #expect(page.data.warnings.last?.count == 1130)
        #expect(page.data.tags == ["Adventurous", "Moving", "Fantasy", "Romance"])
        #expect(page.data.sourceURL.hasSuffix("9781649374080"))
    }

    @Test func fablePageWithoutTheMarkersGivesNoSpiceOrTags() throws {
        let html = #"<script type="application/ld+json">{"name":"X","aggregateRating":{"ratingValue":3.0,"reviewCount":2}}</script><p>Hello</p>"#
        let page = try #require(FableExtractor.extract(html: html, pageURL: ""))

        #expect(page.data.score == 3.0)
        #expect(page.data.spice.isEmpty && page.data.tags.isEmpty && page.data.warnings.isEmpty)
        #expect(FableExtractor.extract(html: "<p>no json</p>", pageURL: "") == nil)
    }

    @Test func fableProviderFindsTheBookAndRejectsAnotherOne() async throws {
        let client = FakeClient()
        client.answer("fable.co", try fixture("fable-fourth-wing"))

        guard case .found(let data) = await FableProvider(client: client).fetch(wing) else {
            Issue.record("expected data")
            return
        }
        #expect(data.score == 4.548)
        let other = BookQuery(title: "Iron Flame", authors: [], isbn: wing.isbn)
        #expect(await FableProvider(client: client).fetch(other) == .notFound)
    }

    @Test func fableProviderReportsNotFoundAndFailure() async {
        let client = FakeClient()
        #expect(await FableProvider(client: client).fetch(wing) == .notFound)
        client.answer("fable.co", "oops", status: 500)
        #expect(await FableProvider(client: client).fetch(wing) == .failed)
        #expect(await FableProvider(client: client).fetch(BookQuery(title: "A", authors: [], isbn: "")) == .notFound)
        client.error = URLError(.timedOut)
        #expect(await FableProvider(client: client).fetch(wing) == .failed)
    }

    @Test func openLibraryGivesCleanedSubjects() async {
        let client = FakeClient()
        client.answer(
            "api/books",
            #"{"ISBN:9781649374042":{"url":"http://openlibrary.org/books/OL1M","subjects":[{"name":"Fantasy"},{"name":"fantasy"},{"name":"Open Library Staff Picks"},{"name":"nyt:best-sellers"},{"name":"Dragons"}]}}"#
        )

        let outcome = await OpenLibraryProvider(client: client).fetch(wing)

        guard case .found(let data) = outcome else {
            Issue.record("expected data")
            return
        }
        #expect(data.tags == ["Fantasy", "Dragons"])
        #expect(data.score == nil)
        client.answers = []
        client.answer("api/books", "{}")
        #expect(await OpenLibraryProvider(client: client).fetch(wing) == .notFound)
    }

    @Test func openLibrarySearchPicksTheMatchingBooksISBN() async {
        let client = FakeClient()
        client.answer(
            "search.json",
            #"{"docs":[{"title":"Fourth Wing: The Graphic Novel","author_name":["Other"],"isbn":["9781649374042"]},{"title":"Fourth Wing","author_name":["Rebecca Yarros"],"isbn":["1649374046","9781649374042"]}]}"#
        )

        let isbn = await OpenLibraryProvider(client: client).findISBN(title: "Fourth Wing", authors: ["Rebecca Yarros"])

        #expect(isbn == .found("9781649374042"))
    }

    @Test func hardcoverParsesScoreTagsAndWarnings() {
        let json = """
            {"data":{"editions":[{"book":{"slug":"fourth-wing","rating":4.31,"ratings_count":1200,
            "cached_tags":{"Genre":[{"tag":"Fantasy","count":50},{"tag":"Romance","count":80}],
            "Mood":[{"tag":"tense","count":12},{"tag":"dark","count":30}],
            "Content Warning":[{"tag":"Violence","count":9},{"tag":"Death","count":20}]}}}]}}
            """
        guard case .found(let data) = HardcoverProvider.parse(Data(json.utf8)) else {
            Issue.record("expected data")
            return
        }
        #expect(data.score == 4.31)
        #expect(data.ratingsCount == 1200)
        #expect(data.tags == ["Romance", "Fantasy"])
        #expect(data.moods == ["Dark", "Tense"])
        #expect(data.warnings.map(\.name) == ["Death", "Violence"])
        #expect(data.sourceURL == "https://hardcover.app/books/fourth-wing")
        #expect(HardcoverProvider.parse(Data(#"{"data":{"editions":[]}}"#.utf8)) == .notFound)
        #expect(HardcoverProvider.parse(Data(#"{"errors":[{}]}"#.utf8)) == .failed)
    }

    @Test func hardcoverAsksForATokenAndSendsItAsBearer() async {
        let client = FakeClient()
        client.answer("hardcover", #"{"data":{"editions":[]}}"#)
        #expect(await HardcoverProvider(client: client, tokens: MemoryTokens()).fetch(wing) == .needsToken)
        #expect(client.requests.isEmpty)

        _ = await HardcoverProvider(client: client, tokens: MemoryTokens(value: "abc")).fetch(wing)
        #expect(client.requests.first?.value(forHTTPHeaderField: "Authorization") == "Bearer abc")

        client.answers = []
        client.answer("hardcover", "no", status: 401)
        #expect(await HardcoverProvider(client: client, tokens: MemoryTokens(value: "abc")).fetch(wing) == .tokenRejected)
    }

    @Test func fetcherAsksEverySourceAndFindsAnISBNWhenThereIsNone() async throws {
        let client = FakeClient()
        client.answer("search.json", #"{"docs":[{"title":"Fourth Wing","author_name":["Rebecca Yarros"],"isbn":["9781649374042"]}]}"#)
        client.answer("fable.co", try fixture("fable-fourth-wing"))
        client.answer("api/books", #"{"ISBN:9781649374042":{"subjects":[{"name":"Dragons"}]}}"#)
        let fetcher = BookDataFetcher(client: client, tokens: MemoryTokens())

        let results = await fetcher.fetch(BookQuery(title: "Fourth Wing", authors: ["Rebecca Yarros"], isbn: ""))

        #expect(results.count == 3)
        #expect(results[.hardcover] == .needsToken)
        if case .found = results[.fable] {} else { Issue.record("Fable should be found") }
        if case .found = results[.openLibrary] {} else { Issue.record("Open Library should be found") }
    }

    @Test func fetcherAsksOnlyTheSourcesNamed() async {
        let client = FakeClient()
        client.answer("hardcover", #"{"data":{"editions":[]}}"#)

        let results = await BookDataFetcher(client: client, tokens: MemoryTokens(value: "t")).fetch(wing, from: [.hardcover])

        #expect(results == [.hardcover: .notFound])
        #expect(client.requests.allSatisfy { $0.url?.host() == "api.hardcover.app" })
        #expect(client.requests.count == 1)
    }

    @Test func fetcherWithoutAnyISBNFindsNothing() async {
        let client = FakeClient()
        client.answer("search.json", #"{"docs":[]}"#)
        let results = await BookDataFetcher(client: client, tokens: MemoryTokens(value: "t")).fetch(
            BookQuery(title: "Unknown", authors: [], isbn: ""))

        #expect(results[.fable] == .notFound)
        #expect(results[.openLibrary] == .notFound)
        #expect(results[.hardcover] == .notFound)
    }

    @Test func aFailedISBNSearchFailsEverySourceInsteadOfSayingNotFound() async {
        let client = FakeClient()
        client.error = URLError(.notConnectedToInternet)

        let results = await BookDataFetcher(client: client, tokens: MemoryTokens(value: "t")).fetch(
            BookQuery(title: "Fourth Wing", authors: [], isbn: ""))

        #expect(results.values.allSatisfy { $0 == .failed })
        #expect(results.count == 3)
    }

    @Test func hardcoverDropsDuplicateTagsAndOrdersTiesByName() {
        let json = """
            {"data":{"editions":[{"book":{"slug":"x","rating":4,
            "cached_tags":{"Genre":[{"tag":"Fantasy","count":5},{"tag":"Romance","count":5}],
            "Tag":[{"tag":"fantasy","count":5},{"tag":"Dragons","count":5}],
            "Mood":[{"tag":"Dark","count":3},{"tag":"dark","count":3},{"tag":"Adventurous","count":3}]}}}]}}
            """
        guard case .found(let data) = HardcoverProvider.parse(Data(json.utf8)) else {
            Issue.record("expected data")
            return
        }
        #expect(data.tags == ["Dragons", "Fantasy", "Romance"])
        #expect(data.moods == ["Adventurous", "Dark"])
    }

    @Test func hardcoverKeepsTheEightMostVotedMoodsEvenWithoutOtherData() {
        let moods = (1...10).map { #"{"tag":"mood\#($0)","count":\#($0)}"# }.joined(separator: ",")
        let json = #"{"data":{"editions":[{"book":{"slug":"x","cached_tags":{"Mood":["# + moods + "]}}}]}}"
        guard case .found(let data) = HardcoverProvider.parse(Data(json.utf8)) else {
            Issue.record("expected data")
            return
        }
        #expect(data.moods == (3...10).reversed().map { "Mood\($0)" })
        #expect(data.tags.isEmpty)
    }

    @Test func fableDecodesAmpersandsLastAndStopsSpiceWithoutWarnings() throws {
        let html = """
            <script type="application/ld+json">{"name":"X","aggregateRating":{"ratingValue":4.0,"reviewCount":9}}</script>
            <p>Tom &amp;lt; Jerry</p><span>Most readers rated this</span><span>Mild</span><span>Kisses only</span>
            <span>Closed door</span><span>Unrelated line one</span><h2>Books Similar to X</h2>
            """
        let page = try #require(FableExtractor.extract(html: html, pageURL: ""))

        #expect(page.data.spice == "Mild")
        #expect(page.data.spiceDetail == "Kisses only. Closed door")
        #expect(page.data.warnings.isEmpty)
    }
}
