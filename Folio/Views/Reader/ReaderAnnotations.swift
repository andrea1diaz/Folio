import Foundation
import Observation
import UIKit

/// Ties the reader's selection popover, the highlight store and the navigator together.
@MainActor
@Observable
final class ReaderAnnotations {
    static let lastColorKey = "reader.highlightColor"

    enum Popover: Equatable {
        case selection(SelectionSnapshot)
        case highlight(id: UUID, frame: CGRect?)
    }

    let store: AnnotationStore
    let bookmarks: ReaderBookmarks
    private(set) var popover: Popover?
    /// The highlight whose comment is being written.
    private(set) var editingComment: Highlight?
    /// The word or passage open in the dictionary.
    var lookUp: LookUpTerm?
    /// Whether the dictionary has the passage the popover is open on, checked once when it opens.
    private(set) var popoverCanLookUp = false
    @ObservationIgnored private let controller: ReaderController
    @ObservationIgnored private let chapterTitle: (_ href: String, _ title: String?) async -> String
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let bookTitle: String
    @ObservationIgnored private let authors: String
    @ObservationIgnored private let hasDefinition: @MainActor (String) -> Bool

    init(
        store: AnnotationStore, controller: ReaderController, defaults: UserDefaults = .standard, bookTitle: String = "",
        authors: String = "", hasDefinition: @escaping @MainActor (String) -> Bool = UIReferenceLibraryViewController.dictionaryHasDefinition(forTerm:),
        chapterTitle: @escaping (_ href: String, _ title: String?) async -> String
    ) {
        self.store = store
        self.hasDefinition = hasDefinition
        self.bookTitle = bookTitle
        self.authors = authors
        self.bookmarks = ReaderBookmarks(store: store, controller: controller, chapterTitle: chapterTitle)
        self.controller = controller
        self.defaults = defaults
        self.chapterTitle = chapterTitle
        refreshDecorations()
    }

    /// The color used when a highlight is made without choosing one.
    var lastColor: HighlightColor {
        get { defaults.string(forKey: Self.lastColorKey).flatMap(HighlightColor.init) ?? .violet }
        set { defaults.set(newValue.rawValue, forKey: Self.lastColorKey) }
    }

    /// The color of the highlight the popover is open on, nil for a fresh selection.
    var popoverColor: HighlightColor? {
        guard case .highlight(let id, _) = popover else { return nil }
        return store.highlight(id: id)?.color
    }

    var popoverFrame: CGRect? {
        switch popover {
        case .selection(let selection): selection.frame
        case .highlight(_, let frame): frame
        case nil: nil
        }
    }

    var popoverHasComment: Bool {
        guard case .highlight(let id, _) = popover else { return false }
        return store.highlight(id: id)?.comment.isEmpty == false
    }

    /// The text of the selection or the tapped highlight.
    var popoverQuote: String? {
        switch popover {
        case .selection(let selection): selection.quote
        case .highlight(let id, _): store.highlight(id: id)?.quote
        case nil: nil
        }
    }

    /// The selected or tapped passage with its book and chapter, for sharing.
    var popoverShareText: String? {
        let chapter: String? =
            switch popover {
            case .selection(let selection): selection.title ?? controller.currentLocation?.title ?? ""
            case .highlight(let id, _): store.highlight(id: id)?.chapterTitle
            case nil: nil
            }
        guard let quote = popoverQuote, let chapter else { return nil }
        return QuoteShareText.make(quote: quote, bookTitle: bookTitle, authors: authors, chapter: chapter)
    }

    func select(_ selection: SelectionSnapshot) {
        popover = .selection(selection)
        popoverCanLookUp = hasDefinition(selection.quote)
    }

    func tapHighlight(id: UUID, frame: CGRect?) {
        popover = .highlight(id: id, frame: frame)
        popoverCanLookUp = popoverQuote.map(hasDefinition) ?? false
    }

    func dismissPopover() {
        guard popover != nil else { return }
        popover = nil
        controller.clearSelection()
    }

    func choose(_ color: HighlightColor) {
        lastColor = color
        switch popover {
        case .selection(let selection):
            Task { await highlight(selection, color: color) }
        case .highlight(let id, _):
            if let highlight = store.highlight(id: id) {
                store.setColor(color, for: highlight)
                refreshDecorations()
            }
        case nil:
            break
        }
        dismissPopover()
    }

    /// Highlights what is selected in the book in the last used color, for the keyboard and VoiceOver.
    func highlightCurrentSelection() {
        guard let selection = controller.currentSelection else { return }
        controller.clearSelection()
        Task { await highlight(selection, color: lastColor) }
    }

    /// Opens the comment editor, first highlighting the selection in the last used color when there is no highlight yet.
    func comment() {
        switch popover {
        case .selection(let selection):
            let color = lastColor
            Task {
                let id = await highlight(selection, color: color)
                editingComment = store.highlight(id: id)
            }
        case .highlight(let id, _):
            editingComment = store.highlight(id: id)
        case nil:
            break
        }
        dismissPopover()
    }

    func saveComment(_ text: String) {
        guard let highlight = editingComment else { return }
        setComment(text, for: highlight)
        editingComment = nil
    }

    func cancelComment() {
        editingComment = nil
    }

    func copy() {
        if let quote = popoverQuote { UIPasteboard.general.string = quote }
        dismissPopover()
    }

    /// Opens the dictionary on the selected or tapped passage.
    func lookUpPassage() {
        let quote = popoverQuote
        dismissPopover()
        if let quote { lookUp = LookUpTerm(text: quote) }
    }

    func deleteHighlight() {
        guard case .highlight(let id, _) = popover, let highlight = store.highlight(id: id) else { return }
        delete(highlight)
        dismissPopover()
    }

    func delete(_ highlight: Highlight) {
        store.delete(highlight)
        refreshDecorations()
    }

    func setComment(_ text: String, for highlight: Highlight) {
        store.setComment(text, for: highlight)
    }

    private func refreshDecorations() {
        controller.showHighlights(store.highlights)
    }

    func undoDelete() {
        store.undoDelete()
        refreshDecorations()
    }

    @discardableResult
    func highlight(_ selection: SelectionSnapshot, color: HighlightColor) async -> UUID {
        let title = await chapterTitle(selection.href, selection.title)
        let highlight = store.addHighlight(
            locatorJSON: selection.locatorJSON, quote: selection.quote, chapterTitle: title,
            position: selection.position, color: color)
        refreshDecorations()
        return highlight.id
    }
}
