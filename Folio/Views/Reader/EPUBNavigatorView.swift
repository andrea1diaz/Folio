import OSLog
import ReadiumNavigator
import ReadiumShared
import SwiftUI
import WebKit

/// Readium's EPUB navigator inside SwiftUI. Readium types stay in this file and `Services/Reading`.
struct EPUBNavigatorView: UIViewControllerRepresentable {
    let publication: Publication
    let initialLocatorJSON: String
    let settings: ReaderSettings
    let controller: ReaderController
    let onLocationChange: (String?, Double, Int?) -> Void
    let onFailure: () -> Void
    let onTap: () -> Void
    let onSelection: (SelectionSnapshot) -> Void
    let onHighlightTapped: (UUID, CGRect?) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(
            controller: controller, settings: settings, onLocationChange: onLocationChange, onTap: onTap,
            onSelection: onSelection, onHighlightTapped: onHighlightTapped)
    }

    func makeUIViewController(context: Context) -> UIViewController {
        let initial = initialLocatorJSON.isEmpty ? nil : LocatorJSON.decode(initialLocatorJSON)
        do {
            let navigator = try EPUBNavigatorViewController(
                publication: publication, initialLocation: initial,
                config: .init(preferences: ReaderPreferences.make(from: settings)))
            navigator.delegate = context.coordinator
            controller.navigator = navigator
            navigator.observeDecorationInteractions(inGroup: HighlightDecorations.group) { [weak coordinator = context.coordinator] event in
                guard let id = UUID(uuidString: event.decoration.id) else { return }
                coordinator?.onHighlightTapped(id, event.rect)
            }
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
        context.coordinator.onSelection = onSelection
        context.coordinator.onHighlightTapped = onHighlightTapped
        if context.coordinator.settings != settings {
            context.coordinator.settings = settings
            controller.navigator?.submitPreferences(ReaderPreferences.make(from: settings))
        }
    }

    final class Coordinator: NSObject, EPUBNavigatorDelegate {
        var onLocationChange: (String?, Double, Int?) -> Void
        var onTap: () -> Void
        var onSelection: (SelectionSnapshot) -> Void
        var onHighlightTapped: (UUID, CGRect?) -> Void
        var settings: ReaderSettings
        let controller: ReaderController
        private var largestSafeInsets = UIEdgeInsets.zero
        private var insetsWindowSize = CGSize.zero

        init(
            controller: ReaderController, settings: ReaderSettings,
            onLocationChange: @escaping (String?, Double, Int?) -> Void, onTap: @escaping () -> Void,
            onSelection: @escaping (SelectionSnapshot) -> Void, onHighlightTapped: @escaping (UUID, CGRect?) -> Void
        ) {
            self.controller = controller
            self.settings = settings
            self.onLocationChange = onLocationChange
            self.onTap = onTap
            self.onSelection = onSelection
            self.onHighlightTapped = onHighlightTapped
        }

        func navigator(_ navigator: Navigator, locationDidChange locator: Locator) {
            let json = LocatorJSON.encode(locator)
            let position = locator.locations.totalProgression ?? 0
            controller.currentLocation = json.map {
                ReaderLocation(locatorJSON: $0, href: locator.href.string, title: locator.title, position: position)
            }
            onLocationChange(json, position, locator.locations.position)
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

        /// Keeps the text clear of the title bar and the buttons, which sit over the page. Hiding the
        /// controls also hides the status bar, which shrinks the safe area, so the largest insets seen
        /// at this window size are kept and the text never reflows when the controls toggle.
        func navigatorContentInset(_ navigator: VisualNavigator) -> UIEdgeInsets? {
            let safe = navigator.view.window?.safeAreaInsets ?? .zero
            if navigator.view.bounds.size != insetsWindowSize {
                insetsWindowSize = navigator.view.bounds.size
                largestSafeInsets = .zero
            }
            largestSafeInsets.top = max(largestSafeInsets.top, safe.top)
            largestSafeInsets.bottom = max(largestSafeInsets.bottom, safe.bottom)
            return UIEdgeInsets(
                top: largestSafeInsets.top + ReaderChrome.topInset, left: 0, bottom: largestSafeInsets.bottom + ReaderChrome.bottomInset,
                right: 0)
        }

        /// Readium CSS caps the line length in rem, which grows with the text size, and centers the text in what's left, so
        /// the side margins changed with every size step. Lifting the cap leaves only Readium's page gutter, in pixels.
        func navigator(_ navigator: EPUBNavigatorViewController, setupUserScripts userContentController: WKUserContentController) {
            userContentController.addUserScript(
                WKUserScript(
                    source: "document.documentElement.style.setProperty('--RS__maxLineLength', 'none', 'important');",
                    injectionTime: .atDocumentEnd, forMainFrameOnly: true))
        }

        /// The selection gets our own popover, so the system menu stays hidden.
        func navigator(_ navigator: SelectableNavigator, shouldShowMenuForSelection selection: Selection) -> Bool {
            if let snapshot = SelectionSnapshot(selection) { onSelection(snapshot) }
            return false
        }

        func navigator(_ navigator: Navigator, presentError error: NavigatorError) {
            AppLog.files.error("Reader error: \(String(describing: error), privacy: .public)")
        }
    }
}
