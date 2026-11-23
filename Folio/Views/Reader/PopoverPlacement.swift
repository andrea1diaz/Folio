import CoreGraphics

enum PopoverPlacement {
    static let margin: CGFloat = 12
    /// Where it sits without a selection, clear of the top bar.
    static let fallbackTop: CGFloat = 96

    /// Where to center a popover of `size` for a selection at `frame`: above it, or below when there is no room,
    /// kept inside `container`. Without a frame it sits near the top.
    static func center(frame: CGRect?, in container: CGSize, size: CGSize) -> CGPoint {
        let minX = size.width / 2 + margin
        let maxX = max(minX, container.width - size.width / 2 - margin)
        guard let frame else { return CGPoint(x: container.width / 2, y: size.height / 2 + fallbackTop) }
        let x = min(max(frame.midX, minX), maxX)
        let above = frame.minY - margin - size.height / 2
        let below = frame.maxY + margin + size.height / 2
        let y = above - size.height / 2 >= margin ? above : below
        return CGPoint(x: x, y: y)
    }
}
