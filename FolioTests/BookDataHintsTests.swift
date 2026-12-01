import Foundation
import Testing

@testable import Folio

@MainActor
struct BookDataHintsTests {
    private let now = Date(timeIntervalSince1970: 1_000_000_000)

    private func snapshot(_ source: BookDataSource, url: String? = nil, daysAgo: Double = 0) -> BookDataSnapshot {
        let data = url.map { FetchedBookData(sourceURL: $0) }
        return BookDataSnapshot(bookID: UUID(), source: source, data: data, fetchedAt: now.addingTimeInterval(-daysAgo * 24 * 3600))
    }

    @Test func aFoundBookGivesItsPage() {
        let hints = BookDataHints([snapshot(.fable, url: "https://fable.co/book/x")], thorough: false, now: now)

        #expect(hints.pages == [.fable: "https://fable.co/book/x"])
        #expect(hints.recentMisses.isEmpty)
    }

    @Test func aMissThisWeekSkipsTheOtherEditions() {
        let hints = BookDataHints([snapshot(.hardcover, daysAgo: 2)], thorough: false, now: now)

        #expect(hints.recentMisses == [.hardcover])
    }

    @Test func anOlderMissIsSearchedAgain() {
        #expect(BookDataHints([snapshot(.hardcover, daysAgo: 8)], thorough: false, now: now).recentMisses.isEmpty)
    }

    @Test func aThoroughLookupForgetsTheMissesButKeepsThePages() {
        let hints = BookDataHints([snapshot(.hardcover, daysAgo: 1), snapshot(.fable, url: "https://fable.co/book/x")], thorough: true, now: now)

        #expect(hints.recentMisses.isEmpty)
        #expect(hints.pages[.fable] == "https://fable.co/book/x")
    }
}
