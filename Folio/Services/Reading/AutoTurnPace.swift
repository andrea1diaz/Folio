import Foundation

/// How often auto-turn turns the page, in seconds, kept for every book.
nonisolated enum AutoTurnPace {
    static let storageKey = "reader.autoTurnSeconds"
    static let range = 10...300
    static let step = 5
    static let defaultSeconds = 45
    static let presets = [20, 30, 45, 60, 90]

    private static let paces = SteppedRange(bounds: Double(range.lowerBound)...Double(range.upperBound), step: Double(step))

    static func clamped(_ seconds: Int) -> Int {
        Int(paces.clamped(Double(seconds)))
    }

    static func canStep(_ seconds: Int, by delta: Int) -> Bool {
        paces.canStep(Double(seconds), by: Double(delta))
    }

    /// The presets, plus the pace set with the stepper when it isn't one of them, so the menu always ticks one.
    static func menuChoices(including seconds: Int) -> [Int] {
        presets.contains(seconds) ? presets : (presets + [seconds]).sorted()
    }

    /// "45 s", "1 min" or "1 min 30 s".
    static func label(_ seconds: Int) -> String {
        let (minutes, rest) = parts(seconds)
        if minutes == 0 { return "\(rest) s" }
        return rest == 0 ? "\(minutes) min" : "\(minutes) min \(rest) s"
    }

    /// The pace in words, for VoiceOver.
    static func spokenLabel(_ seconds: Int) -> String {
        let (minutes, rest) = parts(seconds)
        return [unit(minutes, "minute"), unit(rest, "second")].compactMap { $0 }.joined(separator: " ")
    }

    /// What VoiceOver says about a running auto-turn, on the ring and after "On" on the bar button.
    static func spokenStatus(_ seconds: Int, isPaused: Bool) -> String {
        isPaused ? "Paused" : "Every \(spokenLabel(seconds))"
    }

    private static func parts(_ seconds: Int) -> (minutes: Int, seconds: Int) {
        let (minutes, rest) = seconds.quotientAndRemainder(dividingBy: 60)
        return (minutes, rest)
    }

    private static func unit(_ count: Int, _ name: String) -> String? {
        guard count > 0 else { return nil }
        return count == 1 ? "1 \(name)" : "\(count) \(name)s"
    }
}
