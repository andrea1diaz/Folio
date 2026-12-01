import SwiftUI

/// The reader's round buttons for contents, search, bookmark, annotations and the Aa text options.
struct ReaderBottomBar: View {
    let isBookmarked: Bool
    let showContents: () -> Void
    let showSearch: () -> Void
    let toggleBookmark: () -> Void
    let showAnnotations: () -> Void
    let showSettings: () -> Void

    @State private var showsTextOptions = false
    /// "More reading settings" waits until the popover is gone, so the sheet isn't presented over it.
    @State private var opensSettingsAfterPopover = false

    var body: some View {
        HStack(spacing: 16) {
            button("list.bullet", "Contents", action: showContents)
            button("magnifyingglass", "Search in book", action: showSearch)
            button(isBookmarked ? "bookmark.fill" : "bookmark", "Bookmark", isFilled: isBookmarked, action: toggleBookmark)
                .accessibilityValue(isBookmarked ? "Bookmarked" : "")
            button("highlighter", "Annotations", action: showAnnotations)
            button("textformat.size", "Text options") { showsTextOptions = true }
                .popover(isPresented: $showsTextOptions, arrowEdge: .bottom) {
                    ReaderTextOptions {
                        opensSettingsAfterPopover = true
                        showsTextOptions = false
                    }
                    .onDisappear {
                        guard opensSettingsAfterPopover else { return }
                        opensSettingsAfterPopover = false
                        showSettings()
                    }
                }
        }
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }

    private func button(_ systemImage: String, _ label: String, isFilled: Bool = false, action: @escaping () -> Void) -> some View {
        StudioCircleButton(systemImage: systemImage, label: label, isFilled: isFilled, action: action)
            .hoverEffect()
            .help(label)
            .accessibilityShowsLargeContentViewer()
    }
}

#if DEBUG
    #Preview("Bottom bar") {
        ReaderBottomBar(isBookmarked: true, showContents: {}, showSearch: {}, toggleBookmark: {}, showAnnotations: {}, showSettings: {})
            .padding()
            .background(Color.studioCream)
    }

    #Preview("Dark, largest text") {
        ReaderBottomBar(isBookmarked: true, showContents: {}, showSearch: {}, toggleBookmark: {}, showAnnotations: {}, showSettings: {})
            .padding()
            .background(Color.studioCream)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
