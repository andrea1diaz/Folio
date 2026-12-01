import SwiftUI

/// One bookmark in the annotations panel: its chapter, how far into the book it is and when it was saved.
struct BookmarkRow: View {
    let bookmark: Bookmark
    let onSelect: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: 4) {
            Button(action: onSelect) {
                HStack(spacing: 12) {
                    Image(systemName: "bookmark.fill")
                        .foregroundStyle(Color.studioInk)
                        .frame(width: 36, height: 36)
                        .studioOutlined(Circle(), fill: .studioCream, lineWidth: 1)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(bookmark.chapterTitle.isEmpty ? "Bookmark" : bookmark.chapterTitle)
                            .font(.studioRowTitle)
                            .foregroundStyle(Color.studioInk)
                            .multilineTextAlignment(.leading)
                        HStack(spacing: 8) {
                            Text(bookmark.position, format: .percent.precision(.fractionLength(0)))
                            Text(bookmark.createdAt, format: .dateTime.day().month().year())
                        }
                        .font(.chip)
                        .foregroundStyle(Color.studioInkSoft)
                    }
                    Spacer(minLength: 8)
                }
                .contentShape(Rectangle())
            }
            Menu {
                Button("Delete", systemImage: "trash", role: .destructive, action: onDelete)
            } label: {
                RowMenuLabel()
            }
        }
        .padding(.leading, 12)
        .padding(.vertical, 8)
        .padding(.trailing, 4)
        .readerRow(minHeight: 56)
        .accessibilityElement(children: .contain)
        .accessibilityAction(named: "Delete", onDelete)
    }
}

#if DEBUG
    #Preview("Bookmark row") {
        BookmarkRow(bookmark: PreviewData.bookmark, onSelect: {}, onDelete: {})
            .padding()
            .background(Color.studioCream)
    }

    #Preview("Dark, largest text") {
        BookmarkRow(bookmark: PreviewData.bookmark, onSelect: {}, onDelete: {})
            .padding()
            .background(Color.studioCream)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
