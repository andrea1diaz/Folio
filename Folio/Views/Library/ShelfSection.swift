import SwiftUI

/// One shelf: a title and count over a row of covers that scrolls sideways, or a grid that wraps.
struct ShelfSection: View {
    let shelf: BookShelf
    let coverWidth: CGFloat
    let actions: BookCardActions
    var ratings: [UUID: Double] = [:]
    /// Off in a section that is one status, where the label would repeat the heading.
    var showsStatusLabel = true
    var seeAll: (() -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            header
            if shelf.isGrid {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: coverWidth), spacing: 16, alignment: .top)], alignment: .leading, spacing: 20) {
                    ForEach(shelf.books) { book in
                        BookCardView(book: book, width: coverWidth, actions: actions, stars: ratings[book.id], showsStatusLabel: showsStatusLabel)
                    }
                }
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(alignment: .top, spacing: 16) {
                        ForEach(shelf.books) { book in
                            BookCardView(book: book, width: coverWidth, actions: actions, stars: ratings[book.id], showsStatusLabel: showsStatusLabel)
                        }
                    }
                }
                .scrollClipDisabled()
            }
        }
    }

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            if let title = shelf.title {
                HStack(spacing: 8) {
                    Text(title).font(.cardTitle).foregroundStyle(Color.ink)
                    Text("\(shelf.count)").font(.chip).foregroundStyle(Color.inkSoft)
                }
                .accessibilityElement(children: .combine)
                .accessibilityAddTraits(.isHeader)
            } else {
                Text("^[\(shelf.count) book](inflect: true)").font(.chip).foregroundStyle(Color.inkSoft)
            }
            Spacer()
            if let seeAll, shelf.hasMore {
                Button("See all", action: seeAll).cardPillLabel()
            }
        }
    }
}
