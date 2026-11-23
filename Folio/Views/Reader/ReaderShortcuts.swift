import SwiftUI

/// Invisible buttons that give the hardware keyboard its shortcuts.
struct ReaderShortcuts: View {
    let controller: ReaderController
    let annotations: ReaderAnnotations?
    @Binding var sheet: ReaderSheet?
    let close: () -> Void

    var body: some View {
        Group {
            Button("Next page") { controller.turn(toRight: true) }.keyboardShortcut(.rightArrow, modifiers: [])
            Button("Previous page") { controller.turn(toRight: false) }.keyboardShortcut(.leftArrow, modifiers: [])
            Button("Next page") { controller.turn(forward: true) }.keyboardShortcut(.space, modifiers: [])
            Button("Previous page") { controller.turn(forward: false) }.keyboardShortcut(.space, modifiers: .shift)
            Button("Contents") { sheet = .contents }.keyboardShortcut("t")
            Button("Search in book") { sheet = .search }.keyboardShortcut("f")
            Button("Reading settings") { sheet = .settings }.keyboardShortcut(",")
            Button("Highlight selection") { annotations?.highlightCurrentSelection() }.keyboardShortcut("h", modifiers: [.command, .shift])
            Button("Annotations") { sheet = .annotations }.keyboardShortcut("l")
            Button("Bookmark this page") { annotations?.bookmarks.toggle() }.keyboardShortcut("d")
            Button("Close book", action: close).keyboardShortcut("w")
            Button("Close book", action: close).keyboardShortcut(.cancelAction)
        }
        .opacity(0)
        .frame(width: 0, height: 0)
        .accessibilityHidden(true)
    }
}
