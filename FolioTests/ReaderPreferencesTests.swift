import ReadiumNavigator
import Testing

@testable import Folio

@MainActor
struct ReaderPreferencesTests {
    @Test func eachThemeMapsToItsReadiumTheme() {
        #expect(ReaderPreferences.make(from: ReaderSettings(theme: .paper)).theme == .light)
        #expect(ReaderPreferences.make(from: ReaderSettings(theme: .sepia)).theme == .sepia)
        #expect(ReaderPreferences.make(from: ReaderSettings(theme: .night)).theme == .dark)
    }

    @Test func aSingleLayoutNeverShowsASpread() {
        let preferences = ReaderPreferences.make(from: ReaderSettings(layout: .single))
        #expect(preferences.spread == .never)
        #expect(preferences.columnCount == .one)
    }

    @Test func theAutoLayoutLetsReadiumPickTheSpread() {
        let preferences = ReaderPreferences.make(from: ReaderSettings(layout: .auto))
        #expect(preferences.spread == nil)
        #expect(preferences.columnCount == .auto)
    }

    @Test func theSizeIsClampedAndSnappedToAStep() {
        #expect(ReaderSettings.clamped(5) == 2.0)
        #expect(ReaderSettings.clamped(0.1) == 0.8)
        #expect(abs(ReaderSettings.clamped(1.04) - 1.0) < 0.0001)
        #expect(ReaderPreferences.make(from: ReaderSettings(fontSize: 1.5)).fontSize == 1.5)
    }

    @Test func aSizeStepIsOffOnlyAtItsLimit() {
        #expect(ReaderSettings.canStep(1.0, by: ReaderSettings.fontSizeStep))
        #expect(ReaderSettings.canStep(1.0, by: -ReaderSettings.fontSizeStep))
        #expect(!ReaderSettings.canStep(2.0, by: ReaderSettings.fontSizeStep))
        #expect(!ReaderSettings.canStep(0.8, by: -ReaderSettings.fontSizeStep))
    }

    @Test func aForwardTurnThatCannotMoveNearTheEndMeansTheBookEnded() {
        #expect(ReaderController.isEnd(moved: false, forward: true, progress: 0.99))
        #expect(!ReaderController.isEnd(moved: true, forward: true, progress: 0.99))
        #expect(!ReaderController.isEnd(moved: false, forward: true, progress: 0.4))
        #expect(!ReaderController.isEnd(moved: false, forward: false, progress: 0.99))
    }

    @Test func ratingsAreWrittenOutInWords() {
        #expect(StarRating.description(for: 0) == "Not rated")
        #expect(StarRating.description(for: 3) == "3 of 5 stars")
        #expect(StarRating.description(for: 3.5) == "3.5 of 5 stars")
        #expect(StarRating.symbol(star: 4, rating: 3.5) == "star.leadinghalf.filled")
        #expect(StarRating.symbol(star: 3, rating: 3.5) == "star.fill")
        #expect(StarRating.symbol(star: 5, rating: 3.5) == "star")
    }
}
