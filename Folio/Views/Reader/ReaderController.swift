import Observation
import ReadiumNavigator
import ReadiumShared

/// What the reader's sheets and keys ask of the navigator. The navigator is held weakly, so closing the reader releases it.
@Observable
final class ReaderController {
    @ObservationIgnored weak var navigator: EPUBNavigatorViewController? {
        didSet { navigator?.apply(decorations: decorations, in: HighlightDecorations.group) }
    }
    @ObservationIgnored private var decorations: [Decoration] = []
    var currentLocation: ReaderLocation?
    /// Called when a page turn forward can't move because the book has ended.
    @ObservationIgnored var onReachedEnd: () -> Void = {}

    /// The chapter file being read, for marking it in the contents.
    var currentHref: String? { currentLocation?.href }

    /// Turns toward the side of the screen the person pressed, whichever way the book reads.
    func turn(toRight: Bool) {
        turn(forward: Self.isForward(toRight: toRight, isRightToLeft: navigator?.presentation.readingProgression == .rtl))
    }

    static func isForward(toRight: Bool, isRightToLeft: Bool) -> Bool {
        toRight != isRightToLeft
    }

    /// A forward turn that can't move near the end of the book means the last page was reached.
    static func isEnd(moved: Bool, forward: Bool, progress: Double) -> Bool {
        forward && !moved && progress > 0.9
    }

    func turn(forward: Bool) {
        Task { await turnPage(forward: forward) }
    }

    /// Turns one page and says whether it moved, so auto-turn can stop at the end.
    @discardableResult func turnPage(forward: Bool) async -> Bool {
        guard let navigator else { return false }
        let moved =
            if forward {
                await navigator.goForward(options: NavigatorGoOptions())
            } else {
                await navigator.goBackward(options: NavigatorGoOptions())
            }
        if Self.isEnd(moved: moved, forward: forward, progress: currentLocation?.position ?? 0) { onReachedEnd() }
        return moved
    }

    /// Draws the highlights now, or as soon as the navigator exists.
    func showHighlights(_ highlights: [Highlight]) {
        decorations = HighlightDecorations.make(from: highlights)
        navigator?.apply(decorations: decorations, in: HighlightDecorations.group)
    }

    var currentSelection: SelectionSnapshot? {
        navigator?.currentSelection.flatMap(SelectionSnapshot.init)
    }

    func clearSelection() {
        navigator?.clearSelection()
    }

    func go(toLocatorJSON json: String) {
        guard let navigator, let locator = LocatorJSON.decode(json) else { return }
        Task { _ = await navigator.go(to: locator, options: NavigatorGoOptions()) }
    }

    /// Goes to a place 0 to 1 through the book, for the progress scrubber.
    func go(toProgression progression: Double) {
        guard let navigator else { return }
        Task {
            guard let json = await BookPlace.locatorJSON(atProgression: progression, in: navigator.publication) else { return }
            go(toLocatorJSON: json)
        }
    }
}
