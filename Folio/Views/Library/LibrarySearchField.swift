import SwiftUI

/// The search field. It owns the text being typed, so keystrokes redraw only this view, and it
/// hands the library the text once typing pauses.
struct LibrarySearchField: View {
    @Binding var settledText: String

    @State private var text = ""

    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass").foregroundStyle(Color.inkSoft)
            TextField("Search for books", text: $text)
                .foregroundStyle(Color.ink)
                .autocorrectionDisabled()
        }
        .padding(.horizontal, 16)
        .frame(height: 48)
        .background(Color.cardCream, in: Capsule())
        .task(id: text) {
            guard text != settledText else { return }
            try? await Task.sleep(for: .milliseconds(250))
            guard !Task.isCancelled else { return }
            settledText = text
        }
    }
}

#if DEBUG
    #Preview("Search") {
        LibrarySearchField(settledText: .constant(""))
            .padding()
            .background(Color.pageCream)
    }

    #Preview("Dark, largest text") {
        LibrarySearchField(settledText: .constant(""))
            .padding()
            .background(Color.pageCream)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
