/// A setting that moves in fixed steps between two limits, such as the text size or the auto-turn pace.
nonisolated struct SteppedRange: Sendable {
    let bounds: ClosedRange<Double>
    let step: Double

    func clamped(_ value: Double) -> Double {
        let stepped = (value / step).rounded() * step
        return min(max(stepped, bounds.lowerBound), bounds.upperBound)
    }

    /// Whether one more step by `delta` still changes the value, so the button can be turned off at the limit.
    func canStep(_ value: Double, by delta: Double) -> Bool {
        clamped(value + delta) != clamped(value)
    }
}
