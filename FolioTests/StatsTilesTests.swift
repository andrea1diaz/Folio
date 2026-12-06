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

    @Test func theFavouriteDayIsNamedWithItsTime() {
        var stats = ReadingStats()
        let calendar = Calendar(identifier: .gregorian)

        #expect(StatsTiles.reads(stats, calendar: calendar)[2].value == "None yet")
        stats.favoriteWeekday = FavoriteWeekday(weekday: 1, seconds: 7200)
        let tile = StatsTiles.reads(stats, calendar: calendar)[2]
        #expect(tile.value == calendar.weekdaySymbols[0])
        #expect(tile.detail.hasSuffix("read in all"))
    }
}
