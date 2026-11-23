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
            return ReaderAnnotations(store: store, controller: ReaderController(), chapterTitle: { _, title in title ?? "" })
        }

        static let contents = [
            ContentsEntry(id: 0, title: "Chapter one", depth: 0, href: "ch1.xhtml", locatorJSON: ""),
            ContentsEntry(id: 1, title: "A quiet beginning", depth: 1, href: "ch1b.xhtml", locatorJSON: ""),
            ContentsEntry(id: 2, title: "Chapter two", depth: 0, href: "ch2.xhtml", locatorJSON: ""),
        ]

        static let searchHits = [
            SearchHit(
                id: 0, chapter: "Chapter one", before: "She kept the letter in the ", match: "drawer", after: " by the window, unread.",
                locatorJSON: ""),
            SearchHit(
                id: 1, chapter: "Chapter two", before: "He opened the ", match: "drawer", after: " and found nothing at all.", locatorJSON: ""),
        ]

        static var samples: [Book] {
            let books = [
                book("Powerless", "Lauren Roberts", "9781665954907", .reading, 0x7A3E4F, daysAgo: 1),
                book("Fourth Wing", "Rebecca Yarros", "9781649374042", .reading, 0x3E5C7A, daysAgo: 2),
                book("A Court of Thorns and Roses", "Sarah J. Maas", "9781635575569", .finished, 0x4F7A5E, daysAgo: 20),
                book("Divine Rivals", "Rebecca Ross", "9781250857453", .unread, 0x7A5E3E, daysAgo: 4),
                book("The Cruel Prince", "Holly Black", "9780316310277", .finished, 0x5E3E7A, daysAgo: 30),
                book("Once Upon a Broken Heart", "Stephanie Garber", "9781250268396", .unread, 0x3E6F7A, daysAgo: 6),
            ]
            return books
        }

        private static func book(_ title: String, _ author: String, _ isbn: String, _ status: ReadingStatus, _ accent: Int, daysAgo: Int) -> Book {
            let book = Book(title: title, authors: [author], isbn: isbn)
            book.status = status
            book.accentRGB = accent
            book.addedAt = Calendar.current.date(byAdding: .day, value: -daysAgo, to: .now) ?? .now
            return book
        }
    }

    extension View {
        /// What the app injects at its root, so a screen previews as it runs. Wrap the screen in this as the outermost modifier.
        func previewEnvironment(empty: Bool = false) -> some View {
            modelContainer(PreviewData.container(empty: empty))
                .environment(ImportSession())
        }
    }
#endif
