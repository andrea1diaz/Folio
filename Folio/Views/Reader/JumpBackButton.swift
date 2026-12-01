import SwiftUI

/// "Back to 42%", offered for a few seconds after a jump from the contents, search, annotations or scrubber.
struct JumpBackButton: View {
    let position: Double
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label {
                Text("Back to \(position, format: .percent.precision(.fractionLength(0)))")
            } icon: {
                Image(systemName: "arrow.uturn.backward")
            }
            .studioPillLabel(lineWidth: 1)
        }
        .buttonStyle(.plain)
        .hoverEffect()
        .accessibilityHint("Returns to where you were before the jump")
    }
}

#if DEBUG
    #Preview("Jump back") {
        JumpBackButton(position: 0.42, action: {})
            .padding()
            .background(Color.studioCream)
    }

    #Preview("Dark, largest text") {
        JumpBackButton(position: 0.42, action: {})
            .padding()
            .background(Color.studioCream)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
