import Observation
import ReadiumNavigator
import ReadiumShared

/// What the reader's sheets and keys ask of the navigator. The navigator is held weakly, so closing the reader releases it.
@Observable
final class ReaderController {
    @ObservationIgnored weak var navigator: EPUBNavigatorViewController?
    /// The chapter file being read, for marking it in the contents.
    var currentHref: String?

    /// Turns toward the side of the screen the person pressed, whichever way the book reads.
    func turn(toRight: Bool) {
        turn(forward: Self.isForward(toRight: toRight, isRightToLeft: navigator?.presentation.readingProgression == .rtl))
    }

    static func isForward(toRight: Bool, isRightToLeft: Bool) -> Bool {
        toRight != isRightToLeft
    }

    func turn(forward: Bool) {
        guard let navigator else { return }
        Task {
            if forward {
                _ = await navigator.goForward(options: NavigatorGoOptions())
            } else {
                _ = await navigator.goBackward(options: NavigatorGoOptions())
            }
        }
    }

    func go(toLocatorJSON json: String) {
        guard let navigator, let locator = LocatorJSON.decode(json) else { return }
        Task { _ = await navigator.go(to: locator, options: NavigatorGoOptions()) }
    }
}
