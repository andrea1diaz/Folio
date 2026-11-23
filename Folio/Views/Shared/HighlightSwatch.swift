import SwiftUI

/// A highlight color as a dot with an ink outline, so the pale colors stay visible on cream.
struct HighlightSwatch: View {
    let color: HighlightColor
    var size: CGFloat = 20
    var lineWidth: CGFloat = 1

    var body: some View {
        Circle()
            .fill(color.color)
            .overlay(Circle().strokeBorder(Color.ink, lineWidth: lineWidth))
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}

#if DEBUG
    #Preview("Swatches") {
        HStack(spacing: 12) {
            ForEach(HighlightColor.allCases) { HighlightSwatch(color: $0, size: 32) }
        }
        .padding()
        .background(Color.cardCream)
    }

    #Preview("Dark, largest text") {
        HighlightSwatch(color: .green, size: 32, lineWidth: 2.5)
            .padding()
            .background(Color.cardCream)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
