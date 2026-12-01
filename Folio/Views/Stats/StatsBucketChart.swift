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
    @State private var bars: [StudioBarChart.Bar] = []
    @State private var busiestLine: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            StudioLabel(title, marked: true)
            if let busiestLine {
                Text(busiestLine).font(.studioRowByline).foregroundStyle(Color.studioInkSoft)
            }
            StudioBarChart(bars: bars, fill: kind == .books ? .studioSky : .studioLilac)
        }
        .studioCard(padding: 20)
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
            "Most in \(bar.spokenName): \(kind == .books ? "\(best.amount)" : ReadingDurationText.short(best.amount))"
        }
    }

    static func bars(for buckets: [StatsBucket], kind: Kind, isMonthly: Bool, calendar: Calendar = .current) -> [StudioBarChart.Bar] {
        let short = calendar.shortMonthSymbols
        let full = calendar.monthSymbols
        return buckets.map { bucket in
            let month = isMonthly && short.indices.contains(bucket.value - 1) ? bucket.value - 1 : nil
            return StudioBarChart.Bar(
                id: bucket.value, label: month.map { short[$0] } ?? String(bucket.value),
                value: Double(bucket.amount), valueText: bucket.amount == 0 ? nil : kind == .books ? "\(bucket.amount)" : hours(bucket.amount),
                spokenName: month.map { full[$0] } ?? String(bucket.value),
                spokenValue: kind == .books
                    ? "\(bucket.amount) \(bucket.amount == 1 ? "book" : "books")" : ReadingDurationText.spoken(bucket.amount))
        }
    }

    /// Short enough to sit over a bar: minutes under an hour, then hours with at most one decimal.
    static func hours(_ seconds: Int) -> String {
        guard seconds >= 3600 else { return "\(max(seconds / 60, 1))m" }
        return "\((Double(seconds) / 3600).formatted(.number.precision(.fractionLength(0...1))))h"
    }
}

#if DEBUG
    #Preview("Books and time") {
        ScrollView {
            VStack(spacing: 16) {
                StatsBucketChart(kind: .books, buckets: PreviewData.monthlyBooks, busiest: PreviewData.monthlyBooks[5], isMonthly: true)
                StatsBucketChart(kind: .time, buckets: PreviewData.monthlyTime, busiest: PreviewData.monthlyTime[5], isMonthly: true)
            }
            .padding()
        }
        .background(Color.studioCream)
    }

    #Preview("Dark, largest text") {
        ScrollView {
            StatsBucketChart(kind: .time, buckets: PreviewData.yearlyTime, busiest: PreviewData.yearlyTime[1], isMonthly: false).padding()
        }
        .background(Color.studioCream)
        .preferredColorScheme(.dark)
        .dynamicTypeSize(.accessibility3)
    }
#endif
