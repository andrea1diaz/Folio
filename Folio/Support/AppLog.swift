import OSLog

/// Where the app logs, one category per area, readable in Console.app (filter by subsystem).
/// Never log book text, highlights, notes or comments: only counts, ids and errors.
enum AppLog {
    nonisolated private static let subsystem = Bundle.main.bundleIdentifier ?? "Folio"

    /// Saves, fetches and launch migrations.
    nonisolated static let data = Logger(subsystem: subsystem, category: "data")
    /// EPUB import, reading and exports.
    nonisolated static let files = Logger(subsystem: subsystem, category: "files")
    /// Book data lookups. Never log titles or the token, only the error.
    nonisolated static let network = Logger(subsystem: subsystem, category: "network")
    /// Intervals for slow work (import, parsing), shown in Instruments' Points of Interest.
    nonisolated static let signposter = OSSignposter(subsystem: subsystem, category: .pointsOfInterest)
}
