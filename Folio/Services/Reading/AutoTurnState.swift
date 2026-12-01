/// Whether auto-turn is on, and what holds its countdown: the person pausing it, or something else needing their attention.
nonisolated struct AutoTurnState: Equatable, Sendable {
    enum Hold: Hashable, Sendable {
        case sheet
        case popover
        case textOptions
        /// The person paused it from the corner ring. Only they resume it.
        case paused
    }

    private(set) var isOn = false
    private(set) var holds: Set<Hold> = []

    /// The countdown runs only while auto-turn is on and nothing holds it.
    var isTicking: Bool { isOn && holds.isEmpty }

    mutating func turnOn() { isOn = true }

    mutating func turnOff() {
        isOn = false
        holds.remove(.paused)
    }

    mutating func set(_ hold: Hold, isActive: Bool) {
        if isActive { holds.insert(hold) } else { holds.remove(hold) }
    }
}
