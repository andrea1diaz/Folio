import SwiftUI

/// Tells VoiceOver a card is ticked. A modifier reads the selection without redrawing the card it wraps.
struct BookSelectedTrait: ViewModifier {
    let bookID: UUID

    @Environment(LibrarySelection.self) private var selection

    func body(content: Content) -> some View {
        content.accessibilityAddTraits(selection.isActive && selection.contains(bookID) ? .isSelected : [])
    }
}
