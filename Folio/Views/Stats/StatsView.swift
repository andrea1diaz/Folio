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
    @State private var bookTraits: [UUID: LibraryFacts.Traits] = [:]
    @State private var traits = StatsTraits()
    @State private var subtitle = ""
    @State private var pace: String?
    @State private var recap: StatsRecap?
    @State private var footnotes: [String] = []
    // Set with the counted stats, not from the chip, so a redraw between the tap and the count never mixes the two.
    @State private var periodText = StatsPeriodText()

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                StatsHeader(subtitle: subtitle, recap: recap)
                    // Pulling the page down past the top shows sage above the band, not cream.
                    .background(alignment: .top) { Color.studioSage.frame(height: 800).offset(y: -800) }
                content
                    .frame(maxWidth: 720)
                    .padding(24)
                    .frame(maxWidth: .infinity)
            }
        }
        .background(Color.studioCream.ignoresSafeArea())
        .navigationTitle("Reading stats")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(removing: .title)
        .toolbar(.visible, for: .navigationBar)
        .toolbarBackground(Color.studioSage, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .tint(Color.studioInk)
        .sheet(isPresented: $showsSettings) { SettingsView() }
        .navigationDestination(item: $detailBook) { BookDetailView(book: $0) }
        .task { load() }
        .onChange(of: period) { rebuild() }
        .onChange(of: goal) { rebuild() }
    }

    @ViewBuilder private var content: some View {
        VStack(alignment: .leading, spacing: 16) {
            if hasLoaded && records.isEmpty && days.isEmpty {
                ContentUnavailableView(
                    "No reading yet", systemImage: "chart.bar",
                    description: Text("Read a few pages or finish a book to see your stats."))
            } else if hasLoaded {
                ChoiceChips(options: years.map(StatsPeriod.year) + [.all], title: StatsPeriodText.chipTitle, selection: $period)
                StatsHeroCard(
                    booksFinished: stats.booksFinished, periodName: periodText.name, goal: periodText.isThisYear ? goal : 0, pace: pace)
                if periodText.isThisYear && goal == 0 {
                    Button("Set a yearly goal", systemImage: "target") { showsSettings = true }
                        .studioPillLabel(lineWidth: 1)
                        .buttonStyle(.plain)
                }
                timeTileGrid
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .top, spacing: 12) { StatTile.each(readTiles) }.fixedSize(horizontal: false, vertical: true)
                    VStack(spacing: 12) { StatTile.each(readTiles) }
                }
                StatsBucketChart(kind: .books, buckets: stats.buckets, busiest: stats.busiestBucket, isMonthly: periodText.isYear)
                if stats.reading.seconds > 0 {
                    StatsBucketChart(kind: .time, buckets: stats.timeBuckets, busiest: stats.busiestTimeBucket, isMonthly: periodText.isYear)
                }
                if !bookRows.isEmpty { BookTimeCard(rows: bookRows) { detailBook = $0 } }
                if !traits.isEmpty { StatsTraitsCard(traits: traits) }
                if stats.ratedCount > 0 { RatingSpreadChart(spread: stats.ratingSpread) }
                ForEach(footnotes, id: \.self) { Text($0).font(.footnote).foregroundStyle(Color.studioInkSoft) }
            }
        }
    }

    /// Four tiles in a row when they fit, two by two, then one above the other.
    private var timeTileGrid: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .top, spacing: 12) { StatTile.each(timeTiles) }.fixedSize(horizontal: false, vertical: true)
            VStack(spacing: 12) {
                HStack(alignment: .top, spacing: 12) { StatTile.each(Array(timeTiles.prefix(2))) }.fixedSize(horizontal: false, vertical: true)
                HStack(alignment: .top, spacing: 12) { StatTile.each(Array(timeTiles.dropFirst(2))) }.fixedSize(horizontal: false, vertical: true)
            }
            VStack(spacing: 12) { StatTile.each(timeTiles) }
        }
    }

    /// Counts the period, writes the tiles and looks up the five books with the most time in it.
    private func rebuild() {
        let interval = AppLog.signposter.beginInterval("Stats rebuild")
        defer { AppLog.signposter.endInterval("Stats rebuild", interval) }
        stats = ReadingStats.make(records, days: days, period: period)
        periodText = StatsPeriodText(period)
        pace = periodText.isThisYear ? ReadingGoal.paceText(books: stats.booksFinished, goal: goal) : nil
        timeTiles = StatsTiles.time(stats, streak: streak)
        readTiles = StatsTiles.reads(stats)
        traits = StatsTraits.make(books: stats.finishedBookIDs, traits: bookTraits)
        bookRows = stats.books.prefix(5).compactMap { time in
            BookLookup.book(id: time.bookID, context: context).map { BookTimeCard.Row(book: $0, pace: time.pace) }
        }
        footnotes = [
            stats.reading.pages > 0
                ? "A page is about 1,000 characters of text, so it stays the same at any text size and won't match the pages you turn."
                : nil,
            countedFrom.map { "Time is counted from \($0.formatted(date: .abbreviated, time: .omitted)). Books read before then have none." },
        ].compactMap(\.self)
        recap =
            records.isEmpty && days.isEmpty
            ? nil
            : StatsRecap(
                title: periodText.recapTitle, booksFinished: stats.booksFinished, periodName: periodText.name,
                goal: periodText.isThisYear ? goal : 0, tiles: timeTiles)
    }

    private func load() {
        records = StatsLoader.records(context: context)
        days = ReadingDayStore.records(since: nil, context: context)
        bookTraits = LibraryFacts.traits(context: context)
        streak = ReadingStreak.make(days: days.map(\.day))
        let firstDay = days.map(\.day).min()
        countedFrom = firstDay.flatMap { first in records.contains { $0.finishedAt < first } ? first : nil }
        let firstRead = (records.map(\.finishedAt) + days.map(\.day)).min()
        subtitle = firstRead.map { "Reading since \($0.formatted(.dateTime.month(.wide).year()))" } ?? ""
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
