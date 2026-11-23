import AppIntents

struct FolioShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: ContinueReadingIntent(),
            phrases: [
                "Continue reading in \(.applicationName)",
                "Continue reading \(\.$book) in \(.applicationName)",
                "Open my book in \(.applicationName)",
            ],
            shortTitle: "Continue Reading",
            systemImageName: "book"
        )
        AppShortcut(
            intent: MarkBookFinishedIntent(),
            phrases: [
                "Mark \(\.$book) as finished in \(.applicationName)",
                "I finished \(\.$book) in \(.applicationName)",
                "Mark my book as finished in \(.applicationName)",
            ],
            shortTitle: "Mark as Finished",
            systemImageName: "checkmark.circle"
        )
    }
}
