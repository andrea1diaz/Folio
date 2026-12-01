import SwiftUI

/// Write or edit the private comment on a highlight. Typed changes are never dropped by a swipe: closing asks first.
struct CommentSheet: View {
    let quote: String
    let color: HighlightColor
    let onSave: (String) -> Void
    let onCancel: () -> Void

    private let original: String
    @State private var text: String
    @State private var isConfirmingDiscard = false
    @FocusState private var isFocused: Bool

    init(quote: String, color: HighlightColor, comment: String, onSave: @escaping (String) -> Void, onCancel: @escaping () -> Void) {
        self.quote = quote
        self.color = color
        self.onSave = onSave
        self.onCancel = onCancel
        original = comment
        _text = State(initialValue: comment)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            SheetHeader(title: "Comment", onClose: close)
            HStack(alignment: .top, spacing: 12) {
                HighlightSwatch(color: color)
                Text(quote)
                    .font(.subheadline)
                    .foregroundStyle(Color.studioInk)
                    .lineLimit(4)
            }
            .padding(16)
            .readerRow(minHeight: 0)
            .accessibilityElement(children: .combine)
            .accessibilityLabel("\(color.title) highlight: \(quote)")
            StudioTextEditor(placeholder: "Add a private comment", text: $text, isFocused: $isFocused)
                .accessibilityLabel("Comment")
            Button {
                onSave(text)
            } label: {
                Text("Save").frame(maxWidth: .infinity).studioPillLabel(filled: true)
            }
            .buttonStyle(.plain)
            .keyboardShortcut(.return, modifiers: .command)
        }
        .padding(24)
        .studioSheetStyle()
        .presentationDetents([.medium, .large])
        .interactiveDismissDisabled(text != original)
        .confirmationDialog("Discard your changes to this comment?", isPresented: $isConfirmingDiscard, titleVisibility: .visible) {
            Button("Discard changes", role: .destructive, action: onCancel)
            Button("Keep editing", role: .cancel) {}
        }
        .task { isFocused = true }
    }

    private func close() {
        if text == original { onCancel() } else { isConfirmingDiscard = true }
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
