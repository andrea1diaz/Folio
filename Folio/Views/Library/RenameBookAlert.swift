import SwiftData
import SwiftUI

/// An alert with a text field to rename the book it is given, filled with its current title.
private struct RenameBookAlert: ViewModifier {
    @Binding var book: Book?
    let onRenamed: () -> Void

    @Environment(\.modelContext) private var context
    @State private var title = ""

    func body(content: Content) -> some View {
        content
            .onChange(of: book) { title = book?.title ?? "" }
            .alert("Rename book", isPresented: Binding(get: { book != nil }, set: { if !$0 { book = nil } })) {
                TextField("Title", text: $title)
                    .autocorrectionDisabled()
                Button("Save") {
                    if let book {
                        BookActions.rename(book, to: title, context: context)
                        onRenamed()
                    }
                }
                Button("Cancel", role: .cancel) {}
            }
    }
}

extension View {
    /// Shows the rename alert while `book` is set, and calls `onRenamed` after a title was saved.
    func renameAlert(for book: Binding<Book?>, onRenamed: @escaping () -> Void) -> some View {
        modifier(RenameBookAlert(book: book, onRenamed: onRenamed))
    }
}
