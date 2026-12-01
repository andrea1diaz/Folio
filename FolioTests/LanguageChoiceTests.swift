import Foundation
import Testing

@testable import Folio

@MainActor
struct LanguageChoiceTests {
    private let english = Locale(identifier: "en")

    @Test func languagesAreNamedAndSortedByName() {
        let choices = LanguageChoice.all(keeping: "", locale: english)

        #expect(choices.first { $0.code == "es" }?.name == "Spanish")
        #expect(choices.map(\.name) == choices.map(\.name).sorted { $0.localizedStandardCompare($1) == .orderedAscending })
    }

    @Test func aRegionalCodeFromTheEpubIsKept() {
        let choices = LanguageChoice.all(keeping: "en-US", locale: english)

        #expect(choices.contains { $0.code == "en-US" })
        #expect(choices.filter { $0.code == "en" }.count == 1)
    }
}
