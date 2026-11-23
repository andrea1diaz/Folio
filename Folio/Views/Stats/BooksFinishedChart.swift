import Charts
import SwiftUI

/// Books finished per month for a year, or per year for all time.
struct BooksFinishedChart: View {
    let buckets: [StatsBucket]
    let busiest: StatsBucket?
    let isMonthly: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(isMonthly ? "Books per month" : "Books per year").font(.rowTitle).foregroundStyle(Color.ink)
                .accessibilityAddTraits(.isHeader)
            if let busiest {
                Text("Most in \(isMonthly ? Calendar.current.monthSymbols[busiest.value - 1] : String(busiest.value)): \(busiest.count)")
                    .font(.subheadline)
                    .foregroundStyle(Color.inkSoft)
            }
            Chart(buckets, id: \.value) { bucket in
                BarMark(x: .value(isMonthly ? "Month" : "Year", label(bucket)), y: .value("Books", bucket.count))
                    .foregroundStyle(Color.accentCoral)
            }
            .chartYAxis { AxisMarks(values: .automatic(desiredCount: 4)) }
            .frame(height: 180)
        }
        .cardSurface()
    }

    private func label(_ bucket: StatsBucket) -> String {
        isMonthly ? Calendar.current.shortMonthSymbols[bucket.value - 1] : String(bucket.value)
    }
}

#if DEBUG
    #Preview("Books chart") {
        BooksFinishedChart(
            buckets: (1...12).map { StatsBucket(value: $0, count: [0, 1, 2, 0, 1, 3, 0, 0, 1, 2, 0, 1][$0 - 1]) }, busiest: StatsBucket(value: 6, count: 3),
            isMonthly: true
        )
        .padding()
        .background(Color.pageCream)
    }

    #Preview("Dark, largest text") {
        BooksFinishedChart(buckets: [StatsBucket(value: 2024, count: 4), StatsBucket(value: 2025, count: 9)], busiest: nil, isMonthly: false)
            .padding()
            .background(Color.pageCream)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
