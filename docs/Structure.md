# Structure

Every Swift file and what it does. Keep it current: the pre-push hook checks that it lists every file and nothing that is gone.

## Folio/App

- FolioApp.swift: entry point, opens the shared model container and applies the appearance setting
- ContentView.swift: root view, the section rail (iPad) or bottom bar (iPhone) around the library, and opening an EPUB from Files or the share sheet
- AppModelContainer.swift: the one SwiftData store, opened with `FolioMigrationPlan`

## Folio/Models

- Book.swift: an EPUB in the library, its reading status, last position, cover file and accent color. Also `ReadingStatus`
- LibrarySection.swift: the sections the rail switches between (library, reading, finished, unread)

### Models/Schema

- SchemaV1.swift: the first store version, names the live model classes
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
- BookActions.swift: marks a book finished or unread, and deletes a book with its files

### Services/Reading

- EPUBMetadata.swift: the plain values an import needs from an EPUB
- PublicationLoader.swift: opens a DRM-free EPUB with Readium, and the one error for a file that can't be opened
- EPUBMetadataReader.swift: reads title, authors, language, ISBN and cover from an opened EPUB
- ReadingProgress.swift: the status a book takes once you start reading it
- ProgressSaver.swift: saves the reading position and progress, at most once a second

## Folio/Support

- AppLog.swift: loggers per area and the signposter
- AppColors.swift: the cream, ink, coral and status color tokens with dark and Increase Contrast values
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

- BookDetailView.swift: one book with its cover, status, progress, a Read button, language and ISBN

### Reader

- ReaderView.swift: the full-screen reader with a close button, the title and the percent read, tap the middle to hide them
- EPUBNavigatorView.swift: Readium's EPUB navigator in SwiftUI, tap the edges to turn pages. One of two files with Readium types besides `Services/Reading`

### Shared

- BookCoverView.swift: a book drawn as a small 3D book with spine, page edge and bookmark ribbon
- StatusPill.swift: a reading status as an icon plus words
- ReadingStatus+Style.swift: label, symbol and color of each reading status

## Folio/Preview

- PreviewData.swift: sample books and `previewEnvironment()` for previews (debug only)
