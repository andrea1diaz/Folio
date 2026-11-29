import Foundation
import Testing

@testable import Folio

@MainActor
struct WeekActivityChartTests {
    @Test func emptyDaysKeepAShortStubAndTodayIsNamed() {
        let start = Calendar.current.startOfDay(for: .now)
        let week = (0..<7).map { offset in
            StatsSummary.Day(
                date: Calendar.current.date(byAdding: .day, value: offset, to: start)!, seconds: offset == 2 ? 3000 : 0, isToday: offset == 0)
        }

        let bars = WeekActivityChart.bars(for: week)

        #expect(bars.count == 7)
        #expect(bars[0].label == "Today")
        #expect(bars[2].minutes == 50)
        #expect(!bars[2].isEmpty)
        #expect(bars[1].isEmpty)
        #expect(bars[1].minutes == 2)
    }
}
