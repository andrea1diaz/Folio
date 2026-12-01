import Foundation
import Testing

@testable import Folio

@MainActor
struct StatsBucketChartTests {
    @Test func monthsAreNamedAndYearsAreWritten() {
        let months = StatsBucketChart.bars(
            for: [StatsBucket(value: 1, amount: 3600)], kind: .time, isMonthly: true, calendar: Calendar(identifier: .gregorian))
        let years = StatsBucketChart.bars(for: [StatsBucket(value: 2026, amount: 2)], kind: .books, isMonthly: false)

        #expect(months.first?.id == 1)
        #expect(months.first?.label != "1")
        #expect(years.first?.label == "2026")
        #expect(years.first?.spokenValue == "2 books")
        #expect(years.first?.valueText == "2")
    }

    @Test func yearsShownAsMonthsDoNotCrash() {
        let bars = StatsBucketChart.bars(for: [StatsBucket(value: 2026, amount: 1)], kind: .books, isMonthly: true)

        #expect(bars.first?.label == "2026")
    }

    @Test func timeOverABarIsMinutesUnderAnHourThenHours() {
        #expect(StatsBucketChart.hours(20) == "1m")
        #expect(StatsBucketChart.hours(25 * 60) == "25m")
        #expect(StatsBucketChart.hours(3600) == "1h")
        #expect(StatsBucketChart.hours(5400).hasPrefix("1"))
        #expect(StatsBucketChart.hours(5400).hasSuffix("5h"))
    }

    @Test func emptyBucketsHaveNoValueOverTheBar() {
        let bars = StatsBucketChart.bars(for: [StatsBucket(value: 1, amount: 0)], kind: .time, isMonthly: true)

        #expect(bars.first?.valueText == nil)
    }

    @Test func ratingBarsLabelOnlyWholeStars() {
        let bars = RatingSpreadChart.bars(for: [0, 1, 0, 0, 0, 0, 0, 0, 2, 3])

        #expect(bars.map(\.label) == [nil, "1", nil, "2", nil, "3", nil, "4", nil, "5"])
        #expect(bars[8].spokenName == "4.5 stars")
        #expect(bars[8].spokenValue == "2 books")
        #expect(bars[0].valueText == nil)
    }

    @Test func oneStarIsSingular() {
        let bars = RatingSpreadChart.bars(for: [0, 1, 0, 0, 0, 0, 0, 0, 0, 0])

        #expect(bars[1].spokenName == "1 star")
        #expect(bars[1].spokenValue == "1 book")
    }

    @Test func theMostGivenRatingIsNamedTheLowerOnATie() {
        #expect(RatingSpreadChart.mostGiven(in: [0, 0, 0, 0, 0, 0, 0, 6, 0, 6]) == "Most given: 4 stars, 6 books")
        #expect(RatingSpreadChart.mostGiven(in: [0, 1, 0, 0, 0, 0, 0, 0, 0, 0]) == "Most given: 1 star, 1 book")
        #expect(RatingSpreadChart.mostGiven(in: [Int](repeating: 0, count: 10)) == nil)
    }
}
