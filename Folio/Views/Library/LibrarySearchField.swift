import SwiftUI

/// The search field. It owns the text being typed, so keystrokes redraw only this view, and it
/// hands the library the text once typing pauses.
struct LibrarySearchField: View {
    @Binding var settledText: String
    var isFocused: FocusState<Bool>.Binding

    @State private var text = ""

    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass").foregroundStyle(Color.studioInkSoft)
            TextField("Search for books", text: $text)
                .foregroundStyle(Color.studioInk)
                .autocorrectionDisabled()
                .submitLabel(.search)
                .focused(isFocused)
            if !text.isEmpty {
                Button {
                    text = ""
                    settledText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Color.studioInkSoft)
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel("Clear search")
            }
        }
        .padding(.leading, 16)
        .padding(.trailing, text.isEmpty ? 16 : 0)
        .frame(minHeight: 44)
        .background(Color.studioCream, in: Capsule())
        .overlay(Capsule().strokeBorder(Color.studioInk, lineWidth: StudioStroke.width))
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
                .background(Color.studioSage)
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
