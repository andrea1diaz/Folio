import SwiftUI

/// A card's tick while selecting. It reads the selection itself, so ticking a book redraws the ticks, not the cards.
struct BookSelectionMark: View {
    let bookID: UUID

    @Environment(LibrarySelection.self) private var selection

    var body: some View {
        if selection.isActive { SelectionMark(isSelected: selection.contains(bookID)).padding(8) }
    }
}
