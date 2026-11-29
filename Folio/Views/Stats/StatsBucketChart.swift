import Charts
import SwiftUI

/// Books finished or time read per month for a year, or per year for all time.
struct StatsBucketChart: View {
    enum Kind {
        case books
        case time
    }

    let kind: Kind
    let buckets: [StatsBucket]
    let busiest: StatsBucket?
    let isMonthly: Bool

    @State private var title = ""
    @State private var bars: [Bar] = []
    @State private var busiestLine: String?

    struct Bar: Identifiable {
        let id: Int
        let label: String
        let name: String
        let value: Double
        let spoken: String
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title).font(.rowTitle).foregroundStyle(Color.ink).accessibilityAddTraits(.isHeader)
            if let busiestLine {
                Text(busiestLine).font(.subheadline).foregroundStyle(Color.inkSoft)
            }
            Chart(bars) { bar in
                BarMark(x: .value(isMonthly ? "Month" : "Year", bar.label), y: .value(kind == .books ? "Books" : "Hours", bar.value))
                    .foregroundStyle(Color.accentCoral)
                    .accessibilityLabel(bar.name)
                    .accessibilityValue(bar.spoken)
            }
            .chartYAxis { AxisMarks(values: .automatic(desiredCount: 4)) }
            .chartYAxisLabel(kind == .books ? "Books" : "Hours")
            .frame(height: 180)
        }
        .cardSurface()
        .onAppear(perform: rebuild)
        .onChange(of: buckets) { rebuild() }
        .onChange(of: isMonthly) { rebuild() }
    }

    /// Month names are looked up once per change, not for every bar on every redraw.
    private func rebuild() {
        title =
            switch kind {
            case .books: isMonthly ? "Books per month" : "Books per year"
            case .time: isMonthly ? "Time per month" : "Time per year"
            }
        bars = Self.bars(for: buckets, kind: kind, isMonthly: isMonthly)
        busiestLine = busiest.flatMap { best in bars.first { $0.id == best.value }.map { (best, $0) } }.map { best, bar in
            "Most in \(bar.name): \(kind == .books ? "\(best.amount)" : ReadingDurationText.short(best.amount))"
        }
    }

    static func bars(for buckets: [StatsBucket], kind: Kind, isMonthly: Bool, calendar: Calendar = .current) -> [Bar] {
        let short = calendar.shortMonthSymbols
        let full = calendar.monthSymbols
        return buckets.map { bucket in
            let month = isMonthly && short.indices.contains(bucket.value - 1) ? bucket.value - 1 : nil
            return Bar(
                id: bucket.value, label: month.map { short[$0] } ?? String(bucket.value), name: month.map { full[$0] } ?? String(bucket.value),
                value: kind == .books ? Double(bucket.amount) : Double(bucket.amount) / 3600,
                spoken: kind == .books
                    ? "\(bucket.amount) \(bucket.amount == 1 ? "book" : "books")" : ReadingDurationText.spoken(bucket.amount))
        }
    }
}

#if DEBUG
    #Preview("Books and time") {
        VStack(spacing: 16) {
            StatsBucketChart(kind: .books, buckets: PreviewData.monthlyBooks, busiest: PreviewData.monthlyBooks[5], isMonthly: true)
            StatsBucketChart(kind: .time, buckets: PreviewData.monthlyTime, busiest: PreviewData.monthlyTime[5], isMonthly: true)
        }
        .padding()
        .background(Color.pageCream)
    }

    #Preview("Dark, largest text") {
        ScrollView {
            StatsBucketChart(kind: .time, buckets: PreviewData.yearlyTime, busiest: PreviewData.yearlyTime[1], isMonthly: false).padding()
        }
        .background(Color.pageCream)
        .preferredColorScheme(.dark)
        .dynamicTypeSize(.accessibility3)
    }
#endif
