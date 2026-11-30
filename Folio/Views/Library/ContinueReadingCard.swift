import SwiftUI

/// The book to pick up again, with how far in you are, and the other books in progress beside it. The main card opens
/// the book, each small cover opens its own.
struct ContinueReadingCard: View {
    let book: Book
    /// Seconds left at this book's pace, nil until enough of it was read.
    var timeLeft: Int?
    var alsoReading: [Book] = []
    let open: (Book) -> Void
    var showAllReading: () -> Void = {}

    @Environment(\.dynamicTypeSize) private var typeSize

    private static let stripLimit = 3

    private static func percent(_ book: Book) -> Int { Int((book.progress * 100).rounded()) }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            StudioLabel("Continue reading", marked: true)
            Button {
                open(book)
            } label: {
                main
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityLabel(
                "Continue reading, \(book.title), by \(book.authorLine), \(Self.percent(book)) percent"
                    + (timeLeft.map { ", about \(ReadingDurationText.spoken($0)) left" } ?? "")
            )
            .accessibilityHint("Opens the book")
            if !alsoReading.isEmpty { strip }
        }
        .studioCard(padding: 20)
    }

    private var main: some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 16)) : AnyLayout(HStackLayout(spacing: 20))
        return layout {
            BookCoverView(
                title: book.title, coverURL: LibraryStorage.shared.coverURL(fileName: book.coverFileName),
                accentRGB: book.accentRGB, showsRibbon: book.status == .reading, width: 96)
            VStack(alignment: .leading, spacing: 6) {
                Text(book.title).font(.studioHeading).foregroundStyle(Color.studioInk).lineLimit(2).multilineTextAlignment(.leading)
                if !book.authorLine.isEmpty {
                    Text("by \(book.authorLine)").font(.studioByline).foregroundStyle(Color.studioRed).lineLimit(1)
                }
                ProgressView(value: book.progress).tint(Color.studioGold).padding(.top, 4)
                StudioLabel("\(Self.percent(book))% read" + (timeLeft.map { ", about \(ReadingDurationText.short($0)) left" } ?? ""))
                Text("Resume").studioPillLabel(filled: true).padding(.top, 6)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .contentShape(Rectangle())
    }

    private var strip: some View {
        VStack(alignment: .leading, spacing: 10) {
            Rectangle().fill(Color.studioInk).frame(height: StudioStroke.width).accessibilityHidden(true)
            HStack {
                StudioLabel("Also reading")
                Spacer()
                if alsoReading.count > Self.stripLimit {
                    Button("View all", action: showAllReading)
                        .buttonStyle(.plain)
                        .studioPillLabel(lineWidth: 1)
                        .accessibilityLabel("View all books in progress")
                }
            }
            HStack(alignment: .top, spacing: 14) {
                ForEach(alsoReading.prefix(Self.stripLimit)) { other in
                    Button {
                        open(other)
                    } label: {
                        BookCoverView(
                            title: other.title, coverURL: LibraryStorage.shared.coverURL(fileName: other.coverFileName),
                            accentRGB: other.accentRGB, showsRibbon: true, width: 48)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(other.title), \(Self.percent(other)) percent")
                    .accessibilityHint("Opens the book")
                }
            }
        }
    }
}

#if DEBUG
    #Preview("Continue") {
        ScrollView {
            VStack(spacing: 16) {
                ContinueReadingCard(
                    book: PreviewData.samples[0], timeLeft: 7800, alsoReading: Array(PreviewData.samples.dropFirst().prefix(4)), open: { _ in })
                ContinueReadingCard(book: PreviewData.samples[0], open: { _ in })
            }
            .padding()
        }
        .background(Color.studioCream)
    }

    #Preview("Dark, largest text") {
        ScrollView {
            ContinueReadingCard(
                book: PreviewData.samples[0], timeLeft: 7800, alsoReading: Array(PreviewData.samples.dropFirst().prefix(2)), open: { _ in }
            )
            .padding()
        }
        .background(Color.studioCream)
        .preferredColorScheme(.dark)
        .dynamicTypeSize(.accessibility3)
    }
#endif
