import SwiftData
import SwiftUI
import UniformTypeIdentifiers

struct LibraryView: View {
    @Binding var section: LibrarySection

    @Environment(\.modelContext) private var context
    @Environment(ImportSession.self) private var importSession
    @Query(sort: \Book.addedAt, order: .reverse) private var books: [Book]
    @State private var searchText = ""
    @State private var shelves: [BookShelf] = []
    @State private var sort = LibrarySort.recommended
    @State private var filter = LibraryFilter()
    @State private var countLine = ""
    @State private var greeting = ""
    @State private var categories: [LibraryCategory] = []
    @State private var alsoReading: [Book] = []
    /// The row opened whole with "View all", nil for the usual shelves.
    @State private var focusedShelf: String?
    @State private var scroll = ScrollPosition(edge: .top)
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
    @State private var bookToMarkUnread: Book?
    @State private var finishedBook: FinishedBook?
    @State private var showsSettings = false
    @State private var showsStats = false
    @State private var notice: Notice?
    @State private var selection = LibrarySelection()
    @State private var saveTick = 0
    @FocusState private var isSearchFocused: Bool
    private let router = AppRouter.shared
    @State private var isDropTargeted = false

    private struct Notice {
        let title: String
        let message: String
    }

    var body: some View {
        refreshing(libraryScroll())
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
                "Mark \(bookToMarkUnread?.title ?? "this book") as unread?", isPresented: unreadIsShown, titleVisibility: .visible
            ) {
                Button("Mark unread", role: .destructive) {
                    if let book = bookToMarkUnread { BookActions.setStatus(.unread, for: book, context: context) }
                    bookToMarkUnread = nil
                    refresh()
                }
            } message: {
                Text("Its progress and place in the book start over.")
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
    }

