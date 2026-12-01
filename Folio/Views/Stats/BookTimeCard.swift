import SwiftUI

/// The books with the most time in the period, each with its time and pace. A row opens the book's details.
struct BookTimeCard: View {
    struct Row: Identifiable {
        let book: Book
        let pace: BookPace
        var id: UUID { book.id }
    }

    let rows: [Row]
    let open: (Book) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            StudioLabel("Time by book", marked: true)
            ForEach(rows) { row in
                Button {
                    open(row.book)
                } label: {
                    HStack(spacing: 12) {
                        BookCoverView(
                            title: row.book.title, coverURL: LibraryStorage.shared.coverURL(fileName: row.book.coverFileName),
                            accentRGB: row.book.accentRGB, showsRibbon: false, width: 44)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(row.book.title).font(.studioRowTitle).foregroundStyle(Color.studioInk).lineLimit(2)
                            Text(detail(row.pace)).font(.footnote).foregroundStyle(Color.studioInkSoft)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        Image(systemName: "chevron.right").font(.chip).foregroundStyle(Color.studioInkSoft)
                    }
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(row.book.title), \(detail(row.pace, spoken: true))")
                .accessibilityHint("Opens the book's details")
                .accessibilityAddTraits(.isButton)
            }
        }
        .studioCard(padding: 20)
    }

    private func detail(_ pace: BookPace, spoken: Bool = false) -> String {
        (spoken ? ReadingDurationText.spoken(pace.seconds) : ReadingDurationText.short(pace.seconds))
            + (pace.pagesPerHour.map { ", \(ReadingDurationText.pace($0))" } ?? "")
    }
}

#if DEBUG
    #Preview("Time by book") {
        BookTimeCard(rows: PreviewData.bookTimeRows, open: { _ in })
            .padding()
            .background(Color.pageCream)
    }

    #Preview("Dark, largest text") {
        ScrollView {
            BookTimeCard(rows: PreviewData.bookTimeRows, open: { _ in }).padding()
        }
        .background(Color.pageCream)
        .preferredColorScheme(.dark)
        .dynamicTypeSize(.accessibility3)
    }
#endif
