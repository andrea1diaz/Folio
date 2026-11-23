import SwiftUI

/// A cover with its title and author beneath it. Tapping opens the book, holding shows more.
struct BookCardView: View {
    let book: Book
    let width: CGFloat
    let actions: BookCardActions

    var body: some View {
        Button {
            actions.open(book)
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                BookCoverView(
                    title: book.title, coverURL: LibraryStorage.shared.coverURL(fileName: book.coverFileName),
                    accentRGB: book.accentRGB, showsRibbon: book.status == .reading, width: width)
                Text(book.title).font(.rowTitle).foregroundStyle(Color.ink).lineLimit(2).multilineTextAlignment(.leading)
                Text(book.authorLine).font(.footnote).foregroundStyle(Color.inkSoft).lineLimit(1)
            }
            .frame(width: width, alignment: .leading)
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button("Details", systemImage: "info.circle") { actions.showDetails(book) }
            if book.status != .finished {
                Button("Mark as finished", systemImage: ReadingStatus.finished.symbol) { actions.setStatus(.finished, book) }
            }
            if book.status != .unread {
                Button("Mark as unread", systemImage: ReadingStatus.unread.symbol) { actions.setStatus(.unread, book) }
            }
            Button("Delete", systemImage: "trash", role: .destructive) { actions.delete(book) }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(book.title), by \(book.authorLine), \(book.status.label)")
        .accessibilityHint("Opens the book")
        .accessibilityAction(named: "Details") { actions.showDetails(book) }
        .accessibilityAction(named: book.status == .finished ? "Mark as unread" : "Mark as finished") {
            actions.setStatus(book.status == .finished ? .unread : .finished, book)
        }
        .accessibilityAction(named: "Delete") { actions.delete(book) }
    }
}
