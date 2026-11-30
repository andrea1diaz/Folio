import Foundation

extension String {
    /// "fast-paced" as "Fast-paced": the first letter up, the rest left as it is.
    nonisolated var sentenceCased: String {
        prefix(1).uppercased() + dropFirst()
    }
}
