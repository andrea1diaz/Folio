import Foundation
import SwiftData
import Testing

@testable import Folio

@MainActor
struct LibraryFactsTests {
    private let container: ModelContainer

    init() throws {
        container = try AppModelContainer.make(inMemory: true)
    }

    private func finished(_ bookID: UUID, daysAgo: Int, stars: Double) -> ReadingSession {
        let date = Calendar.current.date(byAdding: .day, value: -daysAgo, to: .now) ?? .now
        return ReadingSession(bookID: bookID, startedAt: date.addingTimeInterval(-86_400), finishedAt: date, stars: stars)
    }

    @Test func theLatestFinishedReadThroughDecidesTheRating() {
        let context = container.mainContext
        let id = UUID()
        context.insert(finished(id, daysAgo: 30, stars: 5))
        context.insert(finished(id, daysAgo: 2, stars: 3.5))

        #expect(LibraryFacts.load(context: context).ratings[id] == 3.5)
    }

    @Test func aLaterUnratedReadThroughMeansNoRating() {
        let context = container.mainContext
        let id = UUID()
        context.insert(finished(id, daysAgo: 30, stars: 5))
        context.insert(finished(id, daysAgo: 2, stars: 0))

        #expect(LibraryFacts.load(context: context).ratings[id] == nil)
    }

    @Test func aReadThroughStillGoingIsIgnored() {
        let context = container.mainContext
        let id = UUID()
        context.insert(ReadingSession(bookID: id, startedAt: .now))

        #expect(LibraryFacts.load(context: context).ratings.isEmpty)
    }

    private func snapshot(_ bookID: UUID, source: BookDataSource, tags: [String], warnings: [String], found: Bool = true) -> BookDataSnapshot {
        var data: FetchedBookData?
        if found {
            var fetched = FetchedBookData(sourceURL: "https://example.com")
            fetched.tags = tags
            fetched.warnings = warnings.map { ContentWarning(name: $0, count: 1) }
            data = fetched
        }
        return BookDataSnapshot(bookID: bookID, source: source, data: data)
    }

    @Test func tagsAndWarningsMergeAcrossSourcesInLowercase() {
        let context = container.mainContext
        let id = UUID()
        context.insert(snapshot(id, source: .fable, tags: ["Fantasy", "Romance"], warnings: ["Death"]))
        context.insert(snapshot(id, source: .openLibrary, tags: ["fantasy", "Dragons"], warnings: []))

        let traits = LibraryFacts.load(context: context).traits[id]

        #expect(traits?.tags == ["fantasy", "romance", "dragons"])
        #expect(traits?.warnings == ["death"])
    }

    @Test func aSourceThatFoundNothingAddsNoTraits() {
        let context = container.mainContext
        let id = UUID()
        context.insert(snapshot(id, source: .hardcover, tags: [], warnings: [], found: false))

        #expect(LibraryFacts.load(context: context).traits[id] == nil)
    }

    @Test func menuOptionsAreTheMostCommonFirst() {
        let context = container.mainContext
        for _ in 0..<2 { context.insert(snapshot(UUID(), source: .fable, tags: ["romance", "fantasy"], warnings: [])) }
        context.insert(snapshot(UUID(), source: .fable, tags: ["fantasy"], warnings: []))

        #expect(LibraryFacts.load(context: context).tagOptions == ["fantasy", "romance"])
    }
}
