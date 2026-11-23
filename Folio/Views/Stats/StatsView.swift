import SwiftData
import SwiftUI

/// What the reading log adds up to: books finished, days spent, ratings and when.
struct StatsView: View {
    @Environment(\.modelContext) private var context
    @State private var records: [ReadRecord] = []
    @State private var years: [Int] = []
    @State private var period = StatsPeriod.all
    @State private var stats = ReadingStats()
    @State private var hasLoaded = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if hasLoaded && records.isEmpty {
                    ContentUnavailableView(
                        "No finished books yet", systemImage: "chart.bar",
                        description: Text("Finish a book from the reader or the library to see your stats."))
                } else if hasLoaded {
                    ChoiceChips(options: years.map(StatsPeriod.year) + [.all], title: title, selection: $period)
                    StatsHeroCard(booksFinished: stats.booksFinished, periodName: periodName)
                    tiles
                    BooksFinishedChart(buckets: stats.buckets, busiest: stats.busiestBucket, isMonthly: isYear)
                    if stats.ratedCount > 0 { RatingSpreadChart(spread: stats.ratingSpread) }
                }
            }
            .frame(maxWidth: 720)
            .padding(24)
            .frame(maxWidth: .infinity)
        }
        .background(Color.pageCream)
        .navigationTitle("Reading stats")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .task { load() }
        .onChange(of: period) { stats = ReadingStats.make(records, period: period) }
    }

    private var tiles: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .top, spacing: 12) { tileViews }
            VStack(spacing: 12) { tileViews }
        }
    }

    @ViewBuilder private var tileViews: some View {
        StatTile(
            title: "Days reading", value: stats.readsWithDays == 0 ? "None yet" : "\(stats.totalDays)",
            detail: stats.averageDays.map { "\($0.formatted(.number.precision(.fractionLength(0)))) per book on average" }
                ?? "Older books have no start date")
        StatTile(
            title: "Average rating", value: stats.averageRating.map { $0.formatted(.number.precision(.fractionLength(1))) } ?? "None yet",
            detail: stats.ratedCount == 0 ? "Rate a finished book" : "from \(stats.ratedCount) rated")
    }

    private var isYear: Bool {
        if case .year = period { true } else { false }
    }

    private var periodName: String {
        if case .year(let year) = period { "in \(String(year))" } else { "all time" }
    }

    private func title(_ period: StatsPeriod) -> String {
        if case .year(let year) = period { String(year) } else { "All time" }
    }

    private func load() {
        records = StatsLoader.records(context: context)
        years = ReadingStats.years(in: records)
        period = years.first.map(StatsPeriod.year) ?? .all
        stats = ReadingStats.make(records, period: period)
        hasLoaded = true
    }
}

#if DEBUG
    #Preview("Stats") {
        NavigationStack { StatsView() }.previewEnvironment()
    }

    #Preview("Empty") {
        NavigationStack { StatsView() }.previewEnvironment(empty: true)
    }

    #Preview("Dark, largest text") {
        NavigationStack { StatsView() }
            .previewEnvironment()
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
