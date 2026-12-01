import SwiftUI

/// An outlined capsule search field on paper, for searches inside a studio sheet.
struct StudioSearchField: View {
    let prompt: String
    @Binding var text: String
    var isFocused: FocusState<Bool>.Binding

    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass").foregroundStyle(Color.studioInkSoft).accessibilityHidden(true)
            TextField(prompt, text: $text)
                .foregroundStyle(Color.studioInk)
                .autocorrectionDisabled()
                .submitLabel(.search)
                .focused(isFocused)
        }
        .padding(.horizontal, 16)
        .frame(minHeight: 48)
        .studioOutlined(Capsule(), fill: .studioPaper)
    }
}

#if DEBUG
    private struct SearchFieldPreview: View {
        @State private var text = ""
        @FocusState private var isFocused: Bool

        var body: some View {
            StudioSearchField(prompt: "Search in book", text: $text, isFocused: $isFocused)
                .padding()
                .background(Color.studioCream)
        }
    }

    #Preview("Search field") {
        SearchFieldPreview()
    }

    #Preview("Dark, largest text") {
        SearchFieldPreview()
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
