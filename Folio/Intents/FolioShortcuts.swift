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
        AppShortcut(
            intent: TimeLeftIntent(),
            phrases: [
                "How much is left in my book in \(.applicationName)",
                "How long is left in \(\.$book) in \(.applicationName)",
                "Time left in \(\.$book) in \(.applicationName)",
            ],
            shortTitle: "Time Left",
            systemImageName: "hourglass"
        )
        AppShortcut(
            intent: BooksFinishedIntent(),
            phrases: [
                "How many books have I finished in \(.applicationName)",
                "Books finished this year in \(.applicationName)",
                "How is my reading goal in \(.applicationName)",
            ],
            shortTitle: "Books Finished",
            systemImageName: "books.vertical"
        )
    }
}
