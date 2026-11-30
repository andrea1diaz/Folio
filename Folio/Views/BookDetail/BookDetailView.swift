import SwiftData
import SwiftUI

/// One book: its cover, where you are with it, the time spent in it, and a button to read. With `filterLibrary`, its moods
/// and tags lead back to the library filtered by them.
struct BookDetailView: View {
    let book: Book
    var filterLibrary: ((LibraryFilter) -> Void)?

    @Environment(\.modelContext) private var context
    @State private var isReading = false
    @State private var finishedBook: FinishedBook?
    @State private var pace = BookPace([])
    @State private var recap: SittingRecap?

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                BookCoverView(
                    title: book.title, coverURL: LibraryStorage.shared.coverURL(fileName: book.coverFileName),
                    accentRGB: book.accentRGB, showsRibbon: book.status == .reading, width: 200)
                VStack(spacing: 6) {
                    Text(book.title).font(.cardTitle).foregroundStyle(Color.ink).multilineTextAlignment(.center)
                    if !book.authorLine.isEmpty {
                        Text(book.authorLine).font(.subheadline).foregroundStyle(Color.inkSoft).multilineTextAlignment(.center)
                    }
                }
                HStack(spacing: 8) {
                    StatusPill(status: book.status)
                    if book.progress > 0 && book.status != .finished {
                        Text(book.progress, format: .percent.precision(.fractionLength(0)))
                            .font(.chip)
                            .foregroundStyle(Color.ink)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Color.fieldCream, in: Capsule())
                            .accessibilityLabel("\(Int(book.progress * 100)) percent read")
                    }
                }
                Button {
                    isReading = true
                } label: {
                    Text(book.progress > 0 && book.status != .finished ? "Continue reading" : "Read")
                        .font(.capsuleButton)
                        .foregroundStyle(Color.onAccent)
                        .padding(.horizontal, 32)
                        .frame(height: 48)
                        .background(Color.accentCoral, in: Capsule())
                }
                BookReviewSection(book: book)
                BookDataSection(book: book, filterLibrary: filterLibrary)
                if !book.language.isEmpty || !book.isbn.isEmpty || pace.seconds > 0 {
                    details
                }
            }
            .frame(maxWidth: 560)
            .padding(24)
            .frame(maxWidth: .infinity)
        }
        .background(Color.pageCream)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    if book.status != .finished {
                        Button("Mark as finished", systemImage: ReadingStatus.finished.symbol) {
                            finishedBook = BookActions.setStatus(.finished, for: book, context: context)
                                .map { FinishedBook(session: $0, title: book.title) }
                        }
                    }
                    if book.status != .unread {
                        Button("Mark as unread", systemImage: ReadingStatus.unread.symbol) {
                            BookActions.setStatus(.unread, for: book, context: context)
                        }
                    }
                } label: {
                    Image(systemName: "ellipsis.circle").foregroundStyle(Color.ink)
                }
                .accessibilityLabel("More")
            }
        }
        .fullScreenCover(isPresented: $isReading) {
            ReaderView(book: book) { recap = $0.isWorthShowing ? $0 : nil }
        }
        .recapToast($recap)
        .onAppear(perform: loadPace)
        .onChange(of: isReading) {
            if !isReading { loadPace() }
        }
        .reviewSheet(for: $finishedBook)
    }

    private var details: some View {
        VStack(spacing: 0) {
            if pace.seconds > 0 {
                detailRow("Time reading", ReadingDurationText.short(pace.seconds), spoken: ReadingDurationText.spoken(pace.seconds))
                detailRow("Pace", pace.pagesPerHour.map(ReadingDurationText.pace) ?? untilPages(BookPace.minimumPagesForPace))
                if book.status != .finished, book.progress < 1 {
                    if let left = pace.secondsLeft(at: book.progress) {
                        detailRow("Time left", "About \(ReadingDurationText.short(left))", spoken: "About \(ReadingDurationText.spoken(left))")
                    } else {
                        detailRow("Time left", untilPages(BookPace.minimumPagesForTimeLeft))
                    }
                }
            }
            if !book.language.isEmpty { detailRow("Language", Locale.current.localizedString(forLanguageCode: book.language) ?? book.language) }
            if !book.isbn.isEmpty { detailRow("ISBN", book.isbn) }
        }
        .background(Color.cardCream, in: RoundedRectangle(cornerRadius: CornerRadius.inner))
    }

    private func detailRow(_ title: String, _ value: String, spoken: String? = nil) -> some View {
        HStack {
            Text(title).font(.subheadline).foregroundStyle(Color.inkSoft)
            Spacer()
            Text(value).font(.subheadline).foregroundStyle(Color.ink)
        }
        .padding(16)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title), \(spoken ?? value)")
    }

    /// What a row says before enough pages were read to know.
    private func untilPages(_ needed: Int) -> String {
        "After \(needed) pages, \(min(pace.pages, needed)) so far"
    }

    private func loadPace() {
        pace = BookPace(ReadingDayStore.records(for: book.id, context: context))
    }
}

#if DEBUG
    #Preview("Reading") {
        NavigationStack { BookDetailView(book: PreviewData.samples[0]) }
            .previewEnvironment()
    }

    #Preview("Finished with a review") {
        NavigationStack { BookDetailView(book: PreviewData.samples[2]) }
            .previewEnvironment()
    }

    #Preview("Finished, not rated") {
        NavigationStack { BookDetailView(book: PreviewData.samples[4]) }
            .previewEnvironment()
    }

    #Preview("Dark, largest text") {
        NavigationStack { BookDetailView(book: PreviewData.samples[0]) }
            .previewEnvironment()
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
