import Foundation
import OSLog
import SwiftData

extension ModelContext {
    /// Saves, logging a failure instead of dropping it the way `try? save()` does.
    func saveOrLog(file: String = #fileID, line: Int = #line) {
        do {
            try save()
        } catch {
            AppLog.data.error("Save failed at \(file, privacy: .public):\(line): \(error.localizedDescription, privacy: .public)")
        }
    }
}
