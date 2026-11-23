import SwiftUI

/// The search field. It owns the text being typed, so keystrokes redraw only this view, and it
/// hands the library the text once typing pauses.
struct LibrarySearchField: View {
    @Binding var settledText: String
    var isFocused: FocusState<Bool>.Binding

    @State private var text = ""

    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass").foregroundStyle(Color.inkSoft)
            TextField("Search for books", text: $text)
                .foregroundStyle(Color.ink)
                .autocorrectionDisabled()
                .submitLabel(.search)
                .focused(isFocused)
            if !text.isEmpty {
                Button {
                    text = ""
                    settledText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Color.inkSoft)
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel("Clear search")
            }
        }
        .padding(.leading, 16)
        .padding(.trailing, text.isEmpty ? 16 : 0)
        .frame(minHeight: 48)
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
    private struct SearchFieldPreview: View {
        @FocusState private var isFocused: Bool

        var body: some View {
            LibrarySearchField(settledText: .constant(""), isFocused: $isFocused)
                .padding()
                .background(Color.pageCream)
        }
    }

    #Preview("Search") {
        SearchFieldPreview()
    }

    #Preview("Dark, largest text") {
        SearchFieldPreview()
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
