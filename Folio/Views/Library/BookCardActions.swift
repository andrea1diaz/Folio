import Foundation

/// What a book card can ask the library to do, so the card stays a plain view.
struct BookCardActions {
    let open: (Book) -> Void
    let showDetails: (Book) -> Void
    let setStatus: (ReadingStatus, Book) -> Void
    let delete: (Book) -> Void
}
