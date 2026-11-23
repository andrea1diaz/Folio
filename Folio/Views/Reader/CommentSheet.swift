import SwiftUI

/// Write or edit the private comment on a highlight.
struct CommentSheet: View {
    let quote: String
    let color: HighlightColor
    let onSave: (String) -> Void
    let onCancel: () -> Void

    @State private var text: String
    @FocusState private var isFocused: Bool

    init(quote: String, color: HighlightColor, comment: String, onSave: @escaping (String) -> Void, onCancel: @escaping () -> Void) {
        self.quote = quote
        self.color = color
        self.onSave = onSave
        self.onCancel = onCancel
        _text = State(initialValue: comment)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            SheetHeader(title: "Comment", onClose: onCancel)
            HStack(alignment: .top, spacing: 12) {
                HighlightSwatch(color: color)
                Text(quote)
                    .font(.subheadline)
                    .foregroundStyle(Color.ink)
                    .lineLimit(4)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.cardCream, in: RoundedRectangle(cornerRadius: CornerRadius.row))
            .accessibilityElement(children: .combine)
            .accessibilityLabel("\(color.title) highlight: \(quote)")
            TextEditor(text: $text)
                .focused($isFocused)
                .scrollContentBackground(.hidden)
                .foregroundStyle(Color.ink)
                .padding(12)
                .frame(minHeight: 140)
                .background(Color.fieldCream, in: RoundedRectangle(cornerRadius: CornerRadius.row))
                .overlay(alignment: .topLeading) {
                    if text.isEmpty {
                        Text("Add a private comment")
                            .foregroundStyle(Color.inkSoft)
                            .padding(.horizontal, 17)
                            .padding(.vertical, 20)
                            .allowsHitTesting(false)
                            .accessibilityHidden(true)
                    }
                }
                .accessibilityLabel("Comment")
            Button {
                onSave(text)
            } label: {
                Text("Save")
                    .font(.capsuleButton)
                    .foregroundStyle(Color.onAccent)
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .background(Color.accentCoral, in: Capsule())
            }
        }
        .padding(24)
        .readerSheetStyle()
        .presentationDetents([.medium, .large])
        .task { isFocused = true }
    }
}

#if DEBUG
    #Preview("Comment") {
        Color.clear.sheet(isPresented: .constant(true)) {
            CommentSheet(quote: PreviewData.quote, color: .violet, comment: "", onSave: { _ in }, onCancel: {})
        }
    }

    #Preview("Dark, largest text") {
        Color.clear.sheet(isPresented: .constant(true)) {
            CommentSheet(quote: PreviewData.quote, color: .green, comment: "Come back to this", onSave: { _ in }, onCancel: {})
        }
        .preferredColorScheme(.dark)
        .dynamicTypeSize(.accessibility3)
    }
#endif
