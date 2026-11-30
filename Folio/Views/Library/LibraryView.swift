import SwiftData
import SwiftUI
import UniformTypeIdentifiers

struct LibraryView: View {
    @Binding var section: LibrarySection

    @Environment(\.modelContext) private var context
    @Environment(\.horizontalSizeClass) private var sizeClass
    @Environment(ImportSession.self) private var importSession
    @Query(sort: \Book.addedAt, order: .reverse) private var books: [Book]
    @State private var searchText = ""
    @State private var shelves: [BookShelf] = []
    @State private var sort = LibrarySort.recommended
    @State private var filter = LibraryFilter()
    @State private var countLine = ""
    @State private var booksWithoutData = 0
    /// The books on screen, which "Select all" ticks.
    @State private var shownBookIDs: [UUID] = []
    @State private var facts = LibraryFacts.empty
    @State private var continueBook: Book?
    /// Seconds the Continue book still needs at its pace, nil until it has one.
    @State private var continueTimeLeft: Int?
    @State private var summary = StatsSummary()
    @State private var showsSummary = false
    @State private var recap: SittingRecap?
    @AppStorage(ReadingGoal.storageKey) private var goal = 0
    @State private var isPickingFiles = false
    @State private var openedBook: Book?
    @State private var detailBook: Book?
    @State private var bookToDelete: Book?
    @State private var bookToRename: Book?
    @State private var finishedBook: FinishedBook?
    @State private var showsSettings = false
    @State private var showsStats = false
    @State private var notice: Notice?
    @State private var selection = LibrarySelection()
    @State private var confirmsUnread = false
    @State private var confirmsDelete = false
    @State private var saveTick = 0
    @FocusState private var isSearchFocused: Bool
    private let router = AppRouter.shared
    @State private var isDropTargeted = false

    private struct Notice {
        let title: String
        let message: String
    }

    var body: some View {
        shelvesView
            .environment(selection)
            .fullScreenCover(item: $openedBook) { book in
                ReaderView(book: book) { recap = $0.isWorthShowing ? $0 : nil }
            }
            .reviewSheet(for: $finishedBook)
            .task { openRoutedBook() }
            .onChange(of: router.bookToOpen) { openRoutedBook() }
            .sheet(isPresented: $showsSettings) { SettingsView() }
            .navigationDestination(item: $detailBook) { book in
                BookDetailView(
                    book: book,
                    filterLibrary: {
                        filter = $0
                        detailBook = nil
                    })
            }
            .navigationDestination(isPresented: $showsStats) { StatsView() }
            .confirmationDialog(
                "Delete \(bookToDelete?.title ?? "this book")?", isPresented: deleteIsShown, titleVisibility: .visible
            ) {
                Button("Delete", role: .destructive) {
                    if let book = bookToDelete, !BookActions.delete(book, context: context) {
                        notice = Notice(title: "Couldn't delete", message: "The book was kept. Try again in a moment.")
                    }
                    bookToDelete = nil
                    refresh()
                }
            } message: {
                Text("This removes the book and its file from Folio. The original file is not touched.")
            }
            .confirmationDialog(
                "Mark \(selection.count) books as unread?", isPresented: $confirmsUnread, titleVisibility: .visible
            ) {
                Button("Mark unread", role: .destructive, action: markSelectedUnread)
            } message: {
                Text("Their progress and place in the book start over.")
            }
            .confirmationDialog("Delete \(selection.count) books?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                Button("Delete", role: .destructive, action: deleteSelected)
            } message: {
                Text("This removes the books and their files from Folio. The original files are not touched.")
            }
            .renameAlert(for: $bookToRename, onRenamed: refresh)
            .alert("Import", isPresented: summaryIsShown) {
                Button("OK") { importSession.summary = nil }
            } message: {
                Text(importSession.summary ?? "")
            }
            .alert(
                notice?.title ?? "", isPresented: Binding(get: { notice != nil }, set: { if !$0 { notice = nil } }), presenting: notice
            ) { _ in
                Button("OK") {}
            } message: {
                Text($0.message)
            }
            .onReceive(NotificationCenter.default.publisher(for: ModelContext.didSave)) { _ in saveTick += 1 }
            .task(id: saveTick) {
                guard saveTick > 0 else { return }
                try? await Task.sleep(for: .milliseconds(250))
                // A book read from its details or the stats refreshes the library when they close.
                if !Task.isCancelled, openedBook == nil, detailBook == nil, !showsStats { refresh() }
            }
            .onAppear(perform: refresh)
            .onChange(of: books.count) { refresh() }
            .onChange(of: section) {
                selection.end()
                rebuild()
            }
            .onChange(of: sort) { rebuild() }
            .onChange(of: filter) { rebuild() }
            .onChange(of: openedBook) {
                if openedBook == nil { refresh() }
            }
            .onChange(of: detailBook) {
                if detailBook == nil { refresh() }
            }
            .onChange(of: searchText) { rebuild() }
    }

