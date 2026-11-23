import OSLog
import ReadiumNavigator
import ReadiumShared
import SwiftUI

/// Readium's EPUB navigator inside SwiftUI. Readium types stay in this file and `Services/Reading`.
struct EPUBNavigatorView: UIViewControllerRepresentable {
    let publication: Publication
    let initialLocatorJSON: String
    let onLocationChange: (String?, Double) -> Void
    let onFailure: () -> Void
    let onTap: () -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(onLocationChange: onLocationChange, onTap: onTap)
    }

    func makeUIViewController(context: Context) -> UIViewController {
        let initial = initialLocatorJSON.isEmpty ? nil : try? Locator(jsonString: initialLocatorJSON)
        do {
            let navigator = try EPUBNavigatorViewController(
                publication: publication, initialLocation: initial,
                config: .init(preferences: EPUBPreferences(theme: .sepia)))
            navigator.delegate = context.coordinator
            context.coordinator.navigator = navigator
            return navigator
        } catch {
            AppLog.files.error("Navigator failed: \(error.localizedDescription, privacy: .public)")
            Task { onFailure() }
            return UIViewController()
        }
    }

    func updateUIViewController(_ controller: UIViewController, context: Context) {
        context.coordinator.onLocationChange = onLocationChange
        context.coordinator.onTap = onTap
    }

    final class Coordinator: NSObject, EPUBNavigatorDelegate {
        var onLocationChange: (String?, Double) -> Void
        var onTap: () -> Void
        weak var navigator: EPUBNavigatorViewController?

        init(onLocationChange: @escaping (String?, Double) -> Void, onTap: @escaping () -> Void) {
            self.onLocationChange = onLocationChange
            self.onTap = onTap
        }

        func navigator(_ navigator: Navigator, locationDidChange locator: Locator) {
            onLocationChange(try? locator.jsonString(), locator.locations.totalProgression ?? 0)
        }

        func navigator(_ navigator: VisualNavigator, didTapAt point: CGPoint) {
            let width = navigator.view.bounds.width
            guard width > 0, let epub = self.navigator else { return }
            let isRightToLeft = epub.presentation.readingProgression == .rtl
            switch point.x / width {
            case ..<0.25: turn(epub, forward: isRightToLeft)
            case 0.75...: turn(epub, forward: !isRightToLeft)
            default: onTap()
            }
        }

        private func turn(_ navigator: EPUBNavigatorViewController, forward: Bool) {
            Task {
                if forward {
                    _ = await navigator.goForward(options: NavigatorGoOptions())
                } else {
                    _ = await navigator.goBackward(options: NavigatorGoOptions())
                }
            }
        }

        func navigator(_ navigator: Navigator, presentError error: NavigatorError) {
            AppLog.files.error("Reader error: \(String(describing: error), privacy: .public)")
        }
    }
}
