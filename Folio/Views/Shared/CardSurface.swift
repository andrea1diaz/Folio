import SwiftUI

extension View {
    /// The padded cream card the book info and settings cards share.
    func cardSurface() -> some View {
        padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.cardCream, in: RoundedRectangle(cornerRadius: CornerRadius.card))
    }

    /// A small capsule action on a card, at least 44 pt tall.
    func cardPillLabel() -> some View {
        font(.chip)
            .foregroundStyle(Color.ink)
            .padding(.horizontal, 16)
            .frame(minHeight: 44)
            .background(Color.fieldCream, in: Capsule())
    }
}
