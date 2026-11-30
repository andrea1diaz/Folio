import Foundation

/// The top of the library: a greeting for the time of day and a line counting the books and the streak.
nonisolated enum LibraryGreeting {
    static func text(for date: Date, calendar: Calendar = .current) -> String {
        switch calendar.component(.hour, from: date) {
        case 5..<12: "Good morning"
        case 12..<18: "Good afternoon"
        default: "Good evening"
        }
    }

    /// "12 books, 2 reading, 4 day streak", leaving out what is zero.
    static func countLine(books: Int, reading: Int = 0, streak: Int = 0) -> String {
        var parts = ["\(books) \(books == 1 ? "book" : "books")"]
        if reading > 0 { parts.append("\(reading) reading") }
        if streak > 0 { parts.append("\(streak) day streak") }
        return parts.joined(separator: ", ")
    }
}
