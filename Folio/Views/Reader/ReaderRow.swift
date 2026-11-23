import SwiftUI

extension View {
    /// A full-width cream rounded row, for the reader sheets' lists.
    func readerRow(minHeight: CGFloat) -> some View {
        frame(maxWidth: .infinity, minHeight: minHeight, alignment: .leading)
            .background(Color.cardCream, in: RoundedRectangle(cornerRadius: CornerRadius.row))
    }
}
