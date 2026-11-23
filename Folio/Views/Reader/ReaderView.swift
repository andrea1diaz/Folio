import OSLog
import ReadiumShared
import SwiftData
import SwiftUI

struct ReaderView: View {
    let book: Book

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
    @State private var progress = 0.0
    @State private var controlsAreShown = true
    @State private var controller = ReaderController()
    @State private var sheet: ReaderSheet?
    @State private var contents: [ContentsEntry]?
    private var storedSettings = StoredReaderSettings()

    private enum ReaderSheet: Identifiable {
        case contents
        case search
        case settings
        var id: Self { self }
    }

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
                    onLocationChange: { json, value in
                        progress = value
                        if let json { saver?.record(locatorJSON: json, progress: value) }
                    },
                    onFailure: { phase = .failed },
                    onTap: { withAnimation(.easeInOut(duration: 0.2)) { controlsAreShown.toggle() } }
                )
                .ignoresSafeArea()
                .accessibilityAction(named: "Next page") { controller.turn(forward: true) }
                .accessibilityAction(named: "Previous page") { controller.turn(forward: false) }
            }
            if controlsAreShown {
                topBar
                VStack {
                    Spacer()
                    ReaderBottomBar(
                        showContents: { sheet = .contents }, showSearch: { sheet = .search }, showSettings: { sheet = .settings })
                }
            }
        }
        .overlay { shortcuts }
        .sheet(item: $sheet) { presented in
            switch presented {
            case .contents: contentsSheet
            case .search: searchSheet
            case .settings: ReaderSettingsSheet()
            }
        }
        .task {
            saver = ProgressSaver(book: book, context: context)
            book.lastOpenedAt = .now
            do {
                phase = .ready(try await PublicationLoader.open(LibraryStorage.shared.bookURL(fileName: book.fileName)))
            } catch {
                AppLog.files.error("Open failed: \(error.localizedDescription, privacy: .public)")
                phase = .failed
            }
        }
        .onDisappear { saver?.flush() }
        .onChange(of: scenePhase) {
            if scenePhase != .active { saver?.flush() }
        }
        .statusBarHidden(!controlsAreShown)
    }

    /// Invisible buttons that give the hardware keyboard its shortcuts.
    private var shortcuts: some View {
        Group {
            Button("Next page") { controller.turn(toRight: true) }.keyboardShortcut(.rightArrow, modifiers: [])
            Button("Previous page") { controller.turn(toRight: false) }.keyboardShortcut(.leftArrow, modifiers: [])
            Button("Next page") { controller.turn(forward: true) }.keyboardShortcut(.space, modifiers: [])
            Button("Previous page") { controller.turn(forward: false) }.keyboardShortcut(.space, modifiers: .shift)
            Button("Contents") { sheet = .contents }.keyboardShortcut("t")
            Button("Search in book") { sheet = .search }.keyboardShortcut("f")
            Button("Reading settings") { sheet = .settings }.keyboardShortcut(",")
            Button("Close book") { dismiss() }.keyboardShortcut("w")
            Button("Close book") { dismiss() }.keyboardShortcut(.cancelAction)
        }
        .opacity(0)
        .frame(width: 0, height: 0)
        .accessibilityHidden(true)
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
            Text(progress, format: .percent.precision(.fractionLength(0)))
                .font(.chip)
                .foregroundStyle(Color.ink)
                .padding(.horizontal, 12)
                .frame(height: 48)
                .background(Color.cardCream, in: Capsule())
                .accessibilityLabel("\(Int(progress * 100)) percent read")
        }
        .padding(.horizontal, 24)
        .padding(.top, 8)
        .transition(.opacity)
    }
}
