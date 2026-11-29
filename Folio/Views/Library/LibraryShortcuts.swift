import SwiftUI

/// Invisible buttons that give the library its hardware keyboard shortcuts.
struct LibraryShortcuts: View {
    let focusSearch: () -> Void
    let importBooks: () -> Void
    /// Set only while selecting.
    var selectAll: (() -> Void)?
    var endSelection: (() -> Void)?

    var body: some View {
        Group {
            Button("Search", action: focusSearch).keyboardShortcut("f")
            Button("Import books", action: importBooks).keyboardShortcut("i")
            if let selectAll { Button("Select all", action: selectAll).keyboardShortcut("a") }
            if let endSelection { Button("Done selecting", action: endSelection).keyboardShortcut(.cancelAction) }
        }
        .opacity(0)
        .frame(width: 0, height: 0)
        .accessibilityHidden(true)
    }
}
