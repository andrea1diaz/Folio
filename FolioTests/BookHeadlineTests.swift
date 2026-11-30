import Foundation
import Testing

@testable import Folio

@MainActor
struct BookHeadlineTests {
    private func snapshot(_ source: BookDataSource, tags: [String] = [], score: Double? = nil, count: Int? = nil, synopsis: String = "")
        -> BookDataSnapshot
    {
        var data = FetchedBookData(sourceURL: "https://example.com", score: score, ratingsCount: count)
        data.tags = tags
        data.synopsis = synopsis
        return BookDataSnapshot(bookID: UUID(), source: source, data: data)
    }

    @Test func categoriesTakeHardcoverFirstAndSkipRepeats() {
        let headline = BookHeadline([
            snapshot(.fable, tags: ["fantasy", "Romance", "Moving"]), snapshot(.hardcover, tags: ["Fantasy"]),
        ])

        #expect(headline.categories == ["Fantasy", "Romance", "Moving"])
    }

    @Test func theRatingWithTheMostReadersLeads() {
        let headline = BookHeadline([
            snapshot(.hardcover, score: 4.3, count: 1200), snapshot(.fable, score: 4.5, count: 79153, synopsis: "A war college."),
        ])

        #expect(headline.rating == BookHeadline.Rating(score: 4.5, count: 79153, source: .fable))
        #expect(headline.synopsis == "A war college.")
        #expect(headline.synopsisSource == .fable)
        #expect(headline.hasSnapshots)
    }

    @Test func nothingFetchedGivesAnEmptyHeadline() {
        let missing = BookDataSnapshot(bookID: UUID(), source: .fable, data: nil, fetchedAt: .now)

        #expect(BookHeadline([]) == BookHeadline())
        #expect(BookHeadline([missing]).hasSnapshots)
        #expect(BookHeadline([missing]).synopsisSource == nil)
        #expect(BookHeadline([missing]).rating == nil)
    }

    @Test func hardcoverGivesTheSynopsisWhenFableHasNone() {
        let headline = BookHeadline([snapshot(.fable, synopsis: ""), snapshot(.hardcover, synopsis: "Dragons and a war college.")])

        #expect(headline.synopsis == "Dragons and a war college.")
        #expect(headline.synopsisSource == .hardcover)
    }
}