    private var shelvesView: some View {
        let coverWidth: CGFloat = sizeClass == .regular ? 170 : 130
        return ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                LibraryHeader(
                    title: section.title, subtitle: section == .all ? countLine : "", searchText: $searchText,
                    isSearchFocused: $isSearchFocused, sort: $sort, filter: $filter, facts: facts, isImporting: importSession.isImporting,
                    importBooks: { isPickingFiles = true }, showStats: { showsStats = true }, showSettings: { showsSettings = true },
                    select: { selection.begin() })
                if filter.isActive {
                    LibraryActiveFilters(filter: $filter)
                }
                if filter.isActive, booksWithoutData > 0 {
                    Text("No book data yet for ^[\(booksWithoutData) book](inflect: true). Tag and mood filters skip them, hide filters keep them.")
                        .font(.footnote).foregroundStyle(Color.inkSoft)
                }
                if let continueBook {
                    ContinueReadingCard(book: continueBook, timeLeft: continueTimeLeft) { openedBook = $0 }
                }
                if showsSummary {
                    StatsSummaryCard(summary: summary) { showsStats = true }
                }
                if shelves.isEmpty {
                    LibraryEmptyState(
                        section: section, searchText: searchText, hasBooks: !books.isEmpty, hasFilters: filter.isActive,
                        importBooks: { isPickingFiles = true }, clearFilters: { filter = LibraryFilter() })
                } else {
                    ForEach(shelves) { shelf in
                        ShelfSection(
                            shelf: shelf, coverWidth: coverWidth, actions: cardActions, ratings: facts.ratings,
                            showsStatusLabel: section.status == nil || !searchText.isEmpty,
                            seeAll: shelf.id == "recent" ? { sort = .added } : nil)
                    }
                }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 16)
        }
        .scrollDismissesKeyboard(.interactively)
        .onChange(of: goal) { refresh() }
        .recapToast($recap)
        .background(Color.pageCream)
        .background {
            LibraryShortcuts(
                focusSearch: { isSearchFocused = true }, importBooks: { isPickingFiles = true },
                selectAll: selection.isActive ? { selection.selectAll(shownBookIDs) } : nil,
                endSelection: selection.isActive ? { selection.end() } : nil)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if selection.isActive {
                SelectionBar(
                    count: selection.count, total: shownBookIDs.count, markFinished: markSelectedFinished,
                    markUnread: { confirmsUnread = true }, delete: { confirmsDelete = true },
                    toggleAll: { selection.count == shownBookIDs.count ? selection.clear() : selection.selectAll(shownBookIDs) },
                    done: { selection.end() })
            }
        }
        .fileImporter(isPresented: $isPickingFiles, allowedContentTypes: [.epub], allowsMultipleSelection: true) { result in
            guard case .success(let urls) = result else { return }
            Task { await importSession.importFiles(urls, context: context) }
        }
        .overlay {
            if isDropTargeted {
                RoundedRectangle(cornerRadius: CornerRadius.inner)
                    .strokeBorder(Color.accentCoral, style: StrokeStyle(lineWidth: 3, dash: [10, 6]))
                    .padding(8)
                    .allowsHitTesting(false)
            }
        }
        .dropDestination(for: URL.self) { urls, _ in
            let epubs = ImportSession.epubFiles(in: urls)
            guard !epubs.isEmpty else {
                notice = Notice(title: "Nothing to import", message: "Folio can only add EPUB files. None were found in what you dropped.")
                return false
            }
            Task { await importSession.importFiles(epubs, context: context) }
            return true
        } isTargeted: {
            isDropTargeted = $0
        }
    }

    private var summaryIsShown: Binding<Bool> {
        Binding(get: { importSession.summary != nil }, set: { if !$0 { importSession.summary = nil } })
    }

    private var deleteIsShown: Binding<Bool> {
        Binding(get: { bookToDelete != nil }, set: { if !$0 { bookToDelete = nil } })
    }

    /// Opens the book a Siri or Shortcuts request named.
    private func openRoutedBook() {
        guard let id = router.bookToOpen else { return }
        router.bookToOpen = nil
        openedBook = BookLookup.book(id: id, context: context)
    }

    private var cardActions: BookCardActions {
        BookCardActions(
            open: { openedBook = $0 },
            showDetails: { detailBook = $0 },
            rename: { bookToRename = $0 },
            setStatus: { status, book in
                let session = BookActions.setStatus(status, for: book, context: context)
                if status == .finished, let session { finishedBook = FinishedBook(session: session, title: book.title) }
                refresh()
            },
            delete: { bookToDelete = $0 },
            toggleSelection: { selection.toggle($0.id) },
            select: { selection.begin(with: $0.id) })
    }

    private func selectedBooks() -> [Book] {
        books.filter { selection.contains($0.id) }
    }

    private func markSelectedFinished() {
        BookActions.setStatus(.finished, for: selectedBooks(), context: context)
        selection.end()
        refresh()
    }

    private func markSelectedUnread() {
        BookActions.setStatus(.unread, for: selectedBooks(), context: context)
        selection.end()
        refresh()
    }

    private func deleteSelected() {
        let chosen = selectedBooks()
        let failed = BookActions.delete(chosen, context: context)
        if failed > 0 {
            notice = Notice(title: "Couldn't delete", message: "\(failed) of \(chosen.count) books were kept. Try again in a moment.")
        }
        selection.end()
        refresh()
    }

    /// Reloads what the shelves lean on, then rebuilds them. Search, sort and filter changes only rebuild.
    private func refresh() {
        facts = LibraryFacts.load(context: context)
        booksWithoutData = books.count { !facts.lookedUp.contains($0.id) }
        let reading = books.count { $0.status == .reading }
        countLine = "\(books.count) \(books.count == 1 ? "book" : "books")" + (reading > 0 ? ", \(reading) reading" : "")
        summary = HomeStats.summary(goal: goal, context: context)
        rebuild()
    }

    private func rebuild() {
        let isPlain = section == .all && searchText.isEmpty && sort == .recommended && !filter.isActive
        continueBook = isPlain ? BookLookup.current(context: context) : nil
        continueTimeLeft = HomeStats.timeLeft(for: continueBook, context: context)
        showsSummary = isPlain && !books.isEmpty
        shelves = BookShelf.make(
            from: books, section: section, search: searchText, sort: sort, filter: filter, facts: facts, featured: continueBook)
        shownBookIDs = Array(Set(shelves.flatMap(\.books).map(\.id)))
    }
}

#if DEBUG
    #Preview("Library") {
        NavigationStack { LibraryView(section: .constant(.all)) }
            .previewEnvironment()
    }

    #Preview("Reading") {
        NavigationStack { LibraryView(section: .constant(.reading)) }
            .previewEnvironment()
    }

    #Preview("Empty") {
        NavigationStack { LibraryView(section: .constant(.all)) }
            .previewEnvironment(empty: true)
    }

    #Preview("Dark, largest text") {
        NavigationStack { LibraryView(section: .constant(.all)) }
            .previewEnvironment()
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
