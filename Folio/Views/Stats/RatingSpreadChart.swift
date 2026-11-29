import Charts
import SwiftUI

/// How many reads got each rating, in half stars.
struct RatingSpreadChart: View {
    /// Counts for 0.5, 1, 1.5 ... 5 stars.
    let spread: [Int]

    private static let labelledSteps = ["1", "2", "3", "4", "5"]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Ratings").font(.rowTitle).foregroundStyle(Color.ink).accessibilityAddTraits(.isHeader)
            Chart(Array(spread.enumerated()), id: \.offset) { step, count in
                BarMark(x: .value("Stars", Self.label(step: step + 1)), y: .value("Books", count))
                    .foregroundStyle(Color.accentCoral)
            }
            .chartXAxis { AxisMarks(values: Self.labelledSteps) }
            .chartYAxis { AxisMarks(values: .automatic(desiredCount: 4)) }
            .chartYAxisLabel("Books")
            .frame(height: 160)
        }
        .cardSurface()
    }

    /// "0.5", "1", "1.5" ..., written without the locale so the labelled steps always match.
    static func label(step: Int) -> String {
        step.isMultiple(of: 2) ? "\(step / 2)" : "\(step / 2).5"
    }
}

#if DEBUG
    #Preview("Ratings chart") {
        RatingSpreadChart(spread: PreviewData.ratingSpread)
            .padding()
            .background(Color.pageCream)
    }

    #Preview("Dark, largest text") {
        RatingSpreadChart(spread: PreviewData.ratingSpread)
            .padding()
            .background(Color.pageCream)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
