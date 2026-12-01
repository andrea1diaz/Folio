import SwiftUI

/// Invisible buttons for the keys that turn pages and close the book. The Command shortcuts live in `ReaderCommands`.
struct ReaderShortcuts: View {
    let controller: ReaderController
    let close: () -> Void

    var body: some View {
        Group {
            Button("Next page") { controller.turn(toRight: true) }.keyboardShortcut(.rightArrow, modifiers: [])
            Button("Previous page") { controller.turn(toRight: false) }.keyboardShortcut(.leftArrow, modifiers: [])
            Button("Next page") { controller.turn(forward: true) }.keyboardShortcut(.space, modifiers: [])
            Button("Previous page") { controller.turn(forward: false) }.keyboardShortcut(.space, modifiers: .shift)
            Button("Close book", action: close).keyboardShortcut(.cancelAction)
        }
        .opacity(0)
        .frame(width: 0, height: 0)
        .accessibilityHidden(true)
    }
}
