# Roadmap

## Completed

- Phase 0: project, Readium dependency, conventions, hooks, `Book` model, library empty state
- Phase 1 (rest): hold a book for details, mark finished or unread and delete (with its files, after a confirmation), a book detail screen, drag and drop import
- Phase 2 (spike): reader opens a book from its card in the sepia theme, tap edges turn pages, tap the middle hides the controls, position saved and restored, status becomes reading
- Phase 1 (core): design tokens with contrast tests, `BookCoverView`, `EPUBImporter` (Files picker and open-in), duplicate detection, library shelves with search, iPad rail and iPhone bar

## Pending

2. **Reader, remaining**: theme and typography settings, table of contents, in-book search, keyboard shortcuts, iPad two-page spread, appearance setting (dark and system), check restore position on a device
3. **Annotations**: highlights with decorations, notes, bookmarks, annotations panel, undo, export to Markdown
4. **Finish and review**: finish detection, rating, private comment, reading log, book detail screen
5. **Book data**: provider protocol, Fable page extractor, Hardcover, Open Library, matcher, snapshots with source and date
6. **Polish**: accessibility and performance passes, widgets, Siri shortcut, stats, CloudKit sync once a paid developer account exists
