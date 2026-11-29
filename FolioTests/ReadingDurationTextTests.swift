import Foundation
import Testing

@testable import Folio

@MainActor
struct ReadingDurationTextTests {
    private let english = Locale(identifier: "en_US")

    @Test func timeIsRoundedToTheMinuteWithAOneMinuteFloor() {
        #expect(ReadingDurationText.short(0, locale: english) == "0 min")
        #expect(ReadingDurationText.short(20, locale: english) == "1 min")
        #expect(ReadingDurationText.short(89, locale: english) == "1 min")
        #expect(ReadingDurationText.short(90, locale: english) == "2 min")
        #expect(ReadingDurationText.short(12_000, locale: english) == "3 hr, 20 min")
    }

    @Test func spokenTimeUsesWholeWords() {
        #expect(ReadingDurationText.spoken(12_000, locale: english) == "3 hours, 20 minutes")
    }

    @Test func paceAndTimePerPage() {
        #expect(ReadingDurationText.pace(37.6) == "38 pages an hour")
        #expect(ReadingDurationText.perPage(40, locale: english) == "1 min, 30 sec a page")
    }
}
