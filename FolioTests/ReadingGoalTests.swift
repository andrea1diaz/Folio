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
}
