import SwiftUI

/// One shelf: a serif title and a count line over a row of covers that scrolls sideways, with previous and next buttons
/// and "View all" when it doesn't fit, or a grid that wraps. A grid opened from a row has a way back.
struct ShelfSection: View {
    let shelf: BookShelf
    let coverWidth: CGFloat
    let actions: BookCardActions
    var ratings: [UUID: Double] = [:]
    /// Off in a section that is one status, where the label would repeat the heading.
    var showsStatusLabel = true
    var viewAll: (() -> Void)?
    var back: (() -> Void)?

    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var position = ScrollPosition(idType: UUID.self)
    @State private var edges = RowEdges()
    @State private var leading = RowLeading()

    private static let spacing: CGFloat = 16

    /// The book at the leading edge, kept out of the view's state so scrolling doesn't redraw the shelf.
    private final class RowLeading {
        var index = 0
    }

    /// Where the row sits, kept coarse so scrolling only redraws the header at the ends.
    private struct RowEdges: Equatable {
        var atStart = true
        var atEnd = true
        var perPage = 1

        var fits: Bool { atStart && atEnd }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            header
            if shelf.isGrid {
                LazyVGrid(
                    columns: [GridItem(.adaptive(minimum: coverWidth), spacing: Self.spacing, alignment: .top)], alignment: .leading, spacing: 20
                ) {
                    ForEach(shelf.books) { card($0) }
                }
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(alignment: .top, spacing: Self.spacing) {
                        ForEach(shelf.books) { card($0) }
                    }
                    .scrollTargetLayout()
                }
                .scrollPosition($position)
                .scrollClipDisabled()
                .onScrollGeometryChange(for: RowEdges.self) { geometry in
                    let offset = geometry.contentOffset.x
                    return RowEdges(
                        atStart: offset <= 1, atEnd: offset + geometry.containerSize.width >= geometry.contentSize.width - 1,
                        perPage: max(1, Int(geometry.containerSize.width / (coverWidth + Self.spacing))))
                } action: { _, new in
                    edges = new
                }
                .onScrollGeometryChange(for: Int.self) { geometry in
                    max(0, Int((geometry.contentOffset.x / (coverWidth + Self.spacing)).rounded()))
                } action: { _, new in
                    leading.index = new
                }
            }
        }
    }

    private func card(_ book: Book) -> some View {
        BookCardView(book: book, width: coverWidth, actions: actions, stars: ratings[book.id], showsStatusLabel: showsStatusLabel)
    }

    private var header: some View {
        let isLarge = typeSize.isAccessibilitySize
        let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10)) : AnyLayout(HStackLayout(alignment: .center, spacing: 10))
        return layout {
            VStack(alignment: .leading, spacing: 4) {
                if let title = shelf.title {
                    Text(title).font(.studioHeading).foregroundStyle(Color.studioInk).accessibilityAddTraits(.isHeader)
                }
                StudioLabel(shelf.countLine)
            }
            .accessibilityElement(children: .combine)
            if !isLarge { Spacer(minLength: 8) }
            HStack(spacing: 10) { controls }
        }
    }

    @ViewBuilder private var controls: some View {
        if let back {
            Button("Back to library", systemImage: "chevron.left", action: back)
                .buttonStyle(.plain)
                .labelStyle(.titleAndIcon)
                .studioPillLabel(lineWidth: 1)
        }
        if !shelf.isGrid, !edges.fits {
            StudioCircleButton(systemImage: "chevron.left", label: "Previous books") { page(by: -1) }
                .disabled(edges.atStart)
                .opacity(edges.atStart ? 0.4 : 1)
            StudioCircleButton(systemImage: "chevron.right", label: "Next books") { page(by: 1) }
                .disabled(edges.atEnd)
                .opacity(edges.atEnd ? 0.4 : 1)
        }
        if let viewAll, shelf.hasMore || !edges.fits {
            Button("View all", action: viewAll)
                .buttonStyle(.plain)
                .studioPillLabel(lineWidth: 1)
                .accessibilityLabel("View all \(shelf.title ?? "books")")
        }
    }

    /// Scrolls the row by about a screen of covers.
    private func page(by direction: Int) {
        let books = shelf.books
        guard !books.isEmpty else { return }
        let target = min(max(leading.index + direction * edges.perPage, 0), books.count - 1)
        withAnimation { position.scrollTo(id: books[target].id, anchor: .leading) }
    }
}

#if DEBUG
    #Preview("Shelves") {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                ShelfSection(
                    shelf: BookShelf(id: "new", title: "New", books: PreviewData.samples, isGrid: false, note: "Added in the last two weeks"),
                    coverWidth: 130, actions: .preview, viewAll: {})
                ShelfSection(
                    shelf: BookShelf(id: "recent", title: "Recently added", books: PreviewData.samples, isGrid: true), coverWidth: 130, actions: .preview,
                    back: {})
            }
            .padding()
        }
        .background(Color.studioCream)
        .previewEnvironment()
    }

    #Preview("Dark, largest text") {
        ScrollView {
            ShelfSection(shelf: BookShelf(id: "new", title: "New", books: PreviewData.samples, isGrid: false), coverWidth: 130, actions: .preview, viewAll: {})
                .padding()
        }
        .background(Color.studioCream)
        .previewEnvironment()
        .preferredColorScheme(.dark)
        .dynamicTypeSize(.accessibility3)
    }
#endif
