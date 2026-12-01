import SwiftUI

/// A multi-line text box on outlined paper with a placeholder, for private comments and reviews.
struct StudioTextEditor: View {
    let placeholder: String
    @Binding var text: String
    var isFocused: FocusState<Bool>.Binding

    var body: some View {
        TextEditor(text: $text)
            .focused(isFocused)
            .scrollContentBackground(.hidden)
            .foregroundStyle(Color.studioInk)
            .padding(12)
            .frame(minHeight: 140)
            .studioOutlined(RoundedRectangle(cornerRadius: CornerRadius.row), fill: .studioPaper)
            .overlay(alignment: .topLeading) {
                if text.isEmpty {
                    Text(placeholder)
                        .foregroundStyle(Color.studioInkSoft)
                        .padding(.horizontal, 17)
                        .padding(.vertical, 20)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
            }
    }
}

#if DEBUG
    private struct TextEditorPreview: View {
        @State private var text = ""
        @FocusState private var isFocused: Bool

        var body: some View {
            StudioTextEditor(placeholder: "Add a private comment", text: $text, isFocused: $isFocused)
                .padding()
                .background(Color.studioCream)
        }
    }

    #Preview("Text editor") {
        TextEditorPreview()
    }

    #Preview("Dark, largest text") {
        TextEditorPreview()
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
