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
}
