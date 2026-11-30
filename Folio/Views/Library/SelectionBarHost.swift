import SwiftUI

/// The selection bar and its confirmations. It reads the selection itself, so ticking a book redraws the bar and that
/// card, not the whole library.
struct SelectionBarHost: View {
    let shownBookIDs: [UUID]
    let markFinished: () -> Void
    let markUnread: () -> Void
    let delete: () -> Void

    @Environment(LibrarySelection.self) private var selection
    @State private var confirmsUnread = false
    @State private var confirmsDelete = false

    var body: some View {
        if selection.isActive {
            SelectionBar(
                count: selection.count, total: shownBookIDs.count, markFinished: markFinished, markUnread: { confirmsUnread = true },
                delete: { confirmsDelete = true },
                toggleAll: { selection.count == shownBookIDs.count ? selection.clear() : selection.selectAll(shownBookIDs) },
                done: { selection.end() }
            )
            .confirmationDialog("Mark \(selection.count) books as unread?", isPresented: $confirmsUnread, titleVisibility: .visible) {
                Button("Mark unread", role: .destructive, action: markUnread)
            } message: {
                Text("Their progress and place in the book start over.")
            }
            .confirmationDialog("Delete \(selection.count) books?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                Button("Delete", role: .destructive, action: delete)
            } message: {
                Text("This removes the books and their files from Folio. The original files are not touched.")
            }
        }
    }
}

#if DEBUG
    private struct SelectionBarHostPreview: View {
        @State private var selection = LibrarySelection()
        private let ids = PreviewData.samples.map(\.id)

        var body: some View {
            VStack {
                Spacer()
                SelectionBarHost(shownBookIDs: ids, markFinished: {}, markUnread: {}, delete: {})
            }
            .background(Color.studioCream)
            .environment(selection)
            .onAppear { selection.begin(with: ids.first) }
        }
    }

    #Preview("Selecting") {
        SelectionBarHostPreview()
    }

    #Preview("Dark, largest text") {
        SelectionBarHostPreview()
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
