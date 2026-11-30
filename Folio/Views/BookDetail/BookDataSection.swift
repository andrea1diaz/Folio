import SwiftData
import SwiftUI

/// A book's public data on the detail screen. A book never looked up is fetched when its details open, after that only Refresh asks again,
/// every source or one.
struct BookDataSection: View {
    let book: Book
    var tokens: any TokenStore = KeychainTokenStore.hardcover
    var filterLibrary: ((LibraryFilter) -> Void)?

    @Environment(\.modelContext) private var context
    @State private var snapshots: [BookDataSnapshot] = []
    @State private var agreement: [String] = []
    @State private var notices: [BookDataSource: BookDataOutcome] = [:]
    @State private var isLoading = false
    @State private var refresh: Task<Void, Never>?
    @State private var showsSettings = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Book info").font(.rowTitle).foregroundStyle(Color.ink).accessibilityAddTraits(.isHeader)
            if !agreement.isEmpty { BookDataAgreementCard(values: agreement) }
            ForEach(BookDataSource.allCases, id: \.self) { source in card(for: source) }
            if isLoading {
                HStack(spacing: 8) {
                    ProgressView()
                    Text("Looking up this book").font(.subheadline).foregroundStyle(Color.inkSoft)
                }
                .accessibilityElement(children: .combine)
            } else if !snapshots.isEmpty || !notices.isEmpty {
                refreshButton
            }
        }
        .task(id: book.id) {
            reload()
            if snapshots.isEmpty {
                await lookUp()
            } else if !snapshots.contains(where: { $0.source == .hardcover }), tokens.token() == nil {
                notices[.hardcover] = .needsToken
            }
        }
        .onDisappear { refresh?.cancel() }
        .sheet(isPresented: $showsSettings) { SettingsView() }
    }

    private var refreshButton: some View {
        Button {
            refresh = Task { await lookUp(from: Set(BookDataSource.allCases)) }
        } label: {
            Label("Refresh", systemImage: "arrow.clockwise")
                .font(.capsuleButton)
                .foregroundStyle(Color.ink)
                .padding(.horizontal, 20)
                .frame(minHeight: 48)
                .background(Color.cardCream, in: Capsule())
        }
    }

    @ViewBuilder private func card(for source: BookDataSource) -> some View {
        if let snapshot = snapshots.first(where: { $0.source == source }) {
            BookDataCard(
                snapshot: snapshot, isLoading: isLoading, refresh: { refresh = Task { await lookUp(from: [source]) } },
                filterLibrary: filterLibrary)
        } else if notices[source] == .needsToken {
            BookDataNoticeCard(
                source: source, message: "Add your Hardcover token in Settings to get its data.", actionTitle: "Open Settings",
                action: { showsSettings = true })
        } else if notices[source] == .tokenRejected {
            BookDataNoticeCard(
                source: source, message: "Hardcover didn't accept the saved token. Paste it again in Settings.",
                actionTitle: "Open Settings", action: { showsSettings = true })
        } else if notices[source] == .failed {
            BookDataNoticeCard(source: source, message: "Couldn't reach \(source.name). Try Refresh in a moment.")
        } else if !isLoading && !snapshots.isEmpty {
            BookDataNoticeCard(source: source, message: "Not checked yet. Tap Refresh.")
        }
    }

    private func reload() {
        snapshots = BookDataStore.snapshots(for: book.id, context: context)
        agreement = BookDataAgreement.shared(snapshots.filter(\.isFound).map { $0.moods + $0.tags })
    }

    private func lookUp(from sources: Set<BookDataSource> = Set(BookDataSource.allCases)) async {
        isLoading = true
        defer { isLoading = false }
        let query = BookQuery(title: book.title, authors: book.authors, isbn: book.isbn)
        let results = await BookDataFetcher(tokens: tokens).fetch(query, from: sources)
        guard !Task.isCancelled else { return }
        BookDataStore.store(results, for: book.id, context: context)
        reload()
        for source in sources { notices[source] = nil }
        notices.merge(results.filter { [.needsToken, .tokenRejected, .failed].contains($0.value) }) { $1 }
        let answered = results.values.contains { if case .found = $0 { true } else { $0 == .notFound } }
        UIAccessibility.post(notification: .announcement, argument: answered ? "Book info loaded" : "Couldn't load book info")
    }
}

#if DEBUG
    #Preview("Book info") {
        NavigationStack {
            ScrollView { BookDataSection(book: PreviewData.samples[2]).padding() }.background(Color.pageCream)
        }
        .previewEnvironment()
    }

    #Preview("Dark, largest text") {
        NavigationStack {
            ScrollView { BookDataSection(book: PreviewData.samples[2]).padding() }.background(Color.pageCream)
        }
        .previewEnvironment()
        .preferredColorScheme(.dark)
        .dynamicTypeSize(.accessibility3)
    }
#endif
