import Testing

@testable import Folio

@MainActor
struct AutoTurnStateTests {
    @Test func offNeverTicks() {
        var state = AutoTurnState()
        #expect(!state.isTicking)
        state.set(.sheet, isActive: false)
        #expect(!state.isTicking)
    }

    @Test func onWithNothingHoldingTicks() {
        var state = AutoTurnState()
        state.turnOn()
        #expect(state.isTicking)
    }

    @Test func everyHoldMustCloseBeforeItTicksAgain() {
        var state = AutoTurnState()
        state.turnOn()
        state.set(.sheet, isActive: true)
        state.set(.popover, isActive: true)
        #expect(!state.isTicking)
        state.set(.sheet, isActive: false)
        #expect(!state.isTicking)
        state.set(.popover, isActive: false)
        #expect(state.isTicking)
    }

    @Test func turningOffForgetsThePersonsPauseButNotTheSheet() {
        var state = AutoTurnState()
        state.turnOn()
        state.set(.paused, isActive: true)
        state.set(.sheet, isActive: true)
        state.turnOff()
        #expect(state.holds == [.sheet])
    }

    @Test func turningOnDuringAHoldWaitsForIt() {
        var state = AutoTurnState()
        state.set(.sheet, isActive: true)
        state.turnOn()
        #expect(state.isOn)
        #expect(!state.isTicking)
    }
}
