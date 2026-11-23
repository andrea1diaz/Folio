import Testing

@testable import Folio

struct BookMatcherTests {
    @Test func seriesSubtitleCaseAndAccentsAreIgnored() {
        #expect(BookMatcher.titlesMatch("Fourth Wing", "Fourth Wing (The Empyrean, #1)"))
        #expect(BookMatcher.titlesMatch("The Cruel Prince", "cruel prince"))
        #expect(BookMatcher.titlesMatch("Dune: Deluxe Edition", "Dune"))
        #expect(BookMatcher.titlesMatch("Café Society", "Cafe Society"))
    }

    @Test func differentTitlesDoNotMatch() {
        #expect(!BookMatcher.titlesMatch("Fourth Wing", "Garbhsanskar"))
        #expect(!BookMatcher.titlesMatch("Fourth Wing", "Iron Flame"))
    }

    @Test func authorsMatchByNameOrLastNameAndUnknownNeverRulesOut() {
        #expect(BookMatcher.authorsOverlap(["Rebecca Yarros"], ["Yarros, Rebecca", "Rebecca Yarros"]))
        #expect(BookMatcher.authorsOverlap(["R. Yarros"], ["Rebecca Yarros"]))
        #expect(BookMatcher.authorsOverlap([], ["Anyone"]))
        #expect(!BookMatcher.authorsOverlap(["Jane Smith"], ["John Smith"]))
        #expect(!BookMatcher.authorsOverlap(["Holly Black"], ["Sarah Maas"]))
    }

    @Test func bestMatchPrefersTheExactTitleOverASubtitleEdition() {
        let candidates = [
            BookMatcher.Candidate(title: "Fourth Wing: The Graphic Novel", authors: ["Rebecca Yarros"], isbn: "1"),
            BookMatcher.Candidate(title: "Fourth Wing", authors: ["Rebecca Yarros"], isbn: "2"),
        ]
        #expect(BookMatcher.bestMatch(title: "Fourth Wing", authors: ["Rebecca Yarros"], in: candidates)?.isbn == "2")
    }

    @Test func bestMatchSkipsOtherBooksAndAuthors() {
        let candidates = [
            BookMatcher.Candidate(title: "Fourth Wing", authors: ["Someone Else"], isbn: "1"),
            BookMatcher.Candidate(title: "Iron Flame", authors: ["Rebecca Yarros"], isbn: "2"),
            BookMatcher.Candidate(title: "Fourth Wing", authors: ["Rebecca Yarros"], isbn: "3"),
        ]
        #expect(BookMatcher.bestMatch(title: "Fourth Wing", authors: ["Rebecca Yarros"], in: candidates)?.isbn == "3")
        #expect(BookMatcher.bestMatch(title: "Unknown", authors: [], in: candidates) == nil)
    }
}
