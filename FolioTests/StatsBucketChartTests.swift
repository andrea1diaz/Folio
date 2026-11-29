import Foundation
import Testing

@testable import Folio

@MainActor
struct StatsBucketChartTests {
    @Test func monthsAreNamedAndYearsAreWritten() {
        let months = StatsBucketChart.bars(
            for: [StatsBucket(value: 1, amount: 3600)], kind: .time, isMonthly: true, calendar: Calendar(identifier: .gregorian))
        let years = StatsBucketChart.bars(for: [StatsBucket(value: 2026, amount: 2)], kind: .books, isMonthly: false)

        #expect(months.first?.value == 1)
        #expect(months.first?.label != "1")
        #expect(years.first?.label == "2026")
        #expect(years.first?.spoken == "2 books")
    }

    @Test func yearsShownAsMonthsDoNotCrash() {
        let bars = StatsBucketChart.bars(for: [StatsBucket(value: 2026, amount: 1)], kind: .books, isMonthly: true)

        #expect(bars.first?.label == "2026")
    }
}
