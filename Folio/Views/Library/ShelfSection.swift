import SwiftUI

/// One shelf: a title over a row of covers that scrolls sideways, or a grid that wraps.
struct ShelfSection: View {
    let shelf: BookShelf
    let coverWidth: CGFloat
    let actions: BookCardActions

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(shelf.title).font(.cardTitle).foregroundStyle(Color.ink).accessibilityAddTraits(.isHeader)
            if shelf.isGrid {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: coverWidth), spacing: 16, alignment: .top)], alignment: .leading, spacing: 20) {
                    ForEach(shelf.books) { book in BookCardView(book: book, width: coverWidth, actions: actions) }
                }
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(alignment: .top, spacing: 16) {
                        ForEach(shelf.books) { book in BookCardView(book: book, width: coverWidth, actions: actions) }
                    }
                }
                .scrollClipDisabled()
            }
        }
    }
}
