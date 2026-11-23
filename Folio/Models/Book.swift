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
    var authors: [String] = []
    var language = ""
    var isbn = ""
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
