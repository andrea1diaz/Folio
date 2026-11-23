import Foundation
import Observation

/// Carries a book an intent wants opened to the library, which may not exist yet when the app is launched by Siri.
@MainActor
@Observable
final class AppRouter {
    static let shared = AppRouter()

    var bookToOpen: UUID?
}
