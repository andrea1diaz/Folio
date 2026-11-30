import Testing

@testable import Folio

@MainActor
struct BookDataAgreementTests {
    @Test func onlyWhatTwoSourcesShareIsKept() {
        let shared = BookDataAgreement.shared([["Fantasy", "Romance", "Dark"], ["fantasy", "Dragons"], ["Dark", "Fantasy"]])

        #expect(shared == ["Fantasy", "Dark"])
    }

    @Test func oneSourceRepeatingItselfIsNotAgreement() {
        #expect(BookDataAgreement.shared([["Dark", "dark"], ["Tense"]]).isEmpty)
        #expect(BookDataAgreement.shared([]).isEmpty)
    }

    @Test func theListIsCut() {
        let values = (1...10).map { "tag\($0)" }

        #expect(BookDataAgreement.shared([values, values], limit: 3) == ["tag1", "tag2", "tag3"])
    }
}
