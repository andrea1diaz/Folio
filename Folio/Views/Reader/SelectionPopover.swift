import SwiftUI

/// The small capsule that appears over selected text, or over a tapped highlight: a color per highlight and a few actions.
struct SelectionPopover: View {
    /// The tapped highlight's color, nil for a fresh selection.
    let selectedColor: HighlightColor?
    let hasComment: Bool
    let onColor: (HighlightColor) -> Void
    let onComment: () -> Void
    let onCopy: () -> Void
    /// Only a highlight that exists can be deleted.
    let onDelete: (() -> Void)?

    private static let itemSize: CGFloat = 44
    private static let spacing: CGFloat = 4
    private static let padding: CGFloat = 8
    private static let dividerWidth: CGFloat = 1 + 2 * 4

    /// How big it is, from its parts, for placing it near the selection.
    static func size(canDelete: Bool) -> CGSize {
        let items = HighlightColor.allCases.count + 2 + (canDelete ? 1 : 0)
        let count = CGFloat(items + 1)
        let width = CGFloat(items) * itemSize + dividerWidth + (count - 1) * spacing + 2 * padding
        return CGSize(width: width, height: itemSize + 2 * padding)
    }

    var body: some View {
        HStack(spacing: Self.spacing) {
            ForEach(HighlightColor.allCases) { color in dot(color) }
            Capsule().fill(Color.ink.opacity(0.15)).frame(width: 1, height: 24).padding(.horizontal, 4)
            action(hasComment ? "text.bubble.fill" : "text.bubble", label: hasComment ? "Edit comment" : "Comment", perform: onComment)
            action("doc.on.doc", label: "Copy", perform: onCopy)
            if let onDelete { action("trash", label: "Delete highlight", perform: onDelete) }
        }
        .padding(Self.padding)
        .background(Color.cardCream, in: Capsule())
        .shadow(color: Color.ink.opacity(0.2), radius: 10, y: 4)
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
    }

    private func action(_ systemImage: String, label: String, perform: @escaping () -> Void) -> some View {
        Button(action: perform) {
            Image(systemName: systemImage)
                .font(.body.weight(.semibold))
                .foregroundStyle(Color.ink)
                .frame(width: 44, height: 44)
        }
        .accessibilityLabel(label)
    }
}

#if DEBUG
    #Preview("New selection") {
        SelectionPopover(selectedColor: nil, hasComment: false, onColor: { _ in }, onComment: {}, onCopy: {}, onDelete: nil)
            .padding(40)
            .background(Color.pageCream)
    }

    #Preview("Dark, largest text") {
        SelectionPopover(selectedColor: .blue, hasComment: true, onColor: { _ in }, onComment: {}, onCopy: {}, onDelete: {})
            .padding(40)
            .background(Color.pageCream)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