    /// What rebuilds the shelves: saves, the section, sort, filter and search, and closing a book, its details or "View all".
    private func refreshing(_ content: some View) -> some View {
        content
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
                showNewShelves()
            }
            .onChange(of: sort) { showNewShelves() }
            .onChange(of: filter) { showNewShelves() }
            .onChange(of: focusedShelf) {
                rebuild()
                withAnimation { scroll.scrollTo(edge: .top) }
            }
            .onChange(of: openedBook) {
                if openedBook == nil { refresh() }
            }
            .onChange(of: detailBook) {
                if detailBook == nil { refresh() }
            }
            .onChange(of: searchText) { showNewShelves() }
    }

    /// The scrolling library with its import, drop and selection plumbing, split from `body` so it type-checks quickly.
    private func libraryScroll() -> some View {
        ScrollView {
            VStack(spacing: 0) {
                LibraryHeader(
                    title: section == .all ? greeting : section.title, subtitle: countLine, searchText: $searchText,
                    isSearchFocused: $isSearchFocused, sort: $sort, filter: $filter, facts: facts, isImporting: importSession.isImporting,
                    isSelecting: selection.isActive, importBooks: { isPickingFiles = true }, showStats: { showsStats = true },
                    showSettings: { showsSettings = true }, toggleSelecting: { selection.isActive ? selection.end() : selection.begin() })
                LibraryShelves(
                    section: section, searchText: searchText, filter: $filter, categories: showsSummary ? categories : [],
                    booksWithoutData: booksWithoutData, continueBook: continueBook, continueTimeLeft: continueTimeLeft, alsoReading: alsoReading,
                    summary: showsSummary ? summary : nil, shelves: shelves, hasBooks: !books.isEmpty, isFocused: focusedShelf != nil,
                    actions: cardActions, ratings: facts.ratings, chooseCategory: choose, showAllReading: { section = .reading },
                    showStats: { showsStats = true }, importBooks: { isPickingFiles = true }, viewAll: { focusedShelf = $0 },
                    back: { focusedShelf = nil })
            }
        }
        .scrollPosition($scroll)
        .scrollDismissesKeyboard(.interactively)
        .onChange(of: goal) { refresh() }
        .recapToast($recap)
        .background(Color.studioCream)
        .safeAreaInset(edge: .top, spacing: 0) { Color.clear.frame(height: 0).background(Color.studioSage) }
        .background {
            LibraryShortcuts(
                focusSearch: { isSearchFocused = true }, importBooks: { isPickingFiles = true },
                selectAll: selection.isActive ? { selection.selectAll(shownBookIDs) } : nil,
                endSelection: selection.isActive ? { selection.end() } : nil)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            SelectionBarHost(shownBookIDs: shownBookIDs, markFinished: markSelectedFinished, markUnread: markSelectedUnread, delete: deleteSelected)
        }
        .fileImporter(isPresented: $isPickingFiles, allowedContentTypes: [.epub], allowsMultipleSelection: true) { result in
            guard case .success(let urls) = result else { return }
            Task { await importSession.importFiles(urls, context: context) }
        }
        .overlay {
            if isDropTargeted {
                RoundedRectangle(cornerRadius: CornerRadius.inner)
                    .strokeBorder(Color.studioInk, style: StrokeStyle(lineWidth: 3, dash: [10, 6]))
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

    private var unreadIsShown: Binding<Bool> {
        Binding(get: { bookToMarkUnread != nil }, set: { if !$0 { bookToMarkUnread = nil } })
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
                // Going back to unread loses the place in the book, so it asks first.
                if status == .unread {
                    bookToMarkUnread = book
                    return
                }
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

    /// A section tile switches to it, a mood or tag tile filters by it.
    private func choose(_ category: LibraryCategory) {
        switch category.kind {
        case .section(let chosen): section = chosen
        case .mood(let mood): filter.moods.insert(mood)
        case .tag(let tag): filter.tags.insert(tag)
        }
    }

    /// After a section, sort, filter or search change: closes a View all row, which rebuilds through its own change, or
    /// rebuilds now, and goes back to the top.
    private func showNewShelves() {
        if focusedShelf == nil { rebuild() } else { focusedShelf = nil }
        withAnimation { scroll.scrollTo(edge: .top) }
    }

    /// Reloads what the shelves lean on, then rebuilds them. Search, sort and filter changes only rebuild.
    private func refresh() {
        facts = LibraryFacts.load(context: context)
        booksWithoutData = books.count { !facts.lookedUp.contains($0.id) }
        summary = HomeStats.summary(goal: goal, context: context)
        categories = LibraryCategory.make(books: books, facts: facts)
        greeting = LibraryGreeting.text(for: .now)
        rebuild()
    }

    private func rebuild() {
        if let status = section.status {
            countLine = LibraryGreeting.countLine(books: books.count { $0.status == status })
        } else {
            countLine = LibraryGreeting.countLine(
                books: books.count, reading: books.count { $0.status == .reading }, streak: summary.streak.current)
        }
        let isPlain = section == .all && searchText.isEmpty && sort == .recommended && !filter.isActive && focusedShelf == nil
        continueBook = isPlain ? BookLookup.current(context: context) : nil
        continueTimeLeft = HomeStats.timeLeft(for: continueBook, context: context)
        alsoReading = continueBook == nil ? [] : BookShelf.alsoReading(from: books, featured: continueBook)
        showsSummary = isPlain && !books.isEmpty
        shelves = BookShelf.make(
            from: books, section: section, search: searchText, sort: sort, filter: filter, facts: facts, featured: continueBook,
            focus: focusedShelf)
        // The row opened with View all can empty out, such as Finished after its last book is marked unread.
        if focusedShelf != nil, shelves.isEmpty {
            self.focusedShelf = nil
            return
        }
        shownBookIDs = Array(Set(shelves.flatMap(\.books).map(\.id)))
        // A search or filter can hide ticked books, which must not be marked or deleted out of sight.
        selection.keep(shownBookIDs)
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
