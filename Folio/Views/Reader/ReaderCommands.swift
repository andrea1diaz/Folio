import SwiftUI

/// The Reader menu: every reader shortcut with its name, so holding Command or opening the menu bar lists them.
struct ReaderCommands: Commands {
    @FocusedValue(\.readerActions) private var actions

    var body: some Commands {
        CommandMenu("Reader") {
            Group {
                Button("Contents") { actions?.showContents() }.keyboardShortcut("t")
                Button("Search in book") { actions?.showSearch() }.keyboardShortcut("f")
                Button("Annotations") { actions?.showAnnotations() }.keyboardShortcut("l")
                Button("Reading settings") { actions?.showSettings() }.keyboardShortcut(",")
                Divider()
                Button("Previous chapter") { actions?.previousChapter() }.keyboardShortcut("[")
                Button("Next chapter") { actions?.nextChapter() }.keyboardShortcut("]")
                Button(actions?.isAutoTurning == true ? "Stop auto-turn" : "Start auto-turn") { actions?.toggleAutoTurn() }
                    .keyboardShortcut("p", modifiers: [.command, .shift])
                Divider()
                Button("Bookmark this page") { actions?.toggleBookmark() }.keyboardShortcut("d")
                Button("Highlight selection") { actions?.highlightSelection() }.keyboardShortcut("h", modifiers: [.command, .shift])
                Divider()
                Button("Close book") { actions?.close() }.keyboardShortcut("w")
            }
            .disabled(actions == nil)
        }
    }
}
