import SwiftUI

/// A round outlined icon button in the studio look, on cream, or filled with ink for the main action.
struct StudioCircleButton: View {
    let systemImage: String
    let label: String
    var isFilled = false
    var size: CGFloat = 44
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            StudioCircleLabel(systemImage: systemImage, isFilled: isFilled, size: size)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

/// The face of `StudioCircleButton`, for menus that need the same look.
struct StudioCircleLabel: View {
    let systemImage: String
    var isFilled = false
    var size: CGFloat = 44

    var body: some View {
        Image(systemName: systemImage)
            .font(.body.weight(.semibold))
            .foregroundStyle(isFilled ? Color.studioCream : Color.studioInk)
            .frame(width: size, height: size)
            .background(isFilled ? Color.studioInk : Color.studioCream, in: Circle())
            .overlay(Circle().strokeBorder(Color.studioInk, lineWidth: StudioStroke.width))
            .contentShape(Circle())
    }
}

#if DEBUG
    #Preview("Circle buttons") {
        HStack(spacing: 12) {
            StudioCircleButton(systemImage: "chart.bar", label: "Reading stats", action: {})
            StudioCircleButton(systemImage: "plus", label: "Import books", isFilled: true, action: {})
        }
        .padding()
        .background(Color.studioSage)
    }

    #Preview("Dark, largest text") {
        HStack(spacing: 12) {
            StudioCircleButton(systemImage: "chart.bar", label: "Reading stats", action: {})
            StudioCircleButton(systemImage: "plus", label: "Import books", isFilled: true, action: {})
        }
        .padding()
        .background(Color.studioSage)
        .preferredColorScheme(.dark)
        .dynamicTypeSize(.accessibility3)
    }
#endif
