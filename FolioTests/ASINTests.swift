import Testing

@testable import Folio

@MainActor
struct ASINTests {
    @Test func aBareAsinIsKeptInCapitals() {
        #expect(ASIN.normalized(from: " b0f99gfwgm ") == "B0F99GFWGM")
    }

    @Test func anAsinIsFoundInAUrnAndInLinks() {
        #expect(ASIN.normalized(from: "urn:asin:B0F99GFWGM") == "B0F99GFWGM")
        #expect(ASIN.normalized(from: "https://www.amazon.com/dp/B0F99GFWGM/ref=x") == "B0F99GFWGM")
        #expect(ASIN.normalized(from: "https://fable.co/book/unbound-by-penelope-bloom-B0F99GFWGM") == "B0F99GFWGM")
    }

    @Test func isbnsAndOtherCodesAreNotAsins() {
        #expect(ASIN.normalized(from: "1649374046") == nil)
        #expect(ASIN.normalized(from: "B0F99GFWG") == nil)
        #expect(ASIN.normalized(from: "B0F99GFWGMX") == nil)
        #expect(ASIN.normalized(from: "urn:uuid:6d2f-B0F99GFWGM1") == nil)
        #expect(ASIN.normalized(from: nil) == nil)
    }
}
