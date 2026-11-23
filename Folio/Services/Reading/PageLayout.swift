import Foundation

enum PageLayout: String, CaseIterable {
    case auto
    case single

    var title: String {
        switch self {
        case .auto: "Two pages when wide"
        case .single: "One page"
        }
    }
}
