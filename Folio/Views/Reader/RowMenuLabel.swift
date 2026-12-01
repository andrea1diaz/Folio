import SwiftUI

/// The ellipsis that opens a row's menu.
struct RowMenuLabel: View {
    var body: some View {
        Image(systemName: "ellipsis")
            .font(.body.weight(.semibold))
            .foregroundStyle(Color.studioInk)
            .frame(width: 44, height: 44)
            .accessibilityLabel("More")
    }
}
