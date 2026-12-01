import SwiftUI

/// One side of a studio stepper: a round button that turns off and fades at its limit, so a tap never does nothing.
struct StudioStepButton: View {
    let label: String
    let systemImage: String
    let isEnabled: Bool
    let action: () -> Void

    var body: some View {
        StudioCircleButton(systemImage: systemImage, label: label, action: action)
            .disabled(!isEnabled)
            .opacity(isEnabled ? 1 : 0.4)
            .help(label)
    }
}
