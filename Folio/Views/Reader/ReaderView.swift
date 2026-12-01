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
    @State private var chapter = ""
    @State private var chapterStarts: [Double] = []
    /// Where the reader was before the last jump, offered for a few seconds as "Back to".
    @State private var jumpBack: ReaderLocation?
    @State private var autoTurner: AutoTurner?
    private var storedSettings = StoredReaderSettings()

    private static let jumpBackSeconds = 8

    var body: some View {
        ZStack(alignment: .top) {
            Color.studioCream.ignoresSafeArea()
            switch phase {
            case .loading:
                ProgressView().tint(Color.studioInk)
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
                        refreshChapter()
                        annotations?.dismissPopover()
                        autoTurner?.restart()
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
                ReaderTopBar(title: book.title, chapter: chapter, progress: progress, timeLeft: timeLeft, close: { dismiss() })
                    .padding(.horizontal, 24)
                    .padding(.top, 8)
                    .transition(.opacity)
                VStack(spacing: 8) {
                    Spacer()
                    if let jumpBack, annotations?.store.lastDeleted == nil {
                        JumpBackButton(position: jumpBack.position) { goBack(to: jumpBack) }
                    }
                    ReaderScrubber(
                        progress: progress, chapterStarts: chapterStarts,
                        chapterTitle: { TableOfContents.entry(at: $0, in: contents ?? [])?.title ?? "" },
                        onCommit: { position in
                            rememberJumpOrigin()
                            controller.go(toProgression: position)
                        }
                    )
                    .frame(maxWidth: 640)
                    .padding(.horizontal, 32)
                    ReaderBottomBar(
                        isBookmarked: annotations?.bookmarks.isCurrentPageBookmarked ?? false,
                        showContents: { sheet = .contents }, showSearch: { sheet = .search },
                        toggleBookmark: { annotations?.bookmarks.toggle() }, showAnnotations: { sheet = .annotations },
                        showSettings: { sheet = .settings }, isAutoTurning: autoTurner?.isOn ?? false,
                        isAutoTurnPaused: autoTurner?.isPaused ?? false, autoTurnSeconds: storedSettings.autoTurnPace,
                        toggleAutoTurn: { autoTurner?.toggle() }, holdAutoTurn: { autoTurner?.setHold(.textOptions, isActive: $0) })
                }
                .padding(.bottom, 16)
                .transition(.opacity)
            }
        }
        .overlay { ReaderShortcuts(controller: controller, close: { dismiss() }) }
        .overlay { if let annotations { PopoverLayer(annotations: annotations) } }
        .overlay(alignment: .bottomTrailing) {
            if let autoTurner, autoTurner.isOn {
                AutoTurnRing(turner: autoTurner)
                    .padding(.trailing, 12)
                    .padding(.bottom, 8)
                    .transition(.opacity)
            }
        }
        .undoToast(annotations, bottomPadding: ReaderChrome.toastBottom, isActive: sheet == nil)
        // Outside the controls, so hiding and showing them doesn't restart the time "Back to" stays.
        .task(id: jumpBack) {
            guard jumpBack != nil else { return }
            try? await Task.sleep(for: .seconds(Self.jumpBackSeconds))
            guard !Task.isCancelled else { return }
            jumpBack = nil
        }
        // The controls take the page's colors, so Night gets dark controls whatever the app's appearance.
        .environment(\.colorScheme, storedSettings.value.theme == .night ? .dark : .light)
        .focusedSceneValue(\.readerActions, readerActions())
        .sheet(item: $sheet) { presented in
            ReaderSheetContent(
                sheet: presented, book: book, publication: openPublication(), annotations: annotations,
                currentHref: controller.currentHref, loadContents: { await loadContents(of: $0) }, onJump: { go(toLocatorJSON: $0) })
        }
        .reviewSheet(for: $finishedBook)
        .sheet(item: commentTarget) { highlight in
            CommentSheet(
                quote: highlight.quote, color: highlight.color, comment: highlight.comment,
                onSave: { annotations?.saveComment($0) }, onCancel: { annotations?.cancelComment() })
        }
        .sheet(item: lookUpTerm()) { DictionarySheet(term: $0.text).ignoresSafeArea() }
        .onChange(of: isShowingSheet()) { autoTurner?.setHold(.sheet, isActive: $1) }
        .onChange(of: annotations?.popover != nil) { autoTurner?.setHold(.popover, isActive: $1) }
        .onChange(of: storedSettings.autoTurnPace.wrappedValue) { autoTurner?.seconds = AutoTurnPace.clamped($1) }
        .task {
            saver = ProgressSaver(book: book, context: context)
            tracker = ReadingTimeTracker(bookID: book.id, context: context)
            pace = BookPace(ReadingDayStore.records(for: book.id, context: context))
            controller.onReachedEnd = { finishBook() }
            autoTurner = AutoTurner(turn: { [controller] in await controller.turnPage(forward: true) })
            autoTurner?.seconds = AutoTurnPace.clamped(storedSettings.autoTurnPace.wrappedValue)
            annotations = ReaderAnnotations(
                store: AnnotationStore(bookID: book.id, context: context), controller: controller, bookTitle: book.title,
                authors: book.authorLine, chapterTitle: { await chapterTitle(forHref: $0, title: $1) })
            book.lastOpenedAt = .now
            do {
                let publication = try await PublicationLoader.open(LibraryStorage.shared.bookURL(fileName: book.fileName))
                phase = .ready(publication)
                tracker?.start()
                chapterStarts = TableOfContents.chapterStarts(in: await loadContents(of: publication))
                refreshChapter()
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

    /// Keeps the position and the time read and turns auto-turn off, for when the reader closes or the app leaves the foreground.
    private func suspend() {
        saver?.flush()
        tracker?.pause()
        autoTurner?.stop()
    }

    /// Any sheet over the page holds auto-turn until it closes.
    private func isShowingSheet() -> Bool {
        sheet != nil || finishedBook != nil || annotations?.editingComment != nil || annotations?.lookUp != nil
    }

    private var commentTarget: Binding<Highlight?> {
        Binding(
            get: { annotations?.editingComment },
            set: { if $0 == nil { annotations?.cancelComment() } })
    }

    private func lookUpTerm() -> Binding<LookUpTerm?> {
        Binding(get: { annotations?.lookUp }, set: { annotations?.lookUp = $0 })
    }

    private func chapterTitle(forHref href: String, title: String?) async -> String {
        guard case .ready(let publication) = phase else { return title ?? "" }
        return TableOfContents.chapterTitle(title: title, href: href, in: await loadContents(of: publication))
    }

    private func refreshChapter() {
        guard let location = controller.currentLocation else { return }
        chapter = TableOfContents.chapterTitle(title: location.title, href: location.href, in: contents ?? [])
    }

    private func readerActions() -> ReaderActions {
        ReaderActions(
            showContents: { sheet = .contents }, showSearch: { sheet = .search }, showAnnotations: { sheet = .annotations },
            showSettings: { sheet = .settings }, toggleBookmark: { annotations?.bookmarks.toggle() },
            highlightSelection: { annotations?.highlightCurrentSelection() }, previousChapter: { stepChapter(forward: false) },
            nextChapter: { stepChapter(forward: true) }, isAutoTurning: autoTurner?.isOn ?? false,
            toggleAutoTurn: { autoTurner?.toggle() }, close: { dismiss() })
    }

    private func stepChapter(forward: Bool) {
        guard let href = controller.currentHref, let entry = TableOfContents.neighbor(of: href, in: contents ?? [], forward: forward)
        else { return }
        controller.go(toLocatorJSON: entry.locatorJSON)
    }

    private func openPublication() -> Publication? {
        guard case .ready(let publication) = phase else { return nil }
        return publication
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
        autoTurner?.stop()
        guard book.status != .finished else { return }
        finishedBook = BookActions.setStatus(.finished, for: book, context: context).map { FinishedBook(session: $0, title: book.title) }
        UIAccessibility.post(notification: .announcement, argument: "You finished the book")
    }

    private func go(toLocatorJSON json: String) {
        sheet = nil
        rememberJumpOrigin()
        controller.go(toLocatorJSON: json)
    }

    /// Keeps where the reader was before a run of jumps, so several scrubs or VoiceOver steps still go back to the start.
    private func rememberJumpOrigin() {
        if jumpBack == nil { jumpBack = controller.currentLocation }
    }

    private func goBack(to location: ReaderLocation) {
        jumpBack = nil
        controller.go(toLocatorJSON: location.locatorJSON)
    }
}
