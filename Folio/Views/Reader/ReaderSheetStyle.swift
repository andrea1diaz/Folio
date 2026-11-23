import SwiftUI

extension View {
    /// The cream sheet look shared by the reader's sheets.
    func readerSheetStyle() -> some View {
        presentationBackground(Color.pageCream).presentationCornerRadius(28)
    }
}
