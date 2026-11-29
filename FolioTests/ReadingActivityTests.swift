import Foundation
import SwiftData
import Testing

@testable import Folio

@MainActor
struct ReadingActivityTests {
    private let start = Date(timeIntervalSinceReferenceDate: 800_000_000)

    private func at(_ seconds: TimeInterval) -> Date {
        start.addingTimeInterval(seconds)
    }

    @Test func timeBetweenPagesCounts() {
        var activity = ReadingActivity()
        activity.resume(at: at(0))
        activity.pageChanged(position: 10, progress: 0.10, at: at(5))
        activity.pageChanged(position: 11, progress: 0.11, at: at(65))
        activity.pageChanged(position: 12, progress: 0.12, at: at(125))

        let taken = activity.take()
        #expect(taken.seconds == 125)
        #expect(taken.pages == 2)
        #expect(abs(taken.progress - 0.02) < 0.0001)
    }

    @Test func aPageLeftOpenCountsOnlyUpToTheIdleLimit() {
        var activity = ReadingActivity()
        activity.resume(at: at(0))
        activity.pageChanged(position: 1, progress: 0, at: at(0))
        activity.pageChanged(position: 2, progress: 0.01, at: at(3600))

        #expect(activity.take().seconds == Int(ReadingActivity.idleLimit))
    }

    @Test func pausedTimeDoesNotCount() {
        var activity = ReadingActivity()
        activity.resume(at: at(0))
        activity.pause(at: at(60))
        activity.resume(at: at(1000))
        activity.pause(at: at(1030))

        #expect(activity.take().seconds == 90)
    }

    @Test func jumpsAndBackwardMovesAreNotPagesRead() {
        var activity = ReadingActivity()
        activity.pageChanged(position: 10, progress: 0.1, at: at(0))
        activity.pageChanged(position: 200, progress: 0.6, at: at(10))
        activity.pageChanged(position: 213, progress: 0.62, at: at(15))
        activity.pageChanged(position: 199, progress: 0.59, at: at(20))
        activity.pageChanged(position: 203, progress: 0.61, at: at(30))

        let taken = activity.take()
        #expect(taken.pages == 4)
        #expect(abs(taken.progress - 0.02) < 0.0001)
    }

    @Test func aCheckpointCountsTheOpenPageButNeverPastTheIdleLimit() {
        var activity = ReadingActivity()
        activity.pageChanged(position: 1, progress: 0, at: at(0))
        activity.checkpoint(at: at(30))
        #expect(activity.take().seconds == 30)
        activity.checkpoint(at: at(240))
        activity.checkpoint(at: at(600))
        activity.pageChanged(position: 2, progress: 0.01, at: at(900))

        #expect(activity.take().seconds == Int(ReadingActivity.idleLimit) - 30)
    }

    @Test func timeIsBookedToWhenItWasRead() {
        var activity = ReadingActivity()
        activity.pageChanged(position: 1, progress: 0, at: at(0))
        activity.pause(at: at(3600))

        #expect(activity.take().readAt == at(ReadingActivity.idleLimit))
    }

    @Test func takingKeepsTheLeftoverFraction() {
        var activity = ReadingActivity()
        activity.resume(at: at(0))
        activity.pause(at: at(10.6))
        #expect(activity.take().seconds == 10)
        activity.resume(at: at(20))
        activity.pause(at: at(20.5))
        #expect(activity.take().seconds == 1)
    }

    @Test func theTrackerWritesTodaysRowOnPause() throws {
        let container = try AppModelContainer.make(inMemory: true)
        let context = container.mainContext
        let bookID = UUID()
        let tracker = ReadingTimeTracker(bookID: bookID, context: context)
        let now = Date.now

        tracker.start(at: now.addingTimeInterval(-120))
        tracker.pageChanged(position: 4, progress: 0.04, at: now.addingTimeInterval(-60))
        tracker.pageChanged(position: 5, progress: 0.05, at: now.addingTimeInterval(-30))
        tracker.pause(at: now)

        let rows = ReadingDayStore.records(for: bookID, context: context)
        #expect(rows.count == 1)
        #expect(rows.first?.seconds == 120)
        #expect(rows.first?.pages == 1)
    }
}
