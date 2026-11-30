import Charts
import SwiftUI

/// Seven small bars, one per day of this week, today named in words and empty days drawn as a thin dash.
struct WeekActivityChart: View {
    let week: [StatsSummary.Day]

    @State private var bars: [Bar] = []
    @ScaledMetric(relativeTo: .caption2) private var height: CGFloat = 88

    struct Bar: Identifiable {
        let id: Int
        let label: String
        let minutes: Double
        let isEmpty: Bool
    }

    var body: some View {
        Chart(bars) { bar in
            BarMark(x: .value("Day", bar.label), y: .value("Minutes", bar.minutes), width: .ratio(bar.isEmpty ? 0.3 : 0.6))
                .foregroundStyle(bar.isEmpty ? Color.studioInkSoft : Color.studioInk)
                .clipShape(Capsule())
        }
        .chartYAxis(.hidden)
        .chartXAxis {
            AxisMarks { value in
                AxisValueLabel {
                    if let label = value.as(String.self) {
                        Text(label).font(label == "Today" ? .chip : .caption2).foregroundStyle(Color.studioInkSoft)
                    }
                }
            }
        }
        .frame(height: height)
        .onAppear { bars = Self.bars(for: week) }
        .onChange(of: week) { bars = Self.bars(for: week) }
    }

    /// An empty day keeps a short stub, so the week still reads as seven days.
    static func bars(for week: [StatsSummary.Day]) -> [Bar] {
        let most = Double(week.map(\.seconds).max() ?? 0) / 60
        let stub = max(most * 0.04, 1)
        let symbols = Calendar.current.shortWeekdaySymbols
        return week.enumerated().map { index, day in
            let weekday = Calendar.current.component(.weekday, from: day.date)
            return Bar(
                id: index, label: day.isToday ? "Today" : symbols[weekday - 1], minutes: max(Double(day.seconds) / 60, stub),
                isEmpty: day.seconds == 0)
        }
    }
}

#if DEBUG
    #Preview("Week") {
        WeekActivityChart(week: PreviewData.summary.week)
            .cardSurface()
            .padding()
            .background(Color.studioPaper)
    }

    #Preview("Dark, largest text") {
        WeekActivityChart(week: PreviewData.summary.week)
            .cardSurface()
            .padding()
            .background(Color.studioPaper)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
