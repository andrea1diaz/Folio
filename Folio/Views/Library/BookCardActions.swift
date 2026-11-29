import Foundation

/// What a book card can ask the library to do, so the card stays a plain view.
struct BookCardActions {
    let open: (Book) -> Void
    let showDetails: (Book) -> Void
    let rename: (Book) -> Void
    let setStatus: (ReadingStatus, Book) -> Void
    let delete: (Book) -> Void
    let toggleSelection: (Book) -> Void
    let select: (Book) -> Void
}

#if DEBUG
    extension BookCardActions {
        static let preview = BookCardActions(
            open: { _ in }, showDetails: { _ in }, rename: { _ in }, setStatus: { _, _ in }, delete: { _ in },
            toggleSelection: { _ in }, select: { _ in })
    }
#endif
