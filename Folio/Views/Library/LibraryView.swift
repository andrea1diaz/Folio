import SwiftData
import SwiftUI
import UniformTypeIdentifiers

struct LibraryView: View {
    let section: LibrarySection

    @Environment(\.modelContext) private var context
    @Environment(\.horizontalSizeClass) private var sizeClass
    @Environment(ImportSession.self) private var importSession
    @Query(sort: \Book.addedAt, order: .reverse) private var books: [Book]
    @State private var searchText = ""
    @State private var shelves: [BookShelf] = []
    @State private var isPickingFiles = false
    @State private var openedBook: Book?
    @State private var detailBook: Book?
    @State private var bookToDelete: Book?
    @State private var finishedBook: FinishedBook?
    @State private var showsSettings = false
    @State private var showsStats = false
    private let router = AppRouter.shared
    @State private var isDropTargeted = false

    var body: some View {
        let coverWidth: CGFloat = sizeClass == .regular ? 170 : 130
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                header
                if books.isEmpty {
                    emptyLibrary
                } else if shelves.isEmpty {
                    ContentUnavailableView(searchText.isEmpty ? "Nothing here yet" : "No matches", systemImage: "magnifyingglass")
                } else {
                    ForEach(shelves) { ShelfSection(shelf: $0, coverWidth: coverWidth, actions: cardActions) }
                }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 16)
        }
        .background(Color.pageCream)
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
            guard !epubs.isEmpty else { return false }
            Task { await importSession.importFiles(epubs, context: context) }
            return true
        } isTargeted: {
            isDropTargeted = $0
        }
        .fullScreenCover(item: $openedBook) { ReaderView(book: $0) }
        .reviewSheet(for: $finishedBook)
        .task { openRoutedBook() }
        .onChange(of: router.bookToOpen) { openRoutedBook() }
        .sheet(isPresented: $showsSettings) { SettingsView() }
        .navigationDestination(item: $detailBook) { BookDetailView(book: $0) }
        .navigationDestination(isPresented: $showsStats) { StatsView() }
        .confirmationDialog(
            "Delete \(bookToDelete?.title ?? "this book")?", isPresented: deleteIsShown, titleVisibility: .visible
        ) {
            Button("Delete", role: .destructive) {
                if let book = bookToDelete { BookActions.delete(book, context: context) }
                bookToDelete = nil
                rebuild()
            }
        } message: {
            Text("This removes the book and its file from Folio. The original file is not touched.")
        }
        .alert("Import", isPresented: summaryIsShown) {
            Button("OK") { importSession.summary = nil }
        } message: {
            Text(importSession.summary ?? "")
        }
        .onAppear(perform: rebuild)
        .onChange(of: books.count) { rebuild() }
        .onChange(of: section) { rebuild() }
        .onChange(of: openedBook) {
            if openedBook == nil { rebuild() }
        }
        .onChange(of: detailBook) {
            if detailBook == nil { rebuild() }
        }
        .onChange(of: searchText) { rebuild() }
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
            setStatus: { status, book in
                let session = BookActions.setStatus(status, for: book, context: context)
                if status == .finished, let session { finishedBook = FinishedBook(session: session, title: book.title) }
                rebuild()
            },
            delete: { bookToDelete = $0 })
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(section.title).font(.tabTitle).foregroundStyle(Color.ink).accessibilityAddTraits(.isHeader)
            HStack(spacing: 12) {
                LibrarySearchField(settledText: $searchText)
                Button {
                    isPickingFiles = true
                } label: {
                    Group {
                        if importSession.isImporting {
                            ProgressView().tint(Color.onAccent)
                        } else {
                            Image(systemName: "plus").font(.title3.weight(.semibold))
                        }
                    }
                    .foregroundStyle(Color.onAccent)
                    .frame(width: 48, height: 48)
                    .background(Color.accentCoral, in: Circle())
                }
                .disabled(importSession.isImporting)
                .accessibilityLabel(importSession.isImporting ? "Importing" : "Import books")
                ReaderCircleButton(systemImage: "chart.bar", label: "Reading stats") { showsStats = true }
                ReaderCircleButton(systemImage: "gearshape", label: "Settings") { showsSettings = true }
            }
        }
    }

    private var emptyLibrary: some View {
        VStack(spacing: 16) {
            Image(systemName: "books.vertical").font(.largeTitle).foregroundStyle(Color.inkSoft)
            Text("No books yet").font(.cardTitle).foregroundStyle(Color.ink)
            Text("Import EPUB files from the Files app, or open one in Folio from the share sheet.")
                .font(.subheadline).foregroundStyle(Color.inkSoft).multilineTextAlignment(.center)
            Button("Import books") { isPickingFiles = true }
                .font(.capsuleButton)
                .foregroundStyle(Color.onAccent)
                .padding(.horizontal, 24)
                .frame(height: 48)
                .background(Color.accentCoral, in: Capsule())
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 48)
    }

    private func rebuild() {
        shelves = BookShelf.make(from: books, section: section, search: searchText)
    }
}

#if DEBUG
    #Preview("Library") {
        NavigationStack { LibraryView(section: .all) }
            .previewEnvironment()
    }

    #Preview("Reading") {
        NavigationStack { LibraryView(section: .reading) }
            .previewEnvironment()
    }

    #Preview("Empty") {
        NavigationStack { LibraryView(section: .all) }
            .previewEnvironment(empty: true)
    }

    #Preview("Dark, largest text") {
        NavigationStack { LibraryView(section: .all) }
            .previewEnvironment()
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
