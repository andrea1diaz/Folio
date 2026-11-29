import Foundation

/// Reading time and pace as words, short on screen and in full for VoiceOver.
nonisolated enum ReadingDurationText {
    /// "3 hr, 20 min".
    static func short(_ seconds: Int, locale: Locale = .autoupdatingCurrent) -> String {
        format(seconds, width: .abbreviated, locale: locale)
    }

    /// "3 hours, 20 minutes".
    static func spoken(_ seconds: Int, locale: Locale = .autoupdatingCurrent) -> String {
        format(seconds, width: .wide, locale: locale)
    }

    /// "38 pages an hour".
    static func pace(_ pagesPerHour: Double) -> String {
        "\(Int(pagesPerHour.rounded())) pages an hour"
    }

    /// "1 min, 35 sec a page".
    static func perPage(_ pagesPerHour: Double, locale: Locale = .autoupdatingCurrent) -> String {
        let seconds = Int((3600 / pagesPerHour).rounded())
        return Duration.seconds(seconds).formatted(.units(allowed: [.minutes, .seconds], width: .abbreviated).locale(locale)) + " a page"
    }

    private static func format(_ seconds: Int, width: Duration.UnitsFormatStyle.UnitWidth, locale: Locale) -> String {
        // Rounded to the minute, so a few seconds never read as "0 min".
        let minutes = seconds < 60 && seconds > 0 ? 1 : Int((Double(seconds) / 60).rounded())
        return Duration.seconds(minutes * 60).formatted(.units(allowed: [.hours, .minutes], width: width).locale(locale))
    }
}
