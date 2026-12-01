import SwiftUI

/// Puts the selection popover over the page, near the selection.
struct PopoverLayer: View {
    let annotations: ReaderAnnotations

    var body: some View {
        if annotations.popover != nil {
            let canDelete = annotations.popoverColor != nil
            let canLookUp = annotations.popoverCanLookUp
            GeometryReader { geometry in
                SelectionPopover(
                    selectedColor: annotations.popoverColor, hasComment: annotations.popoverHasComment,
                    shareText: annotations.popoverShareText ?? "", onColor: { annotations.choose($0) },
                    onComment: { annotations.comment() }, onCopy: { annotations.copy() }, onLookUp: canLookUp ? { annotations.lookUpPassage() } : nil,
                    onDelete: canDelete ? { annotations.deleteHighlight() } : nil
                )
                .position(
                    PopoverPlacement.center(
                        frame: annotations.popoverFrame, in: geometry.size, size: SelectionPopover.size(canDelete: canDelete, canLookUp: canLookUp)))
            }
            .ignoresSafeArea()
        }
    }
}
