import CoreGraphics
import Testing

@testable import Folio

@MainActor
struct PopoverPlacementTests {
    private let container = CGSize(width: 800, height: 1200)
    private let size = SelectionPopover.size(canDelete: true)

    @Test func itSitsAboveTheSelectionWhenThereIsRoom() {
        let center = PopoverPlacement.center(frame: CGRect(x: 300, y: 500, width: 200, height: 24), in: container, size: size)

        #expect(center.x == 400)
        #expect(center.y < 500)
    }

    @Test func itDropsBelowTheSelectionNearTheTop() {
        let center = PopoverPlacement.center(frame: CGRect(x: 300, y: 20, width: 200, height: 24), in: container, size: size)

        #expect(center.y > 44)
    }

    @Test func itStaysInsideTheScreenAtTheEdges() {
        let left = PopoverPlacement.center(frame: CGRect(x: 0, y: 500, width: 20, height: 24), in: container, size: size)
        let right = PopoverPlacement.center(frame: CGRect(x: 790, y: 500, width: 10, height: 24), in: container, size: size)

        #expect(left.x - size.width / 2 >= PopoverPlacement.margin)
        #expect(right.x + size.width / 2 <= container.width - PopoverPlacement.margin)
    }

    @Test func withoutAFrameItSitsNearTheTopCenter() {
        let center = PopoverPlacement.center(frame: nil, in: container, size: size)

        #expect(center.x == 400)
        #expect(center.y < 200)
    }

    @Test func theDeleteButtonMakesItWider() {
        #expect(SelectionPopover.size(canDelete: true).width > SelectionPopover.size(canDelete: false).width)
        #expect(SelectionPopover.size(canDelete: false).height >= 44)
    }
}
