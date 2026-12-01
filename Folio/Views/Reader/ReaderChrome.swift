import CoreGraphics

/// The room the reader's controls take over the page, shared by the text insets and what floats above the controls.
enum ReaderChrome {
    /// The top bar, under the safe area.
    static let topInset: CGFloat = 72
    /// The bottom bar and the scrubber above it, over the safe area.
    static let bottomInset: CGFloat = 124
    /// The undo toast sits just above the scrubber.
    static let toastBottom: CGFloat = bottomInset + 8
}
