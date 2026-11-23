import Testing

@testable import Folio

@MainActor
struct ISBNTests {
    @Test func anIsbn13InAUrnIsFound() {
        #expect(ISBN.normalized(from: "urn:isbn:978-1-66595-490-7") == "9781665954907")
    }

    @Test func aBareIsbn13IsKept() {
        #expect(ISBN.normalized(from: "9781649374042") == "9781649374042")
    }

    @Test func anIsbn10BecomesAnIsbn13() {
        #expect(ISBN.normalized(from: "0-306-40615-2") == "9780306406157")
    }

    @Test func aWrongCheckDigitIsRejected() {
        #expect(ISBN.normalized(from: "9781665954908") == nil)
    }

    @Test func anIsbn10WithAWrongCheckDigitIsRejected() {
        #expect(ISBN.normalized(from: "0306406153") == nil)
    }

    @Test func anIsbn10EndingInXIsAccepted() {
        #expect(ISBN.normalized(from: "080442957X") == "9780804429573")
    }

    @Test func identifiersWithoutAnIsbnGiveNil() {
        #expect(ISBN.normalized(from: "urn:uuid:123e4567-e89b-12d3-a456-426614174000") == nil)
        #expect(ISBN.normalized(from: nil) == nil)
    }
}
