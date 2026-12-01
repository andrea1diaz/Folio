import SwiftUI

/// Slower and faster around the auto-turn pace. A button turns off at its limit, so a tap never does nothing.
struct AutoTurnStepper: View {
    @Binding var seconds: Int

    var body: some View {
        HStack(spacing: 12) {
            step("Slower", systemImage: "tortoise", delta: AutoTurnPace.step)
            Text(AutoTurnPace.label(AutoTurnPace.clamped(seconds)))
                .font(.studioNumber)
                .foregroundStyle(Color.studioInk)
                .frame(minWidth: 96)
                .accessibilityLabel("Turn every")
                .accessibilityValue(AutoTurnPace.spokenLabel(AutoTurnPace.clamped(seconds)))
            step("Faster", systemImage: "hare", delta: -AutoTurnPace.step)
        }
    }

    private func step(_ label: String, systemImage: String, delta: Int) -> some View {
        StudioStepButton(label: label, systemImage: systemImage, isEnabled: AutoTurnPace.canStep(seconds, by: delta)) {
            seconds = AutoTurnPace.clamped(seconds + delta)
        }
    }
}

#if DEBUG
    #Preview("Auto-turn pace") {
        AutoTurnStepper(seconds: .constant(45))
            .padding()
            .background(Color.studioPaper)
    }

    #Preview("Dark, largest text") {
        AutoTurnStepper(seconds: .constant(AutoTurnPace.range.upperBound))
            .padding()
            .background(Color.studioPaper)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
