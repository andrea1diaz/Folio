import OSLog
import SwiftData
import SwiftUI

/// What the reading log and reading time add up to: books finished, time and pace, streak, ratings and when.
struct StatsView: View {
    @Environment(\.modelContext) private var context
    @State private var records: [ReadRecord] = []
    @State private var days: [DayRecord] = []
    @State private var streak = ReadingStreak()
    /// The first day time was counted, when older finished reads have no time.
    @State private var countedFrom: Date?
    @State private var years: [Int] = []
    @State private var period = StatsPeriod.all
    @State private var stats = ReadingStats()
    @State private var hasLoaded = false
    @AppStorage(ReadingGoal.storageKey) private var goal = 0
    @State private var showsSettings = false
    @State private var bookRows: [BookTimeCard.Row] = []
    @State private var detailBook: Book?
    @State private var timeTiles: [StatTileContent] = []
    @State private var readTiles: [StatTileContent] = []
    // Set with the counted stats, not from the chip, so a redraw between the tap and the count never mixes the two.
    @State private var isYear = false
    @State private var isThisYear = false
    @State private var periodName = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if hasLoaded && records.isEmpty && days.isEmpty {
                    ContentUnavailableView(
                        "No reading yet", systemImage: "chart.bar",
                        description: Text("Read a few pages or finish a book to see your stats."))
                } else if hasLoaded {
                    ChoiceChips(options: years.map(StatsPeriod.year) + [.all], title: title, selection: $period)
                    StatsHeroCard(booksFinished: stats.booksFinished, periodName: periodName, goal: isThisYear ? goal : 0)
                    if isThisYear && goal == 0 {
                        Button("Set a yearly goal", systemImage: "target") { showsSettings = true }
                            .cardPillLabel()
                            .buttonStyle(.plain)
                    }
                    timeTileGrid
                    if stats.reading.pages > 0 {
                        Text("A page is about 1,000 characters of text, so it stays the same at any text size and won't match the pages you turn.")
                            .font(.footnote).foregroundStyle(Color.inkSoft)
                    }
                    if let countedFrom {
                        Text("Time is counted from \(countedFrom.formatted(date: .abbreviated, time: .omitted)). Books read before then have none.")
                            .font(.footnote).foregroundStyle(Color.inkSoft)
                    }
                    ViewThatFits(in: .horizontal) {
                        HStack(alignment: .top, spacing: 12) { tiles(readTiles) }
                        VStack(spacing: 12) { tiles(readTiles) }
                    }
                    if stats.reading.seconds > 0 {
                        StatsBucketChart(kind: .time, buckets: stats.timeBuckets, busiest: stats.busiestTimeBucket, isMonthly: isYear)
                    }
                    if !bookRows.isEmpty { BookTimeCard(rows: bookRows) { detailBook = $0 } }
                    StatsBucketChart(kind: .books, buckets: stats.buckets, busiest: stats.busiestBucket, isMonthly: isYear)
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
        .sheet(isPresented: $showsSettings) { SettingsView() }
        .navigationDestination(item: $detailBook) { BookDetailView(book: $0) }
        .task { load() }
        .onChange(of: period) { rebuild() }
    }

    /// Four tiles in a row when they fit, two by two, then one above the other.
    private var timeTileGrid: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .top, spacing: 12) { tiles(timeTiles) }
            VStack(spacing: 12) {
                HStack(alignment: .top, spacing: 12) { tiles(Array(timeTiles.prefix(2))) }
                HStack(alignment: .top, spacing: 12) { tiles(Array(timeTiles.dropFirst(2))) }
            }
            VStack(spacing: 12) { tiles(timeTiles) }
        }
    }

    private func tiles(_ contents: [StatTileContent]) -> some View {
        ForEach(contents) { StatTile($0) }
    }

    private func title(_ period: StatsPeriod) -> String {
        if case .year(let year) = period { String(year) } else { "All time" }
    }

    /// Counts the period, writes the tiles and looks up the five books with the most time in it.
    private func rebuild() {
        let interval = AppLog.signposter.beginInterval("Stats rebuild")
        defer { AppLog.signposter.endInterval("Stats rebuild", interval) }
        stats = ReadingStats.make(records, days: days, period: period)
        if case .year(let year) = period {
            isYear = true
            isThisYear = year == Calendar.current.component(.year, from: .now)
            periodName = "in \(String(year))"
        } else {
            isYear = false
            isThisYear = false
            periodName = "all time"
        }
        timeTiles = StatsTiles.time(stats, streak: streak)
        readTiles = StatsTiles.reads(stats)
        bookRows = stats.books.prefix(5).compactMap { time in
            BookLookup.book(id: time.bookID, context: context).map { BookTimeCard.Row(book: $0, pace: time.pace) }
        }
    }

    private func load() {
        records = StatsLoader.records(context: context)
        days = ReadingDayStore.records(since: nil, context: context)
        streak = ReadingStreak.make(days: days.map(\.day))
        let firstDay = days.map(\.day).min()
        countedFrom = firstDay.flatMap { first in records.contains { $0.finishedAt < first } ? first : nil }
        years = ReadingStats.years(in: records, days: days)
        // Coming back from a book keeps the year picked, unless it has nothing left to show.
        let keepsPeriod = hasLoaded && (period == .all || years.contains { StatsPeriod.year($0) == period })
        let newPeriod = keepsPeriod ? period : years.first.map(StatsPeriod.year) ?? .all
        if newPeriod == period {
            rebuild()
        } else {
            period = newPeriod
        }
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
