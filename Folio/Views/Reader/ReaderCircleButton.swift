import SwiftUI

/// A round icon button on cream, the shape the reader's controls share.
struct ReaderCircleButton: View {
    let systemImage: String
    let label: String
    var value = ""
    var size: CGFloat = 48
    var font = Font.title3.weight(.semibold)
    var fill = Color.cardCream
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(font)
                .foregroundStyle(Color.ink)
                .frame(width: size, height: size)
                .background(fill, in: Circle())
        }
        .accessibilityLabel(label)
        .accessibilityValue(value)
    }
}

#if DEBUG
    #Preview("Circle buttons") {
        HStack(spacing: 16) {
            ReaderCircleButton(systemImage: "list.bullet", label: "Contents", action: {})
            ReaderCircleButton(systemImage: "plus", label: "Larger text", fill: .fieldCream, action: {})
        }
        .padding()
        .background(Color.pageCream)
    }

    #Preview("Dark, largest text") {
        ReaderCircleButton(systemImage: "list.bullet", label: "Contents", action: {})
            .padding()
            .background(Color.pageCream)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
