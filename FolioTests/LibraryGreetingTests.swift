import Foundation
import Testing

@testable import Folio

@MainActor
struct LibraryGreetingTests {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC") ?? .gmt
        return calendar
    }

    private func at(_ hour: Int, _ minute: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 11, day: 30, hour: hour, minute: minute)) ?? .now
    }

    @Test func greetsByTheTimeOfDay() {
        #expect(LibraryGreeting.text(for: at(4, 59), calendar: calendar) == "Good evening")
        #expect(LibraryGreeting.text(for: at(5), calendar: calendar) == "Good morning")
        #expect(LibraryGreeting.text(for: at(11, 59), calendar: calendar) == "Good morning")
        #expect(LibraryGreeting.text(for: at(12), calendar: calendar) == "Good afternoon")
        #expect(LibraryGreeting.text(for: at(18), calendar: calendar) == "Good evening")
    }

    @Test func theCountLineLeavesOutWhatIsZero() {
        #expect(LibraryGreeting.countLine(books: 1) == "1 book")
        #expect(LibraryGreeting.countLine(books: 12, reading: 2) == "12 books, 2 reading")
        #expect(LibraryGreeting.countLine(books: 12, reading: 2, streak: 4) == "12 books, 2 reading, 4 day streak")
        #expect(LibraryGreeting.countLine(books: 3, streak: 1) == "3 books, 1 day streak")
    }
}
