import Foundation
import SwiftData

enum ReadingStatus: String, Codable, CaseIterable {
    case unread
    case reading
    case finished
}

/// One EPUB in the library. Every property has a default so the store can sync through CloudKit later.
@Model
final class Book {
    var id = UUID()
    var title = ""
    /// The person typed the title, so a book data lookup never swaps it for the source's.
    var titleEdited = false
    var authors: [String] = []
    var language = ""
    var isbn = ""
    /// The Kindle ASIN, for books Fable lists only by it.
    var asin = ""
    /// The EPUB's name inside the app's Books folder.
    var fileName = ""
    /// Identifies the file's content, so importing the same book twice is caught.
    var contentHash = ""
    /// The cover's name inside the app's Covers folder, empty when the book has none.
    var coverFileName = ""
    /// The accent color picked from the cover as `0xRRGGBB`.
    var accentRGB: Int?
    var addedAt = Date()
    var lastOpenedAt: Date?
    var statusRaw = ReadingStatus.unread.rawValue
    /// 0 to 1.
    var progress = 0.0
    /// The reader's last position as a Readium locator, kept as JSON so the engine stays swappable.
    var lastLocatorJSON = ""

    var status: ReadingStatus {
        get { ReadingStatus(rawValue: statusRaw) ?? .unread }
        set { statusRaw = newValue.rawValue }
    }

    /// The authors as one line, a name listed twice by the EPUB shown once.
    var authorLine: String {
        var seen = Set<String>()
        return authors.filter { seen.insert($0).inserted }.joined(separator: ", ")
    }

    init(title: String, authors: [String] = [], isbn: String = "") {
        self.title = title
        self.authors = authors
        self.isbn = isbn
    }
}
