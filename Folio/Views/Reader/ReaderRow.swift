import SwiftUI

extension View {
    /// A full-width outlined paper row, for the reader sheets' lists.
    func readerRow(minHeight: CGFloat) -> some View {
        frame(maxWidth: .infinity, minHeight: minHeight, alignment: .leading)
            .studioOutlined(RoundedRectangle(cornerRadius: CornerRadius.row), fill: .studioPaper)
    }
}
