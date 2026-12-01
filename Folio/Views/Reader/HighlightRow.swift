import SwiftUI

/// One highlight in the annotations panel: where it is, the marked text and the comment.
struct HighlightRow: View {
    let highlight: Highlight
    let onSelect: () -> Void
    let onComment: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 4) {
            Button(action: onSelect) {
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 8) {
                        HighlightSwatch(color: highlight.color, size: 16)
                        Text(highlight.color.title).font(.chip).foregroundStyle(Color.studioInk)
                        if !highlight.chapterTitle.isEmpty {
                            Text(highlight.chapterTitle).font(.chip).foregroundStyle(Color.studioInkSoft).lineLimit(1)
                        }
                    }
                    Text(highlight.quote).font(.subheadline).foregroundStyle(Color.studioInk).lineLimit(4).multilineTextAlignment(.leading)
                    if !highlight.comment.isEmpty {
                        Label(highlight.comment, systemImage: "text.bubble")
                            .font(.subheadline)
                            .foregroundStyle(Color.studioInk)
                            .lineLimit(3)
                            .multilineTextAlignment(.leading)
                            .padding(10)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.studioCream, in: RoundedRectangle(cornerRadius: CornerRadius.inner))
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            Menu {
                Button(highlight.comment.isEmpty ? "Add comment" : "Edit comment", systemImage: "text.bubble", action: onComment)
                Button("Delete", systemImage: "trash", role: .destructive, action: onDelete)
            } label: {
                RowMenuLabel()
            }
        }
        .padding(.leading, 16)
        .padding(.vertical, 8)
        .padding(.trailing, 4)
        .readerRow(minHeight: 56)
        .accessibilityElement(children: .contain)
        .accessibilityAction(named: "Edit comment", onComment)
        .accessibilityAction(named: "Delete", onDelete)
    }
}

#if DEBUG
    #Preview("Highlight row") {
        VStack(spacing: 8) {
            HighlightRow(highlight: PreviewData.annotatedHighlight, onSelect: {}, onComment: {}, onDelete: {})
            HighlightRow(highlight: PreviewData.plainHighlight, onSelect: {}, onComment: {}, onDelete: {})
        }
        .padding()
        .background(Color.studioCream)
    }

    #Preview("Dark, largest text") {
        HighlightRow(highlight: PreviewData.annotatedHighlight, onSelect: {}, onComment: {}, onDelete: {})
            .padding()
            .background(Color.studioCream)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
