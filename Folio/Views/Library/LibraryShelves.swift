import SwiftUI

/// Everything under the library's sage band: active filters, the category row, Continue reading, the week, then the
/// shelves or what to do when there are none.
struct LibraryShelves: View {
    let section: LibrarySection
    let searchText: String
    @Binding var filter: LibraryFilter
    let categories: [LibraryCategory]
    let booksWithoutData: Int
    let continueBook: Book?
    let continueTimeLeft: Int?
    let alsoReading: [Book]
    /// Nil hides the week.
    let summary: StatsSummary?
    let shelves: [BookShelf]
    let hasBooks: Bool
    let isFocused: Bool
    let actions: BookCardActions
    let ratings: [UUID: Double]
    let chooseCategory: (LibraryCategory) -> Void
    let showAllReading: () -> Void
    let showStats: () -> Void
    let importBooks: () -> Void
    let viewAll: (String) -> Void
    let back: () -> Void

    @Environment(\.horizontalSizeClass) private var sizeClass

    var body: some View {
        VStack(alignment: .leading, spacing: 28) {
            if filter.isActive {
                LibraryActiveFilters(filter: $filter)
            }
            if filter.isActive, booksWithoutData > 0 {
                Text("No book data yet for ^[\(booksWithoutData) book](inflect: true). Tag and mood filters skip them, hide filters keep them.")
                    .font(.footnote).foregroundStyle(Color.studioInkSoft)
            }
            if !categories.isEmpty {
                LibraryCategoryRow(categories: categories, choose: chooseCategory)
            }
            if let continueBook {
                ContinueReadingCard(
                    book: continueBook, timeLeft: continueTimeLeft, alsoReading: alsoReading, open: actions.open, showAllReading: showAllReading)
            }
            if let summary {
                StatsSummaryCard(summary: summary, open: showStats)
            }
            if shelves.isEmpty {
                LibraryEmptyState(
                    section: section, searchText: searchText, hasBooks: hasBooks, hasFilters: filter.isActive, importBooks: importBooks,
                    clearFilters: { filter = LibraryFilter() })
            } else {
                ForEach(shelves) { shelf in
                    ShelfSection(
                        shelf: shelf, coverWidth: sizeClass == .regular ? 170 : 130, actions: actions, ratings: ratings,
                        showsStatusLabel: section.status == nil || !searchText.isEmpty, viewAll: shelf.isGrid ? nil : { viewAll(shelf.id) },
                        back: isFocused ? back : nil)
                }
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 24)
    }
}

#if DEBUG
    private struct LibraryShelvesPreview: View {
        @State private var filter = LibraryFilter()

        var body: some View {
            let books = PreviewData.samples
            ScrollView {
                LibraryShelves(
                    section: .all, searchText: "", filter: $filter, categories: PreviewData.categories, booksWithoutData: 0,
                    continueBook: books[0], continueTimeLeft: 7800, alsoReading: [books[1]], summary: PreviewData.summary,
                    shelves: [BookShelf(id: "new", title: "New", books: books, isGrid: false, note: "Added in the last two weeks")], hasBooks: true,
                    isFocused: false, actions: .preview, ratings: [:], chooseCategory: { _ in }, showAllReading: {}, showStats: {},
                    importBooks: {}, viewAll: { _ in }, back: {})
            }
            .background(Color.studioCream)
        }
    }

    #Preview("Shelves") {
        LibraryShelvesPreview().previewEnvironment()
    }

    #Preview("Dark, largest text") {
        LibraryShelvesPreview()
            .previewEnvironment()
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
