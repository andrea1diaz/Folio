import SwiftUI

/// The width of every studio outline.
enum StudioStroke {
    static let width: CGFloat = 1.5
    /// For small drawings, such as a cover under 96 pt wide, where the full line would be too heavy.
    static let fine: CGFloat = 1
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

    /// A fill inside a thin ink outline of the same shape, the studio look for capsules, rows and fields.
    func studioOutlined(_ shape: some InsettableShape, fill: Color, lineWidth: CGFloat = StudioStroke.width) -> some View {
        background(fill, in: shape).overlay(shape.strokeBorder(Color.studioInk, lineWidth: lineWidth))
    }

    /// The sage band a studio screen opens with, rounded and edged in ink along the bottom.
    func studioBand() -> some View {
        let band = UnevenRoundedRectangle(bottomLeadingRadius: CornerRadius.sheet, bottomTrailingRadius: CornerRadius.sheet)
        return background(Color.studioSage, in: band)
            .overlay(alignment: .bottom) {
                band.stroke(Color.studioInk, lineWidth: StudioStroke.width)
                    .mask(alignment: .bottom) { Rectangle().frame(height: CornerRadius.sheet + StudioStroke.width) }
            }
    }

    /// The cream sheet look shared by the studio sheets.
    func studioSheetStyle() -> some View {
        presentationBackground(Color.studioCream).presentationCornerRadius(28)
    }
}
