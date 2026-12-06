import Foundation
import Testing

@testable import Folio

@MainActor
struct StatsPeriodTextTests {
    private let now = Calendar(identifier: .gregorian).date(from: DateComponents(year: 2026, month: 6, day: 1))!

    @Test func thisYearIsNamedAndMarked() {
        let text = StatsPeriodText(.year(2026), now: now, calendar: Calendar(identifier: .gregorian))

        #expect(text.isYear)
        #expect(text.isThisYear)
        #expect(text.name == "in 2026")
        #expect(text.recapTitle == "My reading in 2026")
    }

    @Test func anEarlierYearIsNotThisYear() {
        #expect(!StatsPeriodText(.year(2025), now: now, calendar: Calendar(identifier: .gregorian)).isThisYear)
    }

    @Test func allTimeHasNoYear() {
        let text = StatsPeriodText(.all, now: now)

        #expect(!text.isYear)
        #expect(text.name == "all time")
        #expect(text.recapTitle == "My reading so far")
        #expect(StatsPeriodText.chipTitle(.all) == "All time")
        #expect(StatsPeriodText.chipTitle(.year(2026)) == "2026")
    }
}
