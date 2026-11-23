import SwiftUI

/// Every highlight and bookmark of the open book in reading order, to jump to, comment on, delete and export.
struct AnnotationsSheet: View {
    let annotations: ReaderAnnotations
    let bookTitle: String
    let authors: String
    let onJump: (String) -> Void

    private enum Tab: CaseIterable {
        case highlights
        case bookmarks
    }

    @State private var tab = Tab.highlights
    @State private var editing: Highlight?
    @State private var exportURL: URL?
    @State private var exportRevision = 0

    var body: some View {
        let store = annotations.store
        VStack(alignment: .leading, spacing: 16) {
            SheetHeader(title: "Annotations")
            HStack {
                ChoiceChips(options: Tab.allCases, title: { title(for: $0) }, selection: $tab)
                Spacer(minLength: 8)
                if let exportURL, !(store.highlights.isEmpty && store.bookmarks.isEmpty) {
                    ShareLink(item: exportURL) {
                        Image(systemName: "square.and.arrow.up")
                            .font(.body.weight(.semibold))
                            .foregroundStyle(Color.ink)
                            .frame(width: 44, height: 44)
                            .background(Color.cardCream, in: Circle())
                    }
                    .accessibilityLabel("Export as Markdown")
                }
            }
            switch tab {
            case .highlights: highlightsList(store.highlights)
            case .bookmarks: bookmarksList(store.bookmarks)
            }
        }
        .padding(24)
        .readerSheetStyle()
        .undoToast(annotations, bottomPadding: 24) { exportRevision += 1 }
        .sheet(item: $editing) { highlight in
            CommentSheet(
                quote: highlight.quote, color: highlight.color, comment: highlight.comment,
                onSave: {
                    annotations.setComment($0, for: highlight)
                    editing = nil
                    exportRevision += 1
                },
                onCancel: { editing = nil })
        }
        .task(id: exportRevision) { await buildExport() }
        .onDisappear { Task { await MarkdownExport.removeFiles() } }
    }

    private func title(for tab: Tab) -> String {
        switch tab {
        case .highlights: "Highlights \(annotations.store.highlights.count)"
        case .bookmarks: "Bookmarks \(annotations.store.bookmarks.count)"
        }
    }

    @ViewBuilder private func highlightsList(_ highlights: [Highlight]) -> some View {
        if highlights.isEmpty {
            ContentUnavailableView(
                "No highlights", systemImage: "highlighter", description: Text("Select text in the book and pick a color.")
            )
            .frame(maxHeight: .infinity)
        } else {
            ScrollView {
                LazyVStack(spacing: 8) {
                    ForEach(highlights) { highlight in
                        HighlightRow(
                            highlight: highlight, onSelect: { onJump(highlight.locatorJSON) }, onComment: { editing = highlight },
                            onDelete: {
                                annotations.delete(highlight)
                                exportRevision += 1
                            })
                    }
                }
            }
        }
    }

    @ViewBuilder private func bookmarksList(_ bookmarks: [Bookmark]) -> some View {
        if bookmarks.isEmpty {
            ContentUnavailableView(
                "No bookmarks", systemImage: "bookmark", description: Text("Tap the bookmark button to save a page.")
            )
            .frame(maxHeight: .infinity)
        } else {
            ScrollView {
                LazyVStack(spacing: 8) {
                    ForEach(bookmarks) { bookmark in
                        BookmarkRow(
                            bookmark: bookmark, onSelect: { onJump(bookmark.locatorJSON) },
                            onDelete: {
                                annotations.bookmarks.delete(bookmark)
                                exportRevision += 1
                            })
                    }
                }
            }
        }
    }

    private func emptyState(_ title: String, systemImage: String, hint: String) -> some View {
        ContentUnavailableView(title, systemImage: systemImage, description: Text(hint)).frame(maxHeight: .infinity)
    }

    private func buildExport() async {
        let markdown = annotations.store.exportMarkdown(title: bookTitle, authors: authors)
        let url = await MarkdownExport.writeFile(markdown: markdown, fileName: MarkdownExport.fileName(for: bookTitle))
        if !Task.isCancelled { exportURL = url }
    }
}

#if DEBUG
    #Preview("Annotations") {
        Color.clear.sheet(isPresented: .constant(true)) {
            AnnotationsSheet(annotations: PreviewData.readerAnnotations(), bookTitle: "The Book", authors: "Jane Author", onJump: { _ in })
        }
    }

    #Preview("Empty") {
        Color.clear.sheet(isPresented: .constant(true)) {
            AnnotationsSheet(annotations: PreviewData.readerAnnotations(empty: true), bookTitle: "The Book", authors: "", onJump: { _ in })
        }
    }

    #Preview("Dark, largest text") {
        Color.clear.sheet(isPresented: .constant(true)) {
            AnnotationsSheet(annotations: PreviewData.readerAnnotations(), bookTitle: "The Book", authors: "Jane Author", onJump: { _ in })
        }
        .preferredColorScheme(.dark)
        .dynamicTypeSize(.accessibility3)
    }
#endif
