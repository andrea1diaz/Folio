import ReadiumShared
import SwiftUI

/// The sheet the reader is showing: contents, search, annotations or the reading settings.
struct ReaderSheetContent: View {
    let sheet: ReaderSheet
    let book: Book
    /// Nil while the book is still opening, which leaves the contents and search sheets empty.
    let publication: Publication?
    let annotations: ReaderAnnotations?
    let currentHref: String?
    let loadContents: (Publication) async -> [ContentsEntry]
    let onJump: (String) -> Void

    var body: some View {
        switch sheet {
        case .contents:
            if let publication {
                ContentsSheet(load: { await loadContents(publication) }, currentHref: currentHref, onSelect: { onJump($0.locatorJSON) })
            }
        case .search:
            if let publication {
                SearchSheet(
                    isAvailable: BookSearch.isAvailable(in: publication), search: { await BookSearch.hits(for: $0, in: publication) },
                    onSelect: { onJump($0.locatorJSON) })
            }
        case .annotations:
            if let annotations {
                AnnotationsSheet(annotations: annotations, bookTitle: book.title, authors: book.authorLine, onJump: onJump)
            }
        case .settings:
            ReaderSettingsSheet()
        }
    }
}
