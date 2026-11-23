# Structure

Every Swift file and what it does. Keep it current: the pre-push hook checks that it lists every file and nothing that is gone.

## Folio/App

- FolioApp.swift: entry point, opens the shared model container and applies the appearance setting
- ContentView.swift: root view, the section rail (iPad) or bottom bar (iPhone) around the library, and opening an EPUB from Files or the share sheet
- AppModelContainer.swift: the one SwiftData store, opened with `FolioMigrationPlan`

## Folio/Models

- Book.swift: an EPUB in the library, its reading status, last position, cover file and accent color. Also `ReadingStatus`
- Highlight.swift: a marked passage with its text, color, private comment and position, linked to a book by id
- Bookmark.swift: a saved page, linked to a book by id
- ReadingSession.swift: one read-through of a book with its start and finish dates, star rating and private review, linked to a book by id
- HighlightColor.swift: the four highlight colors, each with a name
- LibrarySection.swift: the sections the rail switches between (library, reading, finished, unread)

### Models/Schema

- SchemaV1.swift: the first store version (books only), frozen
- SchemaV2.swift: adds highlights and bookmarks, frozen
- SchemaV3.swift: adds reading sessions, names the live model classes
- FolioMigrationPlan.swift: every store version and how to move between them

## Folio/Services

### Services/Import

- EPUBImporter.swift: copies an EPUB into the library and creates its `Book`, reports duplicates, cleans up when a file can't be read
- ImportSession.swift: imports the picked files one by one, queues files that arrive meanwhile, picks the EPUBs out of a drop, and words the result
- LibraryStorage.swift: where books and covers live on disk
- FileHasher.swift: SHA-256 of a file read in chunks, used to catch duplicates
- ISBN.swift: finds an ISBN-13 or a valid ISBN-10 in an identifier and normalizes it to an ISBN-13
- CoverImageCache.swift: cover thumbnails decoded once per size

### Services/Library

- BookShelf.swift: builds the shelves (rows or a grid) for a section and a search
- BookActions.swift: marks a book finished or unread, and deletes a book with its files, annotations and reading log
- ReadingLog.swift: starts, finishes and rates a book's read-throughs, and counts the days a read took

### Services/Annotations

- AnnotationStore.swift: the open book's highlights and bookmarks, loaded once, with add, change, delete, undo and bookmark toggle
- DeletedAnnotation.swift: everything about the last deleted highlight or bookmark, so undo restores it exactly
- MarkdownExport.swift: builds a book's highlights, comments and bookmarks as Markdown and writes the temporary file to share

### Services/Reading

- EPUBMetadata.swift: the plain values an import needs from an EPUB
- PublicationLoader.swift: opens a DRM-free EPUB with Readium, and the one error for a file that can't be opened
- EPUBMetadataReader.swift: reads title, authors, language, ISBN and cover from an opened EPUB
- ReadingProgress.swift: the status a book takes once you start reading it
- ReaderSettings.swift: text size, page color and layout kept for every book, with their storage keys and defaults
- PublicationBox.swift: lets a Readium publication cross to a background task, used by contents and search
- ReaderTheme.swift: the page colors paper, sepia and night
- PageLayout.swift: one page, or two pages when the screen is wide
- ReaderPreferences.swift: turns the reader settings into Readium preferences
- LocatorJSON.swift: reads and writes a position as JSON, logging a failure without the position
- ContentsEntry.swift: one chapter in the contents, with its depth and a position to jump to
- TableOfContents.swift: a book's chapters flattened in reading order, each with a locator
- SearchHit.swift: one match with the text around it and a position to jump to
- BookSearch.swift: searches the whole book and returns up to 200 matches with their surrounding text
- ProgressSaver.swift: saves the reading position and progress about a second after the last page turn

## Folio/Support

- AppLog.swift: loggers per area and the signposter
- AppColors.swift: the cream, ink, coral, status and highlight color tokens with dark and Increase Contrast values
- Typography.swift: the SF Rounded text-style tokens
- CornerRadius.swift: the corner radii cards, rows and badges use
- DominantColor.swift: picks a book's accent color from its cover
- AppearanceSetting.swift: light by default, dark or system possible later
- ImageDownsampler.swift: small thumbnails decoded straight from image data
- ModelContext+SaveOrLog.swift: `saveOrLog()`, a save that logs its failure

