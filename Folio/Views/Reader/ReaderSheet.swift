import Foundation

/// The sheets the reader can show, one at a time.
enum ReaderSheet: Identifiable {
    case contents
    case search
    case annotations
    case settings

    var id: Self { self }
}
