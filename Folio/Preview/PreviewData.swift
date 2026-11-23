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
                for book in samples { container.mainContext.insert(book) }
            }
            return container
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
