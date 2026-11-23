import SwiftUI

/// Folio is light by default, like its design. The setting stays so dark or the system's choice can be offered later.
enum AppearanceSetting: String, CaseIterable {
    case light
    case dark
    case system

    static let storageKey = "appearance"

    var title: String {
        switch self {
        case .light: "Light"
        case .dark: "Dark"
        case .system: "System"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .light: .light
        case .dark: .dark
        case .system: nil
        }
    }
}
