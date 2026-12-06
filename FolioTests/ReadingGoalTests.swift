import Foundation
import Testing

@testable import Folio

@MainActor
struct ReadingGoalTests {
    @Test func stepsAreOneUpToTenThenFive() {
        #expect(ReadingGoal.increased(0) == 1)
        #expect(ReadingGoal.increased(9) == 10)
        #expect(ReadingGoal.increased(10) == 15)
        #expect(ReadingGoal.increased(12) == 15)
        #expect(ReadingGoal.decreased(20) == 15)
        #expect(ReadingGoal.decreased(12) == 10)
        #expect(ReadingGoal.decreased(10) == 9)
    }

    @Test func stepsStayInRange() {
        #expect(ReadingGoal.decreased(0) == 0)
        #expect(ReadingGoal.increased(ReadingGoal.range.upperBound) == ReadingGoal.range.upperBound)
    }

    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar
    }

    private func date(_ month: Int, _ day: Int) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: month, day: day, hour: 12))!
    }

    @Test func paceSaysHowFarAheadAnEvenPaceIs() {
        // Early July is about half the year, so 10 of 20 is on pace.
        #expect(ReadingGoal.paceText(books: 10, goal: 20, on: date(7, 2), calendar: calendar) == "On pace")
        #expect(ReadingGoal.paceText(books: 13, goal: 20, on: date(7, 2), calendar: calendar) == "3 books ahead of pace")
        #expect(ReadingGoal.paceText(books: 11, goal: 20, on: date(7, 2), calendar: calendar) == "1 book ahead of pace")
    }

    @Test func behindPaceSaysWhatAMonthItNeeds() {
        // Six months are left, July to December.
        #expect(ReadingGoal.paceText(books: 6, goal: 12, on: date(7, 20), calendar: calendar) == "1 book a month to reach 12")
        #expect(ReadingGoal.paceText(books: 2, goal: 20, on: date(7, 20), calendar: calendar) == "3 books a month to reach 20")
    }

    @Test func noPaceWithoutAGoalOrOnceItIsReached() {
        #expect(ReadingGoal.paceText(books: 3, goal: 0, on: date(3, 1), calendar: calendar) == nil)
        #expect(ReadingGoal.paceText(books: 20, goal: 20, on: date(3, 1), calendar: calendar) == nil)
    }
}
