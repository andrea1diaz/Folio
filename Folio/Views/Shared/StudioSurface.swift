import SwiftUI

/// The width of every studio outline.
enum StudioStroke {
    static let width: CGFloat = 1.5
}

extension View {
    /// A padded paper card with a thin ink outline, for the book details screen.
    func studioCard(padding: CGFloat = 16) -> some View {
        self.padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.studioPaper, in: RoundedRectangle(cornerRadius: CornerRadius.card))
            .overlay(RoundedRectangle(cornerRadius: CornerRadius.card).strokeBorder(Color.studioInk, lineWidth: StudioStroke.width))
    }

    /// An outlined capsule label, filled with sage for the main action, at least 44 pt tall. Small actions take a thinner line.
    func studioPillLabel(filled: Bool = false, lineWidth: CGFloat = StudioStroke.width) -> some View {
        font(.capsuleButton)
            .foregroundStyle(Color.studioInk)
            .padding(.horizontal, 18)
            .frame(minHeight: 44)
            .background(filled ? Color.studioSage : Color.studioCream, in: Capsule())
            .overlay(Capsule().strokeBorder(Color.studioInk, lineWidth: lineWidth))
    }
}
