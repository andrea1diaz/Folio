import SwiftData
import SwiftUI

/// One book in the studio look: its cover on a sage band, a cream sheet with the title, rating, where you are and two
/// actions, then the synopsis, your reading, your review and the book info. Fable and Hardcover are asked again each time
/// it opens and when the person pulls down. With `filterLibrary`, its moods and tags lead back to the library filtered by them.
struct BookDetailView: View {
    let book: Book
    var filterLibrary: ((LibraryFilter) -> Void)?
    var tokens: any TokenStore = KeychainTokenStore.hardcover

    @Environment(\.modelContext) private var context
    @Environment(\.looksUpBookData) private var looksUpBookData
    @State private var isReading = false
    @State private var isEditing = false
    @State private var finishedBook: FinishedBook?
    @State private var pace = BookPace([])
    @State private var recap: SittingRecap?
    @State private var lookup = BookDataLookup()
    @State private var showsFullSynopsis = false
    @State private var reviewVersion = 0
    @State private var place: String?
    @State private var readingItems: [ReadingStrip.Item] = []

    private static let coverWidth: CGFloat = 150
    private static let coverTop: CGFloat = 16
    private static let bandHeight: CGFloat = 170
    /// Where the sheet's content starts, just under the cover that overlaps it.
    private static let sheetContentTop =
        coverTop + BookCoverView.height(forWidth: coverWidth) - (bandHeight - CornerRadius.sheet) + 20
    private static let longSynopsis = 280

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                Color.studioSage
                    .frame(height: Self.bandHeight)
                    .overlay(alignment: .bottom) { Rectangle().fill(Color.studioInk).frame(height: StudioStroke.width) }
                sheet.padding(.top, -CornerRadius.sheet)
            }
            .overlay(alignment: .top) {
                BookCoverView(
                    title: book.title, coverURL: LibraryStorage.shared.coverURL(fileName: book.coverFileName),
                    accentRGB: book.accentRGB, showsRibbon: book.status == .reading, width: Self.coverWidth
                )
                .padding(.top, Self.coverTop)
            }
        }
        .refreshable { await lookUp(thorough: true) }
        .background {
            VStack(spacing: 0) {
                Color.studioSage
                Color.studioCream
            }
            .ignoresSafeArea()
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .toolbarBackground(Color.studioSage, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .tint(Color.studioInk)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    Button("Edit details", systemImage: "pencil") { isEditing = true }
                    Divider()
                    if book.status != .finished {
                        Button("Mark as finished", systemImage: ReadingStatus.finished.symbol, action: markFinished)
                    }
                    if book.status != .unread {
                        Button("Mark as unread", systemImage: ReadingStatus.unread.symbol) {
                            BookActions.setStatus(.unread, for: book, context: context)
                        }
                    }
                } label: {
                    Image(systemName: "ellipsis.circle").foregroundStyle(Color.studioInk)
                }
                .accessibilityLabel("More")
            }
        }
        .fullScreenCover(isPresented: $isReading) {
            ReaderView(book: book) { recap = $0.isWorthShowing ? $0 : nil }
        }
        .sheet(isPresented: $isEditing) {
            EditBookSheet(book: book) { needsNewBookData in
                guard needsNewBookData else { return }
                lookup.load(book, context: context)
                Task { await lookUp() }
            }
        }
        .recapToast($recap)
        .onAppear(perform: loadPace)
        .task(id: book.id) {
            lookup.load(book, context: context)
            await lookUp()
        }
        .onChange(of: isReading) {
            if !isReading { loadPace() }
        }
        .onChange(of: book.status) { loadPace() }
        .onChange(of: finishedBook == nil) {
            if finishedBook == nil { reviewVersion += 1 }
        }
        .reviewSheet(for: $finishedBook)
    }

    private var sheet: some View {
        VStack(spacing: 24) {
            header
            actions
            Rectangle().fill(Color.studioInk).frame(height: StudioStroke.width).accessibilityHidden(true)
            synopsis
            if pace.seconds > 0 { reading }
            BookReviewSection(book: book, refreshID: reviewVersion)
            if lookup.showsBookInfo { BookDataSection(lookup: lookup, filterLibrary: filterLibrary) }
            if !book.language.isEmpty || !book.isbn.isEmpty || !book.asin.isEmpty { details }
        }
        .frame(maxWidth: 560)
        .padding(.horizontal, 24)
        .padding(.top, Self.sheetContentTop)
        .padding(.bottom, 32)
        .frame(maxWidth: .infinity)
        .background(
            Color.studioCream,
            in: UnevenRoundedRectangle(topLeadingRadius: CornerRadius.sheet, topTrailingRadius: CornerRadius.sheet)
        )
        .overlay(alignment: .top) {
            UnevenRoundedRectangle(topLeadingRadius: CornerRadius.sheet, topTrailingRadius: CornerRadius.sheet)
                .stroke(Color.studioInk, lineWidth: StudioStroke.width)
                .frame(height: CornerRadius.sheet * 2)
                .mask(alignment: .top) { Rectangle().frame(height: CornerRadius.sheet) }
        }
    }

    private var header: some View {
        VStack(spacing: 8) {
            if !lookup.headline.categories.isEmpty { StudioLabel(lookup.headline.categories.joined(separator: " · ")) }
            Text(book.title).font(.studioTitle).foregroundStyle(Color.studioInk).multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)
            if !book.authorLine.isEmpty {
                Text("by \(book.authorLine)").font(.studioByline).foregroundStyle(Color.studioRed).multilineTextAlignment(.center)
            }
            if let rating = lookup.headline.rating { ratingLine(rating) }
            HStack(spacing: 8) {
                StatusPill(status: book.status)
                if let place { Text(place).font(.chip).foregroundStyle(Color.studioInk) }
            }
            .padding(.top, 4)
        }
    }

    private func ratingLine(_ rating: BookHeadline.Rating) -> some View {
        let score = rating.score.formatted(.number.precision(.fractionLength(1)))
        let count = rating.count.map { "\($0.formatted()) ratings on \(rating.source.name)" } ?? "on \(rating.source.name)"
        return HStack(spacing: 6) {
            HStack(spacing: 1) {
                ForEach(1...5, id: \.self) { star in
                    Image(systemName: StarRating.symbol(star: star, rating: rating.score)).foregroundStyle(Color.studioGold)
                }
            }
            Text(score).font(.rowTitle).foregroundStyle(Color.studioInk)
            Text("(\(count))").font(.footnote).foregroundStyle(Color.studioInkSoft)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Rated \(score) of 5, \(count)")
    }

    private var actions: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) { actionButtons }
            VStack(spacing: 12) { actionButtons }
        }
    }

    @ViewBuilder private var actionButtons: some View {
        Button {
            isReading = true
        } label: {
            Text(book.progress > 0 && book.status != .finished ? "Continue reading" : "Read").studioPillLabel(filled: true)
        }
        Button {
            if book.status == .finished {
                finishedBook = FinishedBook(
                    session: ReadingLog.latestFinishedOrRecord(for: book, context: context), title: book.title, heading: "Your review")
            } else {
                markFinished()
            }
        } label: {
            Text(book.status == .finished ? "Rate this book" : "Mark as finished").studioPillLabel()
        }
    }

    private var synopsis: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Synopsis").font(.studioHeading).foregroundStyle(Color.studioInk).accessibilityAddTraits(.isHeader)
            if !lookup.headline.synopsis.isEmpty {
                Text(lookup.headline.synopsis)
                    .font(.body)
                    .foregroundStyle(Color.studioInk)
                    .lineLimit(showsFullSynopsis ? nil : 6)
                if lookup.headline.synopsis.count > Self.longSynopsis {
                    Button(showsFullSynopsis ? "Show less" : "Read more") { showsFullSynopsis.toggle() }
                        .font(.rowTitle)
                        .foregroundStyle(Color.studioRed)
                        .frame(minHeight: 44)
                }
                if let source = lookup.headline.synopsisSource { StudioLabel("From \(source.name)") }
            } else if lookup.couldNotReach {
                Text("Couldn't reach the sources. Pull down to try again.").font(.subheadline).foregroundStyle(Color.studioInkSoft)
            } else if lookup.headline.hasSnapshots {
                Text("No synopsis found").font(.subheadline).foregroundStyle(Color.studioInkSoft)
            } else {
                Text("Looking for a synopsis").font(.subheadline).foregroundStyle(Color.studioInkSoft)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var reading: some View {
        VStack(alignment: .leading, spacing: 10) {
            StudioLabel("Your reading", marked: true)
            ReadingStrip(items: readingItems)
            if pace.pagesPerHour == nil || pace.secondsLeft(at: book.progress) == nil, book.status != .finished {
                Text("Pace shows after \(BookPace.minimumPagesForPace) pages and time left after \(BookPace.minimumPagesForTimeLeft), \(pace.pages) so far.")
                    .font(.footnote)
                    .foregroundStyle(Color.studioInkSoft)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// "42% · About 3 hr left" while the book is going.
    private static func place(of book: Book, pace: BookPace) -> String? {
        guard book.progress > 0, book.status != .finished else { return nil }
        let percent = book.progress.formatted(.percent.precision(.fractionLength(0)))
        guard let left = pace.secondsLeft(at: book.progress) else { return percent }
        return "\(percent) · About \(ReadingDurationText.short(left)) left"
    }

    private static func readingItems(of book: Book, pace: BookPace) -> [ReadingStrip.Item] {
        var items = [
            ReadingStrip.Item(
                value: ReadingDurationText.short(pace.seconds), label: "So far", spoken: "\(ReadingDurationText.spoken(pace.seconds)) read so far")
        ]
        if book.status != .finished, let left = pace.secondsLeft(at: book.progress) {
            items.append(
                ReadingStrip.Item(value: ReadingDurationText.short(left), label: "Left", spoken: "About \(ReadingDurationText.spoken(left)) left"))
        }
        if let perHour = pace.pagesPerHour {
            items.append(
                ReadingStrip.Item(value: "\(Int(perHour.rounded()))", label: "Pages an hour", spoken: ReadingDurationText.pace(perHour)))
        }
        return items
    }

    private var details: some View {
        VStack(alignment: .leading, spacing: 10) {
            StudioLabel("Details", marked: true)
            VStack(alignment: .leading, spacing: 12) {
                if !book.language.isEmpty {
                    detailRow("Language", Locale.current.localizedString(forLanguageCode: book.language) ?? book.language)
                }
                if !book.isbn.isEmpty { detailRow("ISBN", book.isbn) }
                if !book.asin.isEmpty { detailRow("ASIN", book.asin) }
            }
            .studioCard()
        }
    }

    private func detailRow(_ title: String, _ value: String) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack {
                StudioLabel(title)
                Spacer()
                Text(value).font(.subheadline).foregroundStyle(Color.studioInk)
            }
            VStack(alignment: .leading, spacing: 2) {
                StudioLabel(title)
                Text(value).font(.subheadline).foregroundStyle(Color.studioInk)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title), \(value)")
    }

    private func lookUp(thorough: Bool = false) async {
        guard looksUpBookData else { return }
        let answered = await lookup.refresh(book, tokens: tokens, context: context, thorough: thorough)
        UIAccessibility.post(notification: .announcement, argument: answered ? "Book info loaded" : "Couldn't load book info")
    }

    private func markFinished() {
        finishedBook = BookActions.setStatus(.finished, for: book, context: context).map { FinishedBook(session: $0, title: book.title) }
    }

    private func loadPace() {
        pace = BookPace(ReadingDayStore.records(for: book.id, context: context))
        place = Self.place(of: book, pace: pace)
        readingItems = Self.readingItems(of: book, pace: pace)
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
