import Foundation
import OSLog
import ReadiumShared

/// Locators travel as JSON. A failure is logged with its error only, never the locator, and reads as nil.
enum LocatorJSON {
    nonisolated static func encode(_ locator: Locator) -> String? {
        do {
            return try locator.jsonString()
        } catch {
            AppLog.files.error("Locator encode failed: \(error.localizedDescription, privacy: .public)")
            return nil
        }
    }

    nonisolated static func decode(_ json: String) -> Locator? {
        do {
            return try Locator(jsonString: json)
        } catch {
            AppLog.files.error("Locator decode failed: \(error.localizedDescription, privacy: .public)")
            return nil
        }
    }
}
