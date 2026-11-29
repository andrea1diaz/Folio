import OSLog
import ReadiumShared
import SwiftData
import SwiftUI

struct ReaderView: View {
    let book: Book
    /// Hands the sitting's time and pages to the screen underneath once the reader closes.
    var onClose: (SittingRecap) -> Void = { _ in }

    private enum Phase {
        case loading
        case ready(Publication)
        case failed
    }

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @State private var phase = Phase.loading
    @State private var saver: ProgressSaver?
    @State private var tracker: ReadingTimeTracker?
    /// The book's pace when it opened, for the time left in the top bar.
    @State private var pace = BookPace([])
    @State private var timeLeft: Int?
    @State private var progress = 0.0
    @State private var controlsAreShown = true
    @State private var controller = ReaderController()
    @State private var sheet: ReaderSheet?
    @State private var contents: [ContentsEntry]?
    @State private var annotations: ReaderAnnotations?
    @State private var finishedBook: FinishedBook?
    private var storedSettings = StoredReaderSettings()

    var body: some View {
        ZStack(alignment: .top) {
            Color.pageCream.ignoresSafeArea()
            switch phase {
            case .loading:
                ProgressView().tint(Color.ink)
            case .failed:
                ContentUnavailableView(
                    "Couldn't open this book", systemImage: "exclamationmark.triangle",
                    description: Text("The file may be damaged or protected."))
            case .ready(let publication):
                EPUBNavigatorView(
                    publication: publication, initialLocatorJSON: book.lastLocatorJSON,
                    settings: storedSettings.value, controller: controller,
                    onLocationChange: { json, value, position in
                        progress = value
                        tracker?.pageChanged(position: position, progress: value)
                        timeLeft = pace.secondsLeft(at: value)
                        annotations?.dismissPopover()
                        if let json { saver?.record(locatorJSON: json, progress: value) }
                    },
                    onFailure: { phase = .failed },
                    onTap: {
                        if annotations?.popover != nil {
                            annotations?.dismissPopover()
                        } else {
                            withAnimation(.easeInOut(duration: 0.2)) { controlsAreShown.toggle() }
                        }
                    },
                    onSelection: { annotations?.select($0) },
                    onHighlightTapped: { annotations?.tapHighlight(id: $0, frame: $1) }
                )
                .ignoresSafeArea()
                .accessibilityAction(named: "Next page") { controller.turn(forward: true) }
                .accessibilityAction(named: "Previous page") { controller.turn(forward: false) }
                .accessibilityAction(named: "Highlight selection") { annotations?.highlightCurrentSelection() }
                .accessibilityAction(named: "Bookmark this page") { annotations?.bookmarks.toggle() }
            }
            if controlsAreShown {
                topBar
                VStack {
                    Spacer()
                    ReaderBottomBar(
                        isBookmarked: annotations?.bookmarks.isCurrentPageBookmarked ?? false,
                        showContents: { sheet = .contents }, showSearch: { sheet = .search },
                        toggleBookmark: { annotations?.bookmarks.toggle() }, showAnnotations: { sheet = .annotations },
                        showSettings: { sheet = .settings })
                }
            }
        }
        .overlay { ReaderShortcuts(controller: controller, annotations: annotations, sheet: $sheet, close: { dismiss() }) }
        .overlay { if let annotations { PopoverLayer(annotations: annotations) } }
        .undoToast(annotations, bottomPadding: 96, isActive: sheet == nil)
        .sheet(item: $sheet) { presented in
            switch presented {
            case .contents: contentsSheet
            case .search: searchSheet
            case .annotations: annotationsSheet
            case .settings: ReaderSettingsSheet()
            }
        }
        .reviewSheet(for: $finishedBook)
        .sheet(item: commentTarget) { highlight in
            CommentSheet(
                quote: highlight.quote, color: highlight.color, comment: highlight.comment,
                onSave: { annotations?.saveComment($0) }, onCancel: { annotations?.cancelComment() })
        }
        .task {
            saver = ProgressSaver(book: book, context: context)
            tracker = ReadingTimeTracker(bookID: book.id, context: context)
            pace = BookPace(ReadingDayStore.records(for: book.id, context: context))
            controller.onReachedEnd = { finishBook() }
            annotations = ReaderAnnotations(
                store: AnnotationStore(bookID: book.id, context: context), controller: controller,
                chapterTitle: { await chapterTitle(forHref: $0, title: $1) })
            book.lastOpenedAt = .now
            do {
                phase = .ready(try await PublicationLoader.open(LibraryStorage.shared.bookURL(fileName: book.fileName)))
                tracker?.start()
            } catch {
                AppLog.files.error("Open failed: \(error.localizedDescription, privacy: .public)")
                phase = .failed
            }
        }
        .onDisappear {
            suspend()
            if let tracker { onClose(tracker.sitting) }
        }
        .onChange(of: scenePhase) {
            if scenePhase == .active {
                // Only an open book counts, never the loading or "couldn't open" screen.
                if case .ready = phase { tracker?.start() }
            } else {
                suspend()
            }
        }
        .statusBarHidden(!controlsAreShown)
    }

