import Foundation
import Testing

@testable import Folio

@MainActor
struct BookPaceTests {
    private func day(seconds: Int, pages: Int, progress: Double) -> DayRecord {
        DayRecord(bookID: UUID(), day: .now, seconds: seconds, pages: pages, progress: progress)
    }

    @Test func paceIsPagesAnHour() {
        let pace = BookPace([day(seconds: 1800, pages: 15, progress: 0.05), day(seconds: 1800, pages: 25, progress: 0.05)])

        #expect(pace.pagesPerHour == 40)
    }

    @Test func aFewPagesGiveNoPaceYet() {
        #expect(BookPace([day(seconds: 60, pages: 9, progress: 0.01)]).pagesPerHour == nil)
        #expect(BookPace([]).pagesPerHour == nil)
    }

    @Test func timeLeftFollowsTheBooksPace() {
        let pace = BookPace([day(seconds: 3600, pages: 40, progress: 0.25)])

        #expect(pace.secondsLeft(at: 0.5) == 7200)
        #expect(pace.secondsLeft(at: 1) == nil)
        #expect(BookPace([day(seconds: 3600, pages: 19, progress: 0.25)]).secondsLeft(at: 0.5) == nil)
    }
}
