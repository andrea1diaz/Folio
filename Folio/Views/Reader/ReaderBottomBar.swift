import SwiftUI

/// The reader's round buttons for contents, search and settings.
struct ReaderBottomBar: View {
    let showContents: () -> Void
    let showSearch: () -> Void
    let showSettings: () -> Void

    var body: some View {
        HStack(spacing: 16) {
            ReaderCircleButton(systemImage: "list.bullet", label: "Contents", action: showContents)
            ReaderCircleButton(systemImage: "magnifyingglass", label: "Search in book", action: showSearch)
            ReaderCircleButton(systemImage: "textformat.size", label: "Reading settings", action: showSettings)
        }
        .padding(.bottom, 16)
        .transition(.opacity)
    }
}

#if DEBUG
    #Preview("Bottom bar") {
        ReaderBottomBar(showContents: {}, showSearch: {}, showSettings: {})
            .padding()
            .background(Color.pageCream)
    }

    #Preview("Dark, largest text") {
        ReaderBottomBar(showContents: {}, showSearch: {}, showSettings: {})
            .padding()
            .background(Color.pageCream)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
