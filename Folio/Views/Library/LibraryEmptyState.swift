import SwiftUI

/// What the library says when there is nothing to show, and what to do next.
struct LibraryEmptyState: View {
    let section: LibrarySection
    let searchText: String
    let hasBooks: Bool
    var hasFilters = false
    let importBooks: () -> Void
    var clearFilters: () -> Void = {}

    var body: some View {
        if !hasBooks {
            emptyLibrary
        } else if !searchText.isEmpty {
            ContentUnavailableView.search(text: searchText)
        } else if hasFilters {
            ContentUnavailableView {
                Label("No books match", systemImage: "slider.horizontal.3")
            } description: {
                Text("Try fewer tags or warnings.")
            } actions: {
                Button("Clear filters", action: clearFilters).cardPillLabel()
            }
        } else {
            ContentUnavailableView(sectionTitle, systemImage: section.symbol, description: Text(sectionHint))
        }
    }

    private var sectionTitle: String {
        switch section {
        case .all: "Nothing here yet"
        case .reading: "Nothing in progress"
        case .finished: "No finished books yet"
        case .unread: "No unread books"
        }
    }

    private var sectionHint: String {
        switch section {
        case .all: "Import a book to get started."
        case .reading: "Open a book and it shows up here."
        case .finished: "Books you finish are collected here."
        case .unread: "Everything you imported has been started."
        }
    }

    private var emptyLibrary: some View {
        VStack(spacing: 16) {
            Image(systemName: "books.vertical").font(.largeTitle).foregroundStyle(Color.inkSoft)
            Text("No books yet").font(.cardTitle).foregroundStyle(Color.ink)
            Text("Import EPUB files from the Files app, or open one in Folio from the share sheet.")
                .font(.subheadline).foregroundStyle(Color.inkSoft).multilineTextAlignment(.center)
            Button("Import books", action: importBooks)
                .font(.capsuleButton)
                .foregroundStyle(Color.onAccent)
                .padding(.horizontal, 24)
                .frame(minHeight: 48)
                .background(Color.accentCoral, in: Capsule())
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 48)
    }
}

#if DEBUG
    #Preview("Sections") {
        VStack(spacing: 24) {
            LibraryEmptyState(section: .reading, searchText: "", hasBooks: true, importBooks: {})
            LibraryEmptyState(section: .finished, searchText: "", hasBooks: true, importBooks: {})
            LibraryEmptyState(section: .all, searchText: "dragon", hasBooks: true, importBooks: {})
        }
        .background(Color.pageCream)
    }

    #Preview("Filters") {
        LibraryEmptyState(section: .all, searchText: "", hasBooks: true, hasFilters: true, importBooks: {})
            .background(Color.pageCream)
    }

    #Preview("Empty library") {
        LibraryEmptyState(section: .all, searchText: "", hasBooks: false, importBooks: {})
            .background(Color.pageCream)
    }

    #Preview("Dark, largest text") {
        LibraryEmptyState(section: .unread, searchText: "", hasBooks: true, importBooks: {})
            .background(Color.pageCream)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
