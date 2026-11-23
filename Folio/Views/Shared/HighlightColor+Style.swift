import SwiftUI

extension HighlightColor {
    var color: Color {
        switch self {
        case .violet: .highlightViolet
        case .blue: .highlightBlue
        case .green: .highlightGreen
        case .pink: .highlightPink
        }
    }
}
