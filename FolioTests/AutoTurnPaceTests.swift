import Testing

@testable import Folio

@MainActor
struct AutoTurnPaceTests {
    @Test func thePaceIsClampedAndSnappedToAStep() {
        #expect(AutoTurnPace.clamped(3) == 10)
        #expect(AutoTurnPace.clamped(1000) == 300)
        #expect(AutoTurnPace.clamped(47) == 45)
        #expect(AutoTurnPace.clamped(48) == 50)
    }

    @Test func aStepTurnsOffAtEachLimit() {
        #expect(!AutoTurnPace.canStep(10, by: -AutoTurnPace.step))
        #expect(AutoTurnPace.canStep(10, by: AutoTurnPace.step))
        #expect(!AutoTurnPace.canStep(300, by: AutoTurnPace.step))
        #expect(AutoTurnPace.canStep(300, by: -AutoTurnPace.step))
    }

    @Test func labelsUseMinutesFromOneMinute() {
        #expect(AutoTurnPace.label(10) == "10 s")
        #expect(AutoTurnPace.label(45) == "45 s")
        #expect(AutoTurnPace.label(60) == "1 min")
        #expect(AutoTurnPace.label(90) == "1 min 30 s")
        #expect(AutoTurnPace.label(300) == "5 min")
    }

    @Test func spokenLabelsSayTheUnitsInFull() {
        #expect(AutoTurnPace.spokenLabel(45) == "45 seconds")
        #expect(AutoTurnPace.spokenLabel(60) == "1 minute")
        #expect(AutoTurnPace.spokenLabel(65) == "1 minute 5 seconds")
        #expect(AutoTurnPace.spokenLabel(120) == "2 minutes")
    }

    @Test func theMenuAddsAPaceThatIsNotAPreset() {
        #expect(AutoTurnPace.menuChoices(including: 45) == AutoTurnPace.presets)
        #expect(AutoTurnPace.menuChoices(including: 50) == [20, 30, 45, 50, 60, 90])
        #expect(AutoTurnPace.menuChoices(including: 300).last == 300)
    }

    @Test func theSpokenStatusSaysPausedOrThePace() {
        #expect(AutoTurnPace.spokenStatus(45, isPaused: false) == "Every 45 seconds")
        #expect(AutoTurnPace.spokenStatus(45, isPaused: true) == "Paused")
    }

    @Test func everyPresetIsAValidPace() {
        for preset in AutoTurnPace.presets { #expect(AutoTurnPace.clamped(preset) == preset) }
        #expect(AutoTurnPace.clamped(AutoTurnPace.defaultSeconds) == AutoTurnPace.defaultSeconds)
    }
}