    /// Keeps the position and the time read, for when the reader closes or the app leaves the foreground.
    private func suspend() {
        saver?.flush()
        tracker?.pause()
    }

    @ViewBuilder private var annotationsSheet: some View {
        if let annotations {
            AnnotationsSheet(annotations: annotations, bookTitle: book.title, authors: book.authorLine, onJump: { go(toLocatorJSON: $0) })
        }
    }

    private var commentTarget: Binding<Highlight?> {
        Binding(
            get: { annotations?.editingComment },
            set: { if $0 == nil { annotations?.cancelComment() } })
    }

    private func chapterTitle(forHref href: String, title: String?) async -> String {
        if let title, !title.isEmpty { return title }
        guard case .ready(let publication) = phase else { return "" }
        return TableOfContents.title(forHref: href, in: await loadContents(of: publication)) ?? ""
    }

    @ViewBuilder private var contentsSheet: some View {
        if case .ready(let publication) = phase {
            ContentsSheet(
                load: { await loadContents(of: publication) }, currentHref: controller.currentHref,
                onSelect: { go(toLocatorJSON: $0.locatorJSON) })
        }
    }

    @ViewBuilder private var searchSheet: some View {
        if case .ready(let publication) = phase {
            SearchSheet(
                isAvailable: BookSearch.isAvailable(in: publication),
                search: { await BookSearch.hits(for: $0, in: publication) },
                onSelect: { go(toLocatorJSON: $0.locatorJSON) })
        }
    }

    /// The contents don't change while a book is open, so they are read once per reader session.
    private func loadContents(of publication: Publication) async -> [ContentsEntry] {
        if let contents { return contents }
        let loaded = await TableOfContents.entries(of: publication)
        contents = loaded
        return loaded
    }

    /// The last page was reached: the book is finished, and a book not finished before is asked for a rating and review.
    private func finishBook() {
        guard book.status != .finished else { return }
        finishedBook = BookActions.setStatus(.finished, for: book, context: context).map { FinishedBook(session: $0, title: book.title) }
        UIAccessibility.post(notification: .announcement, argument: "You finished the book")
    }

    private func go(toLocatorJSON json: String) {
        sheet = nil
        controller.go(toLocatorJSON: json)
    }

    private var topBar: some View {
        HStack(spacing: 12) {
            ReaderCircleButton(systemImage: "chevron.down", label: "Close book") { dismiss() }
            Text(book.title)
                .font(.rowTitle)
                .foregroundStyle(Color.ink)
                .lineLimit(1)
                .frame(maxWidth: .infinity)
            HStack(spacing: 8) {
                Text(progress, format: .percent.precision(.fractionLength(0))).foregroundStyle(Color.ink)
                if let timeLeft { Text("\(ReadingDurationText.short(timeLeft)) left").foregroundStyle(Color.inkSoft) }
            }
            .font(.chip)
            .lineLimit(1)
            .padding(.horizontal, 12)
            .frame(minHeight: 48)
            .background(Color.cardCream, in: Capsule())
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(
                "\(Int(progress * 100)) percent read" + (timeLeft.map { ", about \(ReadingDurationText.spoken($0)) left" } ?? ""))
        }
        .padding(.horizontal, 24)
        .padding(.top, 8)
        .transition(.opacity)
    }
}
