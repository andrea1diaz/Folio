import SwiftData
import SwiftUI

@main
struct FolioApp: App {
    @AppStorage(AppearanceSetting.storageKey) private var appearance = AppearanceSetting.light

    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(appearance.colorScheme)
        }
        .modelContainer(AppModelContainer.shared)
        .commands { ReaderCommands() }
    }
}
