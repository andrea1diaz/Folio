import SwiftUI

/// The small capsule that appears over selected text, or over a tapped highlight: a color per highlight and a few actions.
struct SelectionPopover: View {
    /// The tapped highlight's color, nil for a fresh selection.
    let selectedColor: HighlightColor?
    let hasComment: Bool
    /// The passage with its book and chapter, never the comment.
    let shareText: String
    let onColor: (HighlightColor) -> Void
    let onComment: () -> Void
    let onCopy: () -> Void
    /// Only offered when the dictionary has the passage.
    let onLookUp: (() -> Void)?
    /// Only a highlight that exists can be deleted.
    let onDelete: (() -> Void)?

    private static let itemSize: CGFloat = 44
    private static let spacing: CGFloat = 4
    private static let padding: CGFloat = 8
    private static let dividerWidth: CGFloat = 1 + 2 * 4
    /// Comment, copy and share.
    private static let actionCount = 3

    /// How big it is, from its parts, for placing it near the selection.
    static func size(canDelete: Bool, canLookUp: Bool = true) -> CGSize {
        let items = HighlightColor.allCases.count + actionCount + (canDelete ? 1 : 0) + (canLookUp ? 1 : 0)
        let count = CGFloat(items + 1)
        let width = CGFloat(items) * itemSize + dividerWidth + (count - 1) * spacing + 2 * padding
        return CGSize(width: width, height: itemSize + 2 * padding)
    }

    var body: some View {
        HStack(spacing: Self.spacing) {
            ForEach(HighlightColor.allCases) { color in dot(color) }
            Capsule().fill(Color.studioInk.opacity(0.2)).frame(width: 1, height: 24).padding(.horizontal, 4)
            action(hasComment ? "text.bubble.fill" : "text.bubble", label: hasComment ? "Edit comment" : "Comment", perform: onComment)
            action("doc.on.doc", label: "Copy", perform: onCopy)
            if let onLookUp { action("character.book.closed", label: "Look up", perform: onLookUp) }
            ShareLink(item: shareText) { icon("square.and.arrow.up") }
                .accessibilityLabel("Share quote")
                .help("Share quote")
            if let onDelete { action("trash", label: "Delete highlight", perform: onDelete) }
        }
        .padding(Self.padding)
        .studioOutlined(Capsule(), fill: .studioPaper)
    }

    private func dot(_ color: HighlightColor) -> some View {
        let isSelected = color == selectedColor
        return Button {
            onColor(color)
        } label: {
            ZStack {
                HighlightSwatch(color: color, size: 32, lineWidth: isSelected ? 2.5 : 1)
                if isSelected {
                    Image(systemName: "checkmark").font(.caption.weight(.bold)).foregroundStyle(Color.onHighlight)
                }
            }
            .frame(width: Self.itemSize, height: Self.itemSize)
        }
        .accessibilityLabel("\(color.title) highlight")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .help("\(color.title) highlight")
    }

    private func action(_ systemImage: String, label: String, perform: @escaping () -> Void) -> some View {
        Button(action: perform) { icon(systemImage) }
            .accessibilityLabel(label)
            .help(label)
    }

    private func icon(_ systemImage: String) -> some View {
        Image(systemName: systemImage)
            .font(.body.weight(.semibold))
            .foregroundStyle(Color.studioInk)
            .frame(width: Self.itemSize, height: Self.itemSize)
            .hoverEffect()
    }
}

#if DEBUG
    #Preview("New selection") {
        SelectionPopover(
            selectedColor: nil, hasComment: false, shareText: PreviewData.quote, onColor: { _ in }, onComment: {}, onCopy: {},
            onLookUp: {}, onDelete: nil
        )
        .padding(40)
        .background(Color.studioCream)
    }

    #Preview("Dark, largest text") {
        SelectionPopover(
            selectedColor: .blue, hasComment: true, shareText: PreviewData.quote, onColor: { _ in }, onComment: {}, onCopy: {},
            onLookUp: {}, onDelete: {}
        )
        .padding(40)
        .background(Color.studioCream)
        .preferredColorScheme(.dark)
        .dynamicTypeSize(.accessibility3)
    }
#endif
