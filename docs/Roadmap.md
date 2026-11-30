# Roadmap

## Completed

- Book data on every open: Fable and Hardcover are asked each time a book's details open and on pull to refresh, the refresh buttons are gone, and Open Library is no longer a source (only its search, to find a missing ISBN). Pull to refresh on a device still to check
- Book details redesign: the studio look (sage band, cream sheet, brown outlines, serif title, typewriter labels) with its own tokens and a contrast test, the category and rating header, Read and rate buttons, the Fable synopsis stored on the snapshot (schema V7), and a reading strip. Only the details screen uses it so far. The layout on iPhone and iPad, dark mode, the largest text size and a real Fable synopsis still to check on a device
- Hardcover moods: the Mood group kept apart from tags, stored on the snapshot (schema V6), shown as their own chips on the Hardcover card, a Moods filter and a Hide spice filter, active filter chips, a Refresh per source, a "Sources agree" card, and mood and tag chips that filter the library. A real migration of a filled library and a Refresh on a real thriller still to check on a device
- Reading time stats: time tracked in the reader per book and day, time, pace, pages and streak tiles and a time chart on the stats screen, a "This week" card in the library, time left in the reader, on the Continue card and the detail screen, time by book, a recap when the reader closes, a yearly goal in Settings and from the stats screen, a Siri phrase for time left. Real sitting times, the idle cutoff, page counts on a real EPUB, the previews, the Siri phrase and VoiceOver on the week card still to check on a device
- Library UX: Continue reading card, status line on every cover, shelf counts and See all, search inside the section, sort and filter menu, select several books, clear button and keyboard shortcuts, alerts for failed deletes and rejected drops, shelves refreshed after a save. The refresh after Siri and Shortcuts, Cmd-F, Cmd-I, drops from Files, VoiceOver and the iPhone header at large text still to check on a device
- Phase 6 (polish), first slice: reading stats screen with a gradient hero card and two charts, Siri and Shortcuts for continuing and finishing a book. The phrases, the app coming forward and VoiceOver on the charts still to check on a device
- Phase 5 (book data): Fable, Hardcover and Open Library providers behind one fetcher, a matcher, snapshots with source and date, the book info section on the detail screen, the Hardcover token in Settings. The Hardcover query, the live Fable and Open Library calls and VoiceOver still to check on a device
- Phase 4 (finish and review): finishing a book at the last page or by hand, star rating, private review, reading log with start and finish dates, review card on the detail screen. End-of-book detection on a real EPUB still to check on a device
- Phase 3 (annotations): highlights with decorations in four colors, private comments, bookmarks, an annotations panel with jump, delete and undo, Markdown export. Selection popover, tapping a highlight, decorations after a text size change, VoiceOver and the share sheet still to check on a device
- Phase 2 (reader): table of contents, in-book search, text size, page color and layout, light, dark or system appearance, keyboard shortcuts, accessibility page-turn actions. Two-page spread, keyboard and position restore still to check on a device
- Phase 0: project, Readium dependency, conventions, hooks, `Book` model, library empty state
- Phase 1 (rest): hold a book for details, mark finished or unread and delete (with its files, after a confirmation), a book detail screen, drag and drop import
- Phase 2 (spike): reader opens a book from its card in the sepia theme, tap edges turn pages, tap the middle hides the controls, position saved and restored, status becomes reading
- Phase 1 (core): design tokens with contrast tests, `BookCoverView`, `EPUBImporter` (Files picker and open-in), duplicate detection, library shelves with search, iPad rail and iPhone bar

## Pending

4. **Polish, rest**: accessibility and performance passes, widgets, CloudKit sync once a paid developer account exists