## Folio/Views

### Library

- LibraryView.swift: the library screen with header, search, import button and shelves
- LibrarySearchField.swift: the search field, keeps typing local and reports the text once typing pauses
- ShelfSection.swift: one shelf, a sideways row or a wrapping grid
- BookCardView.swift: a cover with its title and author, tap to open, hold for details, finished, unread and delete
- BookCardActions.swift: what a book card can ask the library to do
- SectionRail.swift: round icon buttons that switch sections

### BookDetail

- BookDetailView.swift: one book with its cover, status, progress, a Read button, its review and reading log, language and ISBN

### Review

- StarRating.swift: five stars to tap in half steps, tap the same value to clear, adjustable with VoiceOver
- FinishedBook.swift: a book just finished, and the `reviewSheet(for:)` that asks for its rating and review
- ReviewSheet.swift: the sheet to rate a book and write a private review, shown when a book is finished and when editing
- RatingStars.swift: a rating shown as stars with its words
- ReviewCard.swift: your latest review on the detail screen, or an invitation to rate
- ReadingLogRow.swift: one read-through with its dates, days and rating
- BookReviewSection.swift: the review card and reading log of one book

### Reader

- ReaderView.swift: the full-screen reader with a close button, the title, the percent read and the bottom bar, tap the middle to hide them, keyboard shortcuts
- EPUBNavigatorView.swift: Readium's EPUB navigator in SwiftUI, tap the edges to turn pages, applies the reader settings
- ReaderController.swift: what the sheets and keys ask of the navigator: turn a page, go to a position
- ReaderBottomBar.swift: the round buttons for contents, search and settings
- ReaderSettingsSheet.swift: text size, page color, pages and the Folio appearance
- ContentsSheet.swift: the chapters list, the current chapter marked
- SearchSheet.swift: search in the book with results shown in context
- ChoiceChips.swift: a row of capsule choices, the chosen one with a checkmark
- StoredReaderSettings.swift: the reader settings as stored, shared by the reader and its settings sheet
- ReaderCircleButton.swift: the round cream icon button the reader's controls share
- ReaderRow.swift: the cream rounded row style of the contents and search lists
- SheetHeader.swift: the title and round close button the reader sheets start with

- ReaderAnnotations.swift: ties the selection popover, the highlight store and the navigator together
- ReaderBookmarks.swift: bookmarking the page being read
- ReaderSheet.swift: the sheets the reader can show
- ReaderShortcuts.swift: the hardware keyboard shortcuts as invisible buttons
- PopoverLayer.swift: puts the selection popover over the page
- RowMenuLabel.swift: the ellipsis that opens a row's menu
- ReaderSheetStyle.swift: the cream sheet look the reader's sheets share
- ReaderLocation.swift: where the reader is now, as plain values
- SelectionSnapshot.swift: a text selection as plain values
- HighlightDecorations.swift: turns highlights into Readium decorations
- SelectionPopover.swift: the color dots, comment, copy and delete capsule over a selection or a tapped highlight
- PopoverPlacement.swift: where the popover goes near a selection, inside the screen
- UndoToast.swift: the "deleted" message with an Undo button
- CommentSheet.swift: write or edit the private comment on a highlight
- AnnotationsSheet.swift: the panel with every highlight and bookmark, jump, delete, comment and export
- HighlightRow.swift: one highlight in the panel
- BookmarkRow.swift: one bookmark in the panel

### Shared

- HighlightColor+Style.swift: the color of each highlight color
- HighlightSwatch.swift: a highlight color as a dot with an ink outline
- Ribbon.swift: the gold bookmark ribbon shape
- BookCoverView.swift: a book drawn as a small 3D book with spine, page edge and bookmark ribbon
- StatusPill.swift: a reading status as an icon plus words
- ReadingStatus+Style.swift: label, symbol and color of each reading status

## Folio/Preview

- PreviewData.swift: sample books and `previewEnvironment()` for previews (debug only)
