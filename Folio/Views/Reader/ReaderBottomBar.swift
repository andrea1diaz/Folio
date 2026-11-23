import SwiftUI

/// The reader's round buttons for contents, search, bookmark, annotations and settings.
struct ReaderBottomBar: View {
    let isBookmarked: Bool
    let showContents: () -> Void
    let showSearch: () -> Void
    let toggleBookmark: () -> Void
    let showAnnotations: () -> Void
    let showSettings: () -> Void

    var body: some View {
        HStack(spacing: 16) {
            ReaderCircleButton(systemImage: "list.bullet", label: "Contents", action: showContents)
            ReaderCircleButton(systemImage: "magnifyingglass", label: "Search in book", action: showSearch)
            ReaderCircleButton(
                systemImage: isBookmarked ? "bookmark.fill" : "bookmark", label: "Bookmark", value: isBookmarked ? "Bookmarked" : "",
                action: toggleBookmark)
            ReaderCircleButton(systemImage: "highlighter", label: "Annotations", action: showAnnotations)
            ReaderCircleButton(systemImage: "textformat.size", label: "Reading settings", action: showSettings)
        }
        .padding(.bottom, 16)
        .transition(.opacity)
    }
}

#if DEBUG
    #Preview("Bottom bar") {
        ReaderBottomBar(isBookmarked: true, showContents: {}, showSearch: {}, toggleBookmark: {}, showAnnotations: {}, showSettings: {})
            .padding()
            .background(Color.pageCream)
    }

    #Preview("Dark, largest text") {
        ReaderBottomBar(isBookmarked: true, showContents: {}, showSearch: {}, toggleBookmark: {}, showAnnotations: {}, showSettings: {})
            .padding()
            .background(Color.pageCream)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
