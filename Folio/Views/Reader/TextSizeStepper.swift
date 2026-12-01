import SwiftUI

/// Smaller and larger text around the current size. A button turns off at its limit, so a tap never does nothing.
struct TextSizeStepper: View {
    @Binding var fontSize: Double

    var body: some View {
        HStack(spacing: 12) {
            step("Smaller text", systemImage: "textformat.size.smaller", delta: -ReaderSettings.fontSizeStep)
            Text(ReaderSettings.clamped(fontSize), format: .percent.precision(.fractionLength(0)))
                .font(.studioNumber)
                .foregroundStyle(Color.studioInk)
                .frame(minWidth: 72)
            step("Larger text", systemImage: "textformat.size.larger", delta: ReaderSettings.fontSizeStep)
        }
    }

    private func step(_ label: String, systemImage: String, delta: Double) -> some View {
        let canStep = ReaderSettings.canStep(fontSize, by: delta)
        return StudioCircleButton(systemImage: systemImage, label: label) {
            fontSize = ReaderSettings.clamped(fontSize + delta)
        }
        .disabled(!canStep)
        .opacity(canStep ? 1 : 0.4)
        .help(label)
    }
}

#if DEBUG
    #Preview("Text size") {
        TextSizeStepper(fontSize: .constant(1.1))
            .padding()
            .background(Color.studioPaper)
    }

    #Preview("Dark, largest text") {
        TextSizeStepper(fontSize: .constant(2.0))
            .padding()
            .background(Color.studioPaper)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
