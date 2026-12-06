#if DEBUG
    import SwiftData
    import SwiftUI

    /// Sample records for previews. New samples go here, never in a view file.
    enum PreviewData {
        static func container(empty: Bool = false) -> ModelContainer {
            guard let container = try? AppModelContainer.make(inMemory: true) else {
                fatalError("Could not create the preview container")
            }
            if !empty {
                let books = samples
                for book in books { container.mainContext.insert(book) }
                for session in [ratedSession, earlierSession] {
                    session.bookID = books[2].id
                    container.mainContext.insert(session)
                }
                for (daysAgo, length, stars) in [(40, 6, 4.0), (75, 12, 5.0), (110, 4, 3.5), (150, 20, 4.5), (200, 9, 0.0), (330, 15, 4.0)] {
                    let session = ReadingSession(
                        bookID: UUID(), startedAt: date(daysAgo: daysAgo + length), finishedAt: date(daysAgo: daysAgo), stars: stars)
                    container.mainContext.insert(session)
                }
                for day in readingDays(bookIDs: [books[0].id, books[1].id]) { container.mainContext.insert(day) }
                for snapshot in [fableSnapshot, hardcoverSnapshot] {
                    snapshot.bookID = books[2].id
                    container.mainContext.insert(snapshot)
                }
            }
            return container
        }

        static var ratedSession: ReadingSession {
            ReadingSession(
                bookID: UUID(), startedAt: date(daysAgo: 20), finishedAt: date(daysAgo: 3), stars: 3.5,
                review: "Fast and fun, the ending dragged a little.")
        }

        static var earlierSession: ReadingSession {
            ReadingSession(bookID: UUID(), startedAt: date(daysAgo: 400), finishedAt: date(daysAgo: 390), stars: 5)
        }

        static var fableSnapshot: BookDataSnapshot {
            var data = FetchedBookData(
                sourceURL: "https://fable.co/book/9781649374042", score: 4.548, ratingsCount: 79153, spice: "Spicy",
                spiceDetail: "Open-door romance. Some explicit descriptions of intimate scenes")
            data.tags = ["Adventurous", "Moving", "Fantasy", "Romance"]
            data.synopsis =
                "Twenty-year-old Violet Sorrengail was supposed to enter the Scribe Quadrant, living a quiet life among books and history. Now, the commanding general, also known as her tough-as-talons mother, has ordered Violet to join the hundreds of candidates striving to become the elite of Navarre: dragon riders.\n\nBut when you're smaller than everyone else and your body is brittle, death is only a heartbeat away."
            data.warnings = [ContentWarning(name: "death", count: 191), ContentWarning(name: "violence", count: 181)]
            return BookDataSnapshot(bookID: UUID(), source: .fable, data: data, fetchedAt: date(daysAgo: 1))
        }

        static var hardcoverSnapshot: BookDataSnapshot {
            var data = FetchedBookData(sourceURL: "https://hardcover.app/books/fourth-wing", score: 4.31, ratingsCount: 1200)
            data.moods = ["Adventurous", "Tense", "Dark", "Fast-paced"]
            data.tags = ["Fantasy", "Romance", "Dragons"]
            data.warnings = [ContentWarning(name: "Death", count: 20), ContentWarning(name: "Violence", count: 9)]
            return BookDataSnapshot(bookID: UUID(), source: .hardcover, data: data, fetchedAt: date(daysAgo: 1))
        }

        static let agreedTags = ["Fantasy", "Romance", "Dark"]

        static let readingStrip = [
            ReadingStrip.Item(value: "6 hr", label: "So far", spoken: "6 hours read so far"),
            ReadingStrip.Item(value: "3 hr", label: "Left", spoken: "About 3 hours left"),
            ReadingStrip.Item(value: "38", label: "Pages an hour", spoken: "38 pages an hour"),
        ]

        static var missingSnapshot: BookDataSnapshot {
            BookDataSnapshot(bookID: UUID(), source: .hardcover, data: nil, fetchedAt: date(daysAgo: 1))
        }

        /// A token store that lives in memory, so previews never touch the Keychain.
        static let tokens: any TokenStore = MemoryTokenStore()

        private nonisolated final class MemoryTokenStore: TokenStore, @unchecked Sendable {
            private var value: String?
            func token() -> String? { value }
            func save(_ token: String) -> Bool {
                value = token
                return true
            }
            func remove() { value = nil }
        }

        /// About three weeks of reading time shared by the books being read, a few days skipped, today included.
        static func readingDays(bookIDs: [UUID]) -> [ReadingDay] {
            let minutes = [32, 45, 0, 20, 58, 41, 15, 0, 0, 37, 50, 26, 44, 0, 19, 62, 35, 28, 0, 47, 33, 21]
            return minutes.enumerated().compactMap { offset, minutes in
                guard minutes > 0 else { return nil }
                let row = ReadingDay(bookID: bookIDs[offset % bookIDs.count], day: Calendar.current.startOfDay(for: date(daysAgo: offset)))
                row.seconds = minutes * 60
                row.pages = minutes * 2 / 3
                row.progress = Double(row.pages) / 400
                return row
            }
        }

        /// The library's week card for the sample reading days, with a goal of 20 books.
        static var summary: StatsSummary {
            let days = readingDays(bookIDs: [UUID(), UUID()]).map(record)
            return StatsSummary.make(days: days, finishedAt: [date(daysAgo: 3), date(daysAgo: 40), date(daysAgo: 75)], goal: 20)
        }

        /// The library's category row: sections, then moods and tags.
        static let categories = [
            LibraryCategory(kind: .section(.reading), count: 2),
            LibraryCategory(kind: .section(.unread), count: 3),
            LibraryCategory(kind: .section(.finished), count: 1),
            LibraryCategory(kind: .mood("adventurous"), count: 3),
            LibraryCategory(kind: .mood("dark"), count: 2),
            LibraryCategory(kind: .tag("fantasy"), count: 4),
            LibraryCategory(kind: .tag("romance"), count: 2),
        ]

        /// The week card before anything was read.
        static var emptySummary: StatsSummary {
            StatsSummary.make(days: [], finishedAt: [], goal: 0)
        }

        /// Books finished in each month of a year.
        static let monthlyBooks = (1...12).map { StatsBucket(value: $0, amount: [0, 1, 2, 0, 1, 3, 0, 0, 1, 2, 0, 1][$0 - 1]) }

        /// How many reads got each half star rating.
        static let ratingSpread = [0, 0, 1, 1, 2, 3, 4, 6, 3, 5]

        /// Seconds read in each month of a year.
        static let monthlyTime = (1...12).map { StatsBucket(value: $0, amount: [0, 3, 8, 2, 0, 12, 5, 0, 4, 9, 6, 1][$0 - 1] * 3600) }

        /// Seconds read in each of two years.
        static let yearlyTime = [StatsBucket(value: 2025, amount: 40 * 3600), StatsBucket(value: 2026, amount: 95 * 3600)]

        /// A studio bar chart with an empty month and a busy one.
        static var studioBars: [StudioBarChart.Bar] {
            StatsBucketChart.bars(for: monthlyTime, kind: .time, isMonthly: true)
        }

        /// The moods and tags of a year's finished books.
        static let statsTraits = StatsTraits(
            moods: [.init(name: "dark", books: 4), .init(name: "adventurous", books: 3), .init(name: "emotional", books: 2)],
            tags: [.init(name: "fantasy", books: 6), .init(name: "romance", books: 4), .init(name: "found family", books: 2)])

        /// The shared image of a year with a goal.
        static var statsRecap: StatsRecap {
            var stats = ReadingStats(booksFinished: 12, readingDays: 60)
            stats.reading = BookPace(readingDays(bookIDs: [UUID()]).map(record))
            return StatsRecap(
                title: "My reading in 2026", booksFinished: 12, periodName: "in 2026", goal: 20,
                tiles: StatsTiles.time(stats, streak: ReadingStreak(current: 9, longest: 21)))
        }

        static let recap = SittingRecap(seconds: 24 * 60, pages: 8)

        /// Two books with their time, one fast enough to have a pace.
        static var bookTimeRows: [BookTimeCard.Row] {
            let days = readingDays(bookIDs: [UUID(), UUID()])
            return [
                BookTimeCard.Row(book: samples[0], pace: BookPace(days.prefix(8).map(record))),
                BookTimeCard.Row(book: samples[1], pace: BookPace([record(days[0])])),
            ]
        }

        private static func record(_ day: ReadingDay) -> DayRecord {
            DayRecord(bookID: day.bookID, day: day.day, seconds: day.seconds, pages: day.pages, progress: day.progress)
        }

        static var openSession: ReadingSession {
            ReadingSession(bookID: UUID(), startedAt: date(daysAgo: 2))
        }

        private static func date(daysAgo: Int) -> Date {
            Calendar.current.date(byAdding: .day, value: -daysAgo, to: .now) ?? .now
        }

        static let quote = "She kept the letter in the drawer by the window, unread, until the day the house was sold."

        static var annotatedHighlight: Highlight {
            Highlight(
                bookID: UUID(), locatorJSON: "{}", quote: quote, chapterTitle: "Chapter one", color: .violet,
                comment: "Come back to this when she opens the drawer.", position: 0.12)
        }

        static var plainHighlight: Highlight {
            Highlight(
                bookID: UUID(), locatorJSON: "{}", quote: "He opened the drawer and found nothing at all.", chapterTitle: "Chapter two",
                color: .green, position: 0.4)
        }

        static var bookmark: Bookmark {
            Bookmark(bookID: UUID(), locatorJSON: "{}", chapterTitle: "Chapter two", position: 0.43)
        }

        private static let annotationsContainer = container(empty: true)

        /// The reader's annotations for a book, with a few samples unless `empty`.
        @MainActor static func readerAnnotations(empty: Bool = false) -> ReaderAnnotations {
            let context = annotationsContainer.mainContext
            let store = AnnotationStore(bookID: UUID(), context: context)
            if !empty {
                let first = store.addHighlight(locatorJSON: "{}", quote: quote, chapterTitle: "Chapter one", position: 0.12, color: .violet)
                store.setComment("Come back to this when she opens the drawer.", for: first)
                store.addHighlight(
                    locatorJSON: "{}", quote: "He opened the drawer and found nothing at all.", chapterTitle: "Chapter two", position: 0.4,
                    color: .green)
                store.addBookmark(locatorJSON: "{}", chapterTitle: "Chapter two", position: 0.43)
            }
            return ReaderAnnotations(
                store: store, controller: ReaderController(), bookTitle: "The Book", authors: "Jane Author",
                chapterTitle: { _, title in title ?? "" })
        }

        static let contents = [
            ContentsEntry(id: 0, title: "Chapter one", depth: 0, href: "ch1.xhtml", locatorJSON: "", position: 0),
            ContentsEntry(id: 1, title: "A quiet beginning", depth: 1, href: "ch1b.xhtml", locatorJSON: "", position: 0.2),
            ContentsEntry(id: 2, title: "Chapter two", depth: 0, href: "ch2.xhtml", locatorJSON: "", position: 0.45),
        ]

        static let searchHits = [
            SearchHit(
                id: 0, chapter: "Chapter one", before: "She kept the letter in the ", match: "drawer", after: " by the window, unread.",
                locatorJSON: "", position: 0.12),
            SearchHit(
                id: 1, chapter: "Chapter two", before: "He opened the ", match: "drawer", after: " and found nothing at all.", locatorJSON: "",
                position: 0.4),
        ]

        static var samples: [Book] {
            let books = [
                book(sampleID(0), "Powerless", "Lauren Roberts", "9781665954907", .reading, 0x7A3E4F, daysAgo: 1),
                book(sampleID(1), "Fourth Wing", "Rebecca Yarros", "9781649374042", .reading, 0x3E5C7A, daysAgo: 2),
                book(sampleID(2), "A Court of Thorns and Roses", "Sarah J. Maas", "9781635575569", .finished, 0x4F7A5E, daysAgo: 20),
                book(sampleID(3), "Divine Rivals", "Rebecca Ross", "9781250857453", .unread, 0x7A5E3E, daysAgo: 4),
                book(sampleID(4), "The Cruel Prince", "Holly Black", "9780316310277", .finished, 0x5E3E7A, daysAgo: 30),
                book(sampleID(5), "Once Upon a Broken Heart", "Stephanie Garber", "9781250268396", .unread, 0x3E6F7A, daysAgo: 6),
            ]
            books[0].progress = 0.42
            books[0].lastOpenedAt = date(daysAgo: 0)
            books[1].progress = 0.17
            books[1].lastOpenedAt = date(daysAgo: 3)
            for finished in [books[2], books[4]] { finished.progress = 1 }
            return books
        }

        /// Ids are fixed per sample so a fresh `samples` list still finds what the preview container stored for it.
        private static func sampleID(_ index: Int) -> UUID {
            UUID(uuidString: "00000000-0000-0000-0000-00000000000\(index)")!
        }

        private static func book(
            _ id: UUID, _ title: String, _ author: String, _ isbn: String, _ status: ReadingStatus, _ accent: Int, daysAgo: Int
        ) -> Book {
            let book = Book(title: title, authors: [author], isbn: isbn)
            book.id = id
            book.status = status
            book.accentRGB = accent
            book.addedAt = Calendar.current.date(byAdding: .day, value: -daysAgo, to: .now) ?? .now
            return book
        }
    }

    extension LibraryFacts {
        /// Ratings, tags and warnings for the sample books, so the filter menu and the cards have something to show.
        static var preview: LibraryFacts {
            var facts = LibraryFacts()
            let ids = PreviewData.samples.map(\.id)
            facts.ratings = [ids[2]: 4.5]
            facts.traits = [
                ids[0]: LibraryFacts.Traits(tags: ["fantasy", "romance"], moods: ["dark"], warnings: ["violence"], spice: ["spicy"]),
                ids[2]: LibraryFacts.Traits(tags: ["fantasy"], moods: ["tense", "dark"], warnings: ["death", "violence"]),
            ]
            facts.lookedUp = [ids[0], ids[2]]
            facts.tagOptions = ["fantasy", "romance"]
            facts.moodOptions = ["dark", "tense"]
            facts.warningOptions = ["violence", "death"]
            facts.spiceOptions = ["spicy"]
            return facts
        }
    }

    extension View {
        /// What the app injects at its root, so a screen previews as it runs. Wrap the screen in this as the outermost modifier.
        func previewEnvironment(empty: Bool = false) -> some View {
            modelContainer(PreviewData.container(empty: empty))
                .environment(ImportSession())
                .environment(LibrarySelection())
                .environment(\.looksUpBookData, false)
        }
    }
#endif
