import Testing

@testable import Folio

@MainActor
@Suite(.timeLimit(.minutes(1)))
struct AutoTurnerTests {
    /// Counts turns and what the screen was asked, answering each turn from `moves`. Waits take no time unless the
    /// turner is made with `waitsForever`, which keeps each wait open until it's cancelled.
    @MainActor private final class Recorder {
        var turns = 0
        var waits: [Duration] = []
        var awake: [Bool] = []
        var moves: [Bool]
        private var stopWaiters: [CheckedContinuation<Void, Never>] = []

        init(moves: [Bool]) {
            self.moves = moves
        }

        func turner(waitsForever: Bool = false) -> AutoTurner {
            AutoTurner(
                turn: {
                    self.turns += 1
                    return self.moves.isEmpty ? false : self.moves.removeFirst()
                },
                sleep: { duration in
                    self.waits.append(duration)
                    if waitsForever { try await Task.sleep(for: .seconds(3600)) }
                },
                keepAwake: { isAwake in
                    self.awake.append(isAwake)
                    guard !isAwake else { return }
                    self.stopWaiters.forEach { $0.resume() }
                    self.stopWaiters = []
                })
        }

        /// Returns once the turner has let the screen lock, which it does only when it stops.
        func stopped() async {
            if awake.last == false { return }
            await withCheckedContinuation { stopWaiters.append($0) }
        }
    }

    /// Lets the turner's countdown task run until `condition` holds, for waits that never finish on their own.
    private func until(_ condition: () -> Bool) async {
        for _ in 0..<1000 where !condition() { await Task.yield() }
    }

    @Test func turnsAtThePaceUntilATurnCantMove() async {
        let recorder = Recorder(moves: [true, true, false])
        let turner = recorder.turner()
        turner.seconds = 30

        turner.toggle()
        await recorder.stopped()

        #expect(recorder.turns == 3)
        #expect(recorder.waits == [.seconds(30), .seconds(30), .seconds(30)])
        #expect(!turner.state.isOn)
        #expect(recorder.awake == [true, false])
    }

    @Test func aHoldKeepsThePageUntilItCloses() async {
        let recorder = Recorder(moves: [true, false])
        let turner = recorder.turner()
        turner.setHold(.sheet, isActive: true)

        turner.toggle()
        for _ in 0..<20 { await Task.yield() }
        #expect(recorder.turns == 0)
        #expect(turner.state.isOn)
        #expect(turner.countdownStart == nil)

        turner.setHold(.sheet, isActive: false)
        await recorder.stopped()
        #expect(recorder.turns == 2)
    }

    @Test func stoppingCancelsTheWaitAndLetsTheScreenLock() async {
        let recorder = Recorder(moves: [true])
        let turner = recorder.turner(waitsForever: true)

        turner.toggle()
        #expect(turner.countdownStart != nil)
        await Task.yield()
        turner.stop()
        for _ in 0..<20 { await Task.yield() }

        #expect(recorder.turns == 0)
        #expect(!turner.state.isOn)
        #expect(turner.countdownStart == nil)
        #expect(recorder.awake == [true, false])
    }

    @Test func pausingHoldsThePageAndResumingTurnsAgain() async {
        let recorder = Recorder(moves: [true, false])
        let turner = recorder.turner(waitsForever: true)

        turner.toggle()
        turner.togglePause()
        #expect(turner.isPaused)
        #expect(turner.state.isOn)
        #expect(turner.countdownStart == nil)

        turner.togglePause()
        #expect(!turner.isPaused)
        #expect(turner.countdownStart != nil)
        turner.stop()
    }

    @Test func aPageChangeStartsTheWaitOver() async {
        let recorder = Recorder(moves: [])
        let turner = recorder.turner(waitsForever: true)

        turner.toggle()
        await until { recorder.waits.count == 1 }
        turner.restart()
        await until { recorder.waits.count == 2 }

        #expect(recorder.waits.count == 2)
        #expect(recorder.turns == 0)
        turner.stop()
    }

    @Test func aNewPaceStartsTheWaitOverAtThatPace() async {
        let recorder = Recorder(moves: [])
        let turner = recorder.turner(waitsForever: true)

        turner.toggle()
        await until { recorder.waits.count == 1 }
        turner.seconds = 10
        await until { recorder.waits.count == 2 }

        #expect(recorder.waits == [.seconds(AutoTurnPace.defaultSeconds), .seconds(10)])
        turner.stop()
    }

    @Test func theTextOptionsAndHighlightPopoversEachHoldTheWait() {
        let turner = Recorder(moves: []).turner(waitsForever: true)
        turner.toggle()

        turner.setHold(.textOptions, isActive: true)
        turner.setHold(.popover, isActive: true)
        turner.setHold(.textOptions, isActive: false)
        #expect(turner.countdownStart == nil)

        turner.setHold(.popover, isActive: false)
        #expect(turner.countdownStart != nil)
        turner.stop()
    }

    @Test func pausingWhenOffDoesNothing() {
        let turner = Recorder(moves: []).turner()

        turner.togglePause()

        #expect(!turner.isPaused)
    }

    @Test func stoppingWhenOffDoesNothing() {
        let recorder = Recorder(moves: [])
        let turner = recorder.turner()

        turner.stop()

        #expect(recorder.awake.isEmpty)
    }
}
