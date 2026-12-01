import SwiftUI

/// What the Reader menu can do in the open book, handed to the app's commands while the reader is on screen.
struct ReaderActions {
    let showContents: () -> Void
    let showSearch: () -> Void
    let showAnnotations: () -> Void
    let showSettings: () -> Void
    let toggleBookmark: () -> Void
    let highlightSelection: () -> Void
    let previousChapter: () -> Void
    let nextChapter: () -> Void
    let isAutoTurning: Bool
    let toggleAutoTurn: () -> Void
    let close: () -> Void
}

extension FocusedValues {
    @Entry var readerActions: ReaderActions?
}
