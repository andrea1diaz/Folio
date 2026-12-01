import Foundation
import Observation
import UIKit

/// Turns the page every few seconds while auto-turn is on, keeping the screen awake meanwhile.
/// Any page change starts the countdown over, and a turn that can't move (the end of the book) turns it off.
@Observable
final class AutoTurner {
    private(set) var state = AutoTurnState()
    /// A new pace starts the wait over, so it never runs out on the old one.
    var seconds = AutoTurnPace.defaultSeconds {
        didSet { if seconds != oldValue { restart() } }
    }
    /// When the wait for the next turn began, nil while auto-turn is off or held, for the countdown ring.
    private(set) var countdownStart: Date?

    var isOn: Bool { state.isOn }
    var isPaused: Bool { state.holds.contains(.paused) }

    @ObservationIgnored private let turn: () async -> Bool
    @ObservationIgnored private let sleep: (Duration) async throws -> Void
    @ObservationIgnored private let keepAwake: (Bool) -> Void
    @ObservationIgnored private var countdown: Task<Void, Never>?

    init(
        turn: @escaping () async -> Bool,
        sleep: @escaping (Duration) async throws -> Void = { try await Task.sleep(for: $0) },
        keepAwake: @escaping (Bool) -> Void = { UIApplication.shared.isIdleTimerDisabled = $0 }
    ) {
        self.turn = turn
        self.sleep = sleep
        self.keepAwake = keepAwake
    }

    func toggle() {
        if state.isOn {
            stop()
        } else {
            state.turnOn()
            keepAwake(true)
            restart()
        }
    }

    func stop() {
        guard state.isOn else { return }
        state.turnOff()
        countdown?.cancel()
        countdown = nil
        countdownStart = nil
        keepAwake(false)
    }

    func togglePause() {
        guard state.isOn else { return }
        setHold(.paused, isActive: !isPaused)
    }

    func setHold(_ hold: AutoTurnState.Hold, isActive: Bool) {
        guard state.holds.contains(hold) != isActive else { return }
        state.set(hold, isActive: isActive)
        restart()
    }

    /// A page was shown, by hand, by a jump or by the last automatic turn: the full wait starts again from here.
    func restart() {
        countdown?.cancel()
        countdown = nil
        countdownStart = state.isTicking ? .now : nil
        guard state.isTicking else { return }
        let turn = turn
        let sleep = sleep
        countdown = Task { [weak self] in
            while let seconds = self?.seconds {
                do { try await sleep(.seconds(seconds)) } catch { return }
                guard !Task.isCancelled else { return }
                let moved = await turn()
                guard !Task.isCancelled else { return }
                if !moved {
                    self?.stop()
                    return
                }
                self?.countdownStart = .now
            }
        }
    }
}
