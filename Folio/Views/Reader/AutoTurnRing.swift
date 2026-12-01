import SwiftUI

/// The small ring in the page's corner while auto-turn is on: it fills up until the next turn and stays empty while
/// paused or held by a sheet or popover. Tapping it pauses and resumes, long-pressing turns auto-turn off, so both work
/// with the controls hidden. It reads the turner itself, so a new countdown redraws only the ring.
struct AutoTurnRing: View {
    let turner: AutoTurner

    var body: some View {
        Button(action: turner.togglePause) {
            ZStack {
                StudioCircleLabel(systemImage: turner.isPaused ? "play.fill" : "pause.fill", size: 36)
                if let start = turner.countdownStart {
                    CountdownArc(start: start, seconds: turner.seconds).id(start)
                }
            }
            .frame(width: 44, height: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .hoverEffect()
        .contextMenu { Button("Turn off auto-turn", systemImage: "xmark", action: turner.stop) }
        .help(turner.isPaused ? "Resume auto-turn" : "Pause auto-turn")
        .accessibilityLabel(turner.isPaused ? "Resume auto-turn" : "Pause auto-turn")
        .accessibilityValue(AutoTurnPace.spokenStatus(turner.seconds, isPaused: turner.isPaused))
        .accessibilityAction(named: "Turn off auto-turn", turner.stop)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }
}

/// The ring's fill for one wait, drawn once and animated to full over what's left of it.
private struct CountdownArc: View {
    let start: Date
    let seconds: Int

    @State private var fill = 0.0

    var body: some View {
        Circle()
            .trim(from: 0, to: fill)
            .stroke(Color.studioInk, style: StrokeStyle(lineWidth: 3, lineCap: .round))
            .rotationEffect(.degrees(-90))
            .frame(width: 26, height: 26)
            .onAppear {
                let elapsed = min(max(Date.now.timeIntervalSince(start), 0), Double(seconds))
                fill = elapsed / Double(seconds)
                withAnimation(.linear(duration: Double(seconds) - elapsed)) { fill = 1 }
            }
    }
}

#if DEBUG
    private struct AutoTurnRingPreview: View {
        @State private var running = AutoTurner(turn: { true }, keepAwake: { _ in })
        @State private var paused = AutoTurner(turn: { true }, keepAwake: { _ in })

        var body: some View {
            HStack(spacing: 24) {
                AutoTurnRing(turner: running)
                AutoTurnRing(turner: paused)
            }
            .padding()
            .background(Color.studioCream)
            .onAppear {
                running.seconds = 10
                running.toggle()
                paused.toggle()
                paused.togglePause()
            }
        }
    }

    #Preview("Auto-turn ring") {
        AutoTurnRingPreview()
    }

    #Preview("Dark, largest text") {
        AutoTurnRingPreview()
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
