import SwiftUI

/// A cover with its title and author beneath it. Tapping the cover opens the book, tapping the title shows its details,
/// holding shows more.
struct BookCardView: View {
    let book: Book
    let width: CGFloat
    let actions: BookCardActions
    var stars: Double?
    var showsStatusLabel = true

    @Environment(LibrarySelection.self) private var selection

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Button {
                tap(actions.open)
            } label: {
                BookCoverView(
                    title: book.title, coverURL: LibraryStorage.shared.coverURL(fileName: book.coverFileName),
                    accentRGB: book.accentRGB, showsRibbon: book.status == .reading, width: width
                )
                .overlay(alignment: .topLeading) {
                    if selection.isActive { SelectionMark(isSelected: selection.contains(book.id)).padding(8) }
                }
            }
            .buttonStyle(.plain)
            Button {
                tap(actions.showDetails)
            } label: {
                VStack(alignment: .leading, spacing: 4) {
                    Text(book.title).font(.rowTitle).foregroundStyle(Color.ink).lineLimit(2).multilineTextAlignment(.leading)
                    Text(book.authorLine).font(.footnote).foregroundStyle(Color.inkSoft).lineLimit(1)
                    BookStatusLine(status: book.status, progress: book.progress, stars: stars, showsLabel: showsStatusLabel)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .frame(width: width, alignment: .leading)
        .contextMenu {
            Button("Select", systemImage: "checkmark.circle") { actions.select(book) }
            Button("Details", systemImage: "info.circle") { actions.showDetails(book) }
            Button("Rename", systemImage: "pencil") { actions.rename(book) }
            if book.status != .finished {
                Button("Mark as finished", systemImage: ReadingStatus.finished.symbol) { actions.setStatus(.finished, book) }
            }
            if book.status != .unread {
                Button("Mark as unread", systemImage: ReadingStatus.unread.symbol) { actions.setStatus(.unread, book) }
            }
            Button("Delete", systemImage: "trash", role: .destructive) { actions.delete(book) }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { tap(actions.open) }
        .accessibilityLabel(
            "\(book.title), by \(book.authorLine), \(BookStatusLine.spokenText(status: book.status, progress: book.progress, stars: stars))"
        )
        .accessibilityHint(selection.isActive ? "Selects the book" : "Opens the book")
        .accessibilityAddTraits(selection.isActive && selection.contains(book.id) ? .isSelected : [])
        .accessibilityAction(named: "Details") { actions.showDetails(book) }
        .accessibilityAction(named: "Rename") { actions.rename(book) }
        .accessibilityAction(named: book.status == .finished ? "Mark as unread" : "Mark as finished") {
            actions.setStatus(book.status == .finished ? .unread : .finished, book)
        }
        .accessibilityAction(named: "Delete") { actions.delete(book) }
    }

    /// While selecting, either part of the card picks the book.
    private func tap(_ action: (Book) -> Void) {
        if selection.isActive { actions.toggleSelection(book) } else { action(book) }
    }
}

#if DEBUG
    #Preview("Cards") {
        let books = PreviewData.samples
        ScrollView(.horizontal) {
            HStack(alignment: .top, spacing: 16) {
                BookCardView(book: books[0], width: 150, actions: .preview)
                BookCardView(book: books[2], width: 150, actions: .preview, stars: 4.5)
                BookCardView(book: books[3], width: 150, actions: .preview)
            }
            .padding()
        }
        .background(Color.pageCream)
    }

    #Preview("Dark, largest text") {
        let books = PreviewData.samples
        HStack(alignment: .top, spacing: 16) {
            BookCardView(book: books[0], width: 150, actions: .preview)
            BookCardView(book: books[2], width: 150, actions: .preview, stars: 4.5)
        }
        .padding()
        .background(Color.pageCream)
        .preferredColorScheme(.dark)
        .dynamicTypeSize(.accessibility3)
    }
#endif
