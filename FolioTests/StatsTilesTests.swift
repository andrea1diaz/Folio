import Foundation
import Testing

@testable import Folio

@MainActor
struct StatsTilesTests {
    @Test func emptyStatsSayNoneYetWithAHint() {
        let tiles = StatsTiles.time(ReadingStats(), streak: ReadingStreak())

        #expect(tiles.map(\.value) == ["None yet", "None yet", "None yet", "None yet"])
        #expect(tiles[1].detail == "Read 10 pages to see it")
        #expect(tiles[3].detail == "Read today to start one")
    }

    @Test func daysAreCountedInWords() {
        var stats = ReadingStats()
        stats.readingDays = 1
        stats.reading = BookPace([DayRecord(bookID: UUID(), day: .now, seconds: 3600, pages: 40, progress: 0.1)])

        let tiles = StatsTiles.time(stats, streak: ReadingStreak(current: 3, longest: 1))

        #expect(tiles[1].value == "40")
        #expect(tiles[2].detail == "on 1 day")
        #expect(tiles[3].value == "3 days")
        #expect(tiles[3].detail == "Longest 1 day")
    }
}
