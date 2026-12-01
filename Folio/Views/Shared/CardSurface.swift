import SwiftUI

extension View {
    /// The padded cream card the book info and settings cards share.
    func cardSurface() -> some View {
        padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.cardCream, in: RoundedRectangle(cornerRadius: CornerRadius.card))
    }
}
