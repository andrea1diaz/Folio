import OSLog
import ReadiumNavigator
import ReadiumShared
import SwiftUI

/// Readium's EPUB navigator inside SwiftUI. Readium types stay in this file and `Services/Reading`.
struct EPUBNavigatorView: UIViewControllerRepresentable {
    let publication: Publication
    let initialLocatorJSON: String
    let settings: ReaderSettings
    let controller: ReaderController
    let onLocationChange: (String?, Double) -> Void
    let onFailure: () -> Void
    let onTap: () -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(controller: controller, settings: settings, onLocationChange: onLocationChange, onTap: onTap)
    }

    func makeUIViewController(context: Context) -> UIViewController {
        let initial = initialLocatorJSON.isEmpty ? nil : LocatorJSON.decode(initialLocatorJSON)
        do {
            let navigator = try EPUBNavigatorViewController(
                publication: publication, initialLocation: initial,
                config: .init(preferences: ReaderPreferences.make(from: settings)))
            navigator.delegate = context.coordinator
            controller.navigator = navigator
            return navigator
        } catch {
            AppLog.files.error("Navigator failed: \(error.localizedDescription, privacy: .public)")
            Task { onFailure() }
            return UIViewController()
        }
    }

    func updateUIViewController(_ viewController: UIViewController, context: Context) {
        context.coordinator.onLocationChange = onLocationChange
        context.coordinator.onTap = onTap
        if context.coordinator.settings != settings {
            context.coordinator.settings = settings
            controller.navigator?.submitPreferences(ReaderPreferences.make(from: settings))
        }
    }

    final class Coordinator: NSObject, EPUBNavigatorDelegate {
        var onLocationChange: (String?, Double) -> Void
        var onTap: () -> Void
        var settings: ReaderSettings
        let controller: ReaderController

        init(
            controller: ReaderController, settings: ReaderSettings,
            onLocationChange: @escaping (String?, Double) -> Void, onTap: @escaping () -> Void
        ) {
            self.controller = controller
            self.settings = settings
            self.onLocationChange = onLocationChange
            self.onTap = onTap
        }

        func navigator(_ navigator: Navigator, locationDidChange locator: Locator) {
            controller.currentHref = locator.href.string
            onLocationChange(LocatorJSON.encode(locator), locator.locations.totalProgression ?? 0)
        }

        func navigator(_ navigator: VisualNavigator, didTapAt point: CGPoint) {
            let width = navigator.view.bounds.width
            guard width > 0 else { return }
            switch point.x / width {
            case ..<0.25: controller.turn(toRight: false)
            case 0.75...: controller.turn(toRight: true)
            default: onTap()
            }
        }

        func navigator(_ navigator: Navigator, presentError error: NavigatorError) {
            AppLog.files.error("Reader error: \(String(describing: error), privacy: .public)")
        }
    }
}
