import SwiftUI

/// Every highlight and bookmark of the open book in reading order, to jump to, comment on, delete and export.
/// Highlights can be narrowed by a search and a color.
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
    @State private var query = ""
    @State private var settledQuery = ""
    @State private var colorFilter: HighlightColor?
    @State private var shownHighlights: [Highlight] = []
    @FocusState private var isSearchFocused: Bool

    var body: some View {
        let store = annotations.store
        VStack(alignment: .leading, spacing: 16) {
            SheetHeader(title: "Annotations")
            HStack {
                ChoiceChips(options: Tab.allCases, title: { title(for: $0) }, selection: $tab)
                Spacer(minLength: 8)
                if let exportURL, !(store.highlights.isEmpty && store.bookmarks.isEmpty) {
                    ShareLink(item: exportURL) { StudioCircleLabel(systemImage: "square.and.arrow.up") }
                        .accessibilityLabel("Export as Markdown")
                        .help("Export as Markdown")
                }
            }
            switch tab {
            case .highlights:
                if !store.highlights.isEmpty { filters() }
                highlightsList(store.highlights.isEmpty)
            case .bookmarks: bookmarksList(store.bookmarks)
            }
        }
        .padding(24)
        .studioSheetStyle()
        .undoToast(annotations, bottomPadding: 24) { exportRevision += 1 }
        .sheet(item: $editing) { highlight in
            CommentSheet(
                quote: highlight.quote, color: highlight.color, comment: highlight.comment,
                onSave: {
                    annotations.setComment($0, for: highlight)
                    editing = nil
                    refilter()
                    exportRevision += 1
                },
                onCancel: { editing = nil })
        }
        .task(id: exportRevision) { await buildExport() }
        .task(id: query) {
            guard query != settledQuery else { return }
            try? await Task.sleep(for: .milliseconds(250))
            guard !Task.isCancelled else { return }
            settledQuery = query
        }
        .onAppear(perform: refilter)
        .onChange(of: settledQuery, refilter)
        .onChange(of: colorFilter, refilter)
        .onChange(of: store.highlights, refilter)
        .onDisappear { Task { await MarkdownExport.removeFiles() } }
    }

    private func title(for tab: Tab) -> String {
        switch tab {
        case .highlights: "Highlights \(annotations.store.highlights.count)"
        case .bookmarks: "Bookmarks \(annotations.store.bookmarks.count)"
        }
    }

    private func refilter() {
        shownHighlights = HighlightFilter.apply(annotations.store.highlights, query: settledQuery, color: colorFilter)
    }

    private func filters() -> some View {
        VStack(alignment: .leading, spacing: 12) {
            StudioSearchField(prompt: "Search highlights and comments", text: $query, isFocused: $isSearchFocused)
            HStack(spacing: 4) {
                StudioLabel("Color")
                ForEach(HighlightColor.allCases) { color in colorButton(color) }
            }
        }
    }

    private func colorButton(_ color: HighlightColor) -> some View {
        let isOn = colorFilter == color
        return Button {
            colorFilter = isOn ? nil : color
        } label: {
            ZStack {
                HighlightSwatch(color: color, size: 24, lineWidth: isOn ? 2.5 : 1)
                if isOn { Image(systemName: "checkmark").font(.caption2.weight(.bold)).foregroundStyle(Color.onHighlight) }
            }
            .frame(width: 44, height: 44)
        }
        .accessibilityLabel("Only \(color.title.lowercased()) highlights")
        .accessibilityAddTraits(isOn ? .isSelected : [])
        .help("Only \(color.title.lowercased()) highlights")
    }

    @ViewBuilder private func highlightsList(_ isEmpty: Bool) -> some View {
        if isEmpty {
            emptyState("No highlights", systemImage: "highlighter", hint: "Select text in the book and pick a color.")
        } else if shownHighlights.isEmpty {
            emptyState("No matching highlights", systemImage: "magnifyingglass", hint: "Try another word or color.")
        } else {
            ScrollView {
                LazyVStack(spacing: 8) {
                    ForEach(shownHighlights) { highlight in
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
            emptyState("No bookmarks", systemImage: "bookmark", hint: "Tap the bookmark button to save a page.")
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
