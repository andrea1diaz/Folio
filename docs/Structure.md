# Structure

Every Swift file and what it does. Keep it current: the pre-push hook checks that it lists every file and nothing that is gone.

## Folio/App

- FolioApp.swift: entry point, opens the shared model container, applies the appearance setting and adds the Reader menu
- ContentView.swift: root view, the section rail (iPad) or bottom bar (iPhone) around the library, and opening an EPUB from Files or the share sheet
- AppModelContainer.swift: the one SwiftData store, opened with `FolioMigrationPlan`

## Folio/Models

- Book.swift: an EPUB in the library, its reading status, last position, cover file and accent color. Also `ReadingStatus`
- Highlight.swift: a marked passage with its text, color, private comment and position, linked to a book by id
- Bookmark.swift: a saved page, linked to a book by id
- ReadingSession.swift: one read-through of a book with its start and finish dates, star rating and private review, linked to a book by id
- ReadingDay.swift: the seconds, pages and share of the book read in one book on one day, linked to a book by id
- BookDataSnapshot.swift: what one source said about a book (score, spice, tags, moods, content warnings) with its source and fetched date, linked to a book by id
- BookDataSource.swift: Fable and Hardcover with their names
- ContentWarning.swift: a content warning and how many readers flagged it
- HighlightColor.swift: the four highlight colors, each with a name
- LibrarySection.swift: the sections the rail switches between (library, reading, finished, unread)
- LibrarySort.swift: the ways the library can be ordered, with their titles and symbols
- LibraryFilter.swift: the tags, moods, content warnings and spice levels the library is narrowed by, whether a book passes, and the menu's spoken value

### Models/Schema

- SchemaV1.swift: the first store version (books only), frozen, with its copy of `Book` before the edited title flag, also used by V2 to V7
- SchemaV2.swift: adds highlights and bookmarks, frozen
- SchemaV3.swift: adds reading sessions, frozen
- SchemaV4.swift: adds book data snapshots, frozen, with its copy of `BookDataSnapshot` before moods
- SchemaV5.swift: adds reading days, frozen, uses the V4 snapshot copy
- SchemaV6.swift: adds moods to book data snapshots, frozen, with its copy of `BookDataSnapshot` before the synopsis
- SchemaV7.swift: adds the synopsis to book data snapshots, frozen, uses the V1 book copy
- SchemaV8.swift: marks a title the person typed on `Book`, frozen, with its copy of `Book` before the ASIN
- SchemaV9.swift: adds the Kindle ASIN to `Book`, names the live model classes
- FolioMigrationPlan.swift: every store version and how to move between them

## Folio/Services

### Services/Import

- EPUBImporter.swift: copies an EPUB into the library and creates its `Book`, reports duplicates, cleans up when a file can't be read
- ImportSession.swift: imports the picked files one by one, queues files that arrive meanwhile, picks the EPUBs out of a drop, words the result, then looks each new book up in Fable and Hardcover one at a time
- LibraryStorage.swift: where books and covers live on disk
- FileHasher.swift: SHA-256 of a file read in chunks, used to catch duplicates
- ISBN.swift: finds an ISBN-13 or a valid ISBN-10 in an identifier and normalizes it to an ISBN-13
- ASIN.swift: finds a Kindle ASIN in an identifier or a pasted Amazon or Fable link
- CoverImageCache.swift: cover thumbnails decoded once per size

### Services/Library

- BookShelf.swift: builds the shelves (New, Recently added, Finished as rows, or a grid) for a section, a search, a sort and a filter, a row opened whole with View all, the count line, and the other books in progress beside the Continue book
- LibraryGreeting.swift: the greeting for the time of day and the line counting books, books in progress and the streak
- LibraryCategory.swift: the category row's tiles, the sections that hold books then the most common moods and tags, with counts
- LibraryFacts.swift: loads the rating of each book's latest read-through, its tags, moods, warnings and spice from the book data, and which books were ever looked up, in predicate fetches. The traits alone load on their own for the stats
- LibrarySelection.swift: the books ticked while the library is selecting
- BookLookup.swift: finds a book by id or title, the one to continue and recent ones, for Siri, Shortcuts and the router
- BookActions.swift: renames a book, saves its edited details (dropping book data a new ISBN or ASIN, or title and authors without one, makes stale), marks one or several books finished or unread, and deletes one or several with their files, annotations, reading log and book data
- BookDetailsDraft.swift: the edit sheet's title, authors, ISBN, ASIN and language as typed: trimming, the author list, ISBN and ASIN validation and whether a change needs new book data
- LanguageChoice.swift: the languages a book can be given, named in the person's language, keeping a regional code from the EPUB
- ReadingLog.swift: starts, finishes and rates a book's read-throughs, and counts the days a read took

### Services/BookData

- HTTPClient.swift: the network as the providers see it, so tests answer without one
- FetchedBookData.swift: what one source knows as plain values, the outcome of asking it, and the query
- BookMatcher.swift: decides if a source's book is the library's, from titles and authors, the short title searches use, and a source's title without its series
- HTMLText.swift: plain text from the bits of HTML that book pages and APIs return
- FableExtractor.swift: reads a Fable page, score from its JSON-LD, the synopsis under "Description", spice, warnings and tags from the visible words
- FableProvider.swift: Fable's public page by ISBN-13
- OpenLibrarySearch.swift: a title and author search that finds the ISBN-13s of a book's editions, for a book that has none or one a source has nothing for
- BookDataLookup.swift: the details screen's book data: stored snapshots, header, agreement and notices, and a lookup on open and on pull down
- HardcoverProvider.swift: score, description, tags, moods and warnings from Hardcover's GraphQL API with the token
- TokenStore.swift: where the Hardcover token lives, the Keychain
- BookDataHints.swift: from the stored snapshots, the page each source found the book on last time and the sources that had nothing this week, so a lookup repeats as little as it can
- BookDataFetcher.swift: asks every source, or only the ones named, at once off the main actor, then each source that had nothing with other editions (4 Fable pages, or 10 ISBNs in one Hardcover request), guided by the hints
- BookDataStore.swift: loads, replaces and deletes a book's snapshots
- BookDataAgreement.swift: the tags and moods two or more sources share for a book
- BookHeadline.swift: the details header from the snapshots: a category line, the rating with the most readers, and the synopsis from Fable or else Hardcover

### Services/Stats

- ReadingStats.swift: counts finished reads into books, days, average rating, a rating spread, per month or year buckets and the books finished, and reading days into time, pages, pace, time per month or year, time per book and the favourite weekday, for a year or all time
- StatsLoader.swift: reads the finished read-throughs the stats are counted from
- ReadingActivity.swift: adds up a sitting's time (a page counts at most 5 minutes) and the pages moved forward, jumps left out, and when the time was read. Pure
- ReadingTimeTracker.swift: one per open book, feeds `ReadingActivity` and writes today's row every 30 seconds and on pause
- ReadingDayStore.swift: adds a sitting to the book's row for the day, reads days as plain `DayRecord` values, deletes a book's days
- DayRecord.swift: one day of reading in one book as plain values
- BookTime.swift: the time and pace of one book in a period
- StatsTiles.swift: the words of the stats screen's tiles, built once per period
- StatsPeriodText.swift: how the stats name the period shown (year or all time, this year, the recap title, the chip)
- StatsTraits.swift: the moods and tags most common among a period's finished books, from the stored book data
- HomeStats.swift: what the library shows of the stats, the week card and the Continue book's time left
- ReadingStreak.swift: the current and longest run of days with reading
- BookPace.swift: pages an hour for a book or a period, and the time a book still needs at its pace
- SittingRecap.swift: one time in the reader's minutes and pages, and the recap's words
- StatsSummary.swift: the library's week card: time per day this week, the streak, books this year and the goal

### Services/Annotations

- AnnotationStore.swift: the open book's highlights and bookmarks, loaded once, with add, change, delete, undo and bookmark toggle
- DeletedAnnotation.swift: everything about the last deleted highlight or bookmark, so undo restores it exactly
- MarkdownExport.swift: builds a book's highlights, comments and bookmarks as Markdown and writes the temporary file to share
- HighlightFilter.swift: narrows highlights to a typed search (quote, comment, chapter) and one color
- QuoteShareText.swift: a passage to share with its book, author and chapter, never the comment

### Services/Reading

- EPUBMetadata.swift: the plain values an import needs from an EPUB
- PublicationLoader.swift: opens a DRM-free EPUB with Readium, and the one error for a file that can't be opened
- EPUBMetadataReader.swift: reads title, authors, language, ISBN and cover from an opened EPUB
- ReadingProgress.swift: the status a book takes once you start reading it
- ReaderSettings.swift: text size, page color and layout kept for every book, with their storage keys, defaults and whether a size step still moves
- PublicationBox.swift: lets a Readium publication cross to a background task, used by contents and search
- ReaderTheme.swift: the page colors paper, sepia and night
- PageLayout.swift: one page, or two pages when the screen is wide
- ReaderPreferences.swift: turns the reader settings into Readium preferences
- LocatorJSON.swift: reads and writes a position as JSON, logging a failure without the position
- ContentsEntry.swift: one chapter in the contents, with its depth, a position to jump to and where its file starts in the book
- TableOfContents.swift: a book's chapters flattened in reading order, each with a locator and its file's start, plus the chapter name for a place, the previous and next chapter and the scrubber's chapter ticks
- SearchHit.swift: one match with the text around it, how far into the book it is and a position to jump to
- BookSearch.swift: searches the whole book and returns up to 200 matches with their surrounding text
- BookPlace.swift: the locator for a place 0 to 1 through the book, for the progress scrubber
- ProgressSaver.swift: saves the reading position and progress about a second after the last page turn
- AutoTurnPace.swift: the auto-turn pace rules, 10 s to 5 min in 5 s steps, its presets and menu choices, storage key, labels and spoken status
- AutoTurnState.swift: whether auto-turn is on and what holds its countdown: the person's pause, a sheet, the highlight popover or the Aa popover
- AutoTurner.swift: turns the page at the pace while auto-turn is on, starts over on every page change and pace change, stops at the end and keeps the screen awake meanwhile

## Folio/Intents

- BookEntity.swift: a book Siri and Shortcuts can name, with its query by id, suggestions and title
- AppRouter.swift: carries the book an intent wants opened to the library
- ContinueReadingIntent.swift: opens the book you were reading, or the one you name
- MarkBookFinishedIntent.swift: marks a book finished without opening the app
- TimeLeftIntent.swift: says how long a book still needs at your pace, without opening the app
- BooksFinishedIntent.swift: says how many books you finished this year and how the goal stands, without opening the app
- FolioShortcuts.swift: the spoken phrases for the four intents

## Folio/Support

- SteppedRange.swift: a setting that moves in fixed steps between two limits, clamped and snapped, shared by the text size and the auto-turn pace
- AppLog.swift: loggers per area and the signposter
- AppColors.swift: the cream, ink, coral, status, highlight and studio (sage, cream, brown) color tokens, and the face of a cover without an image, with dark and Increase Contrast values
- Typography.swift: the SF Rounded text-style tokens, and the studio serif and typewriter tokens of the book details screen
- CornerRadius.swift: the corner radii cards, rows and badges use
- DominantColor.swift: picks a book's accent color from its cover
- AppearanceSetting.swift: light by default, dark or system possible later
- ImageDownsampler.swift: small thumbnails decoded straight from image data
- ModelContext+SaveOrLog.swift: `saveOrLog()`, a save that logs its failure
- Collection+EarliestMax.swift: the first element with the largest value, used for the busiest month and day
- ReadingDurationText.swift: reading time short on screen ("3 hr, 20 min") and in full for VoiceOver, and the pace in words
- String+SentenceCase.swift: the first letter up, for moods and spice levels
- ReadingGoal.swift: the storage key, range and steps (one to 10, then five) of the yearly books goal, and the pace toward it
- RankedCounts.swift: how many sets hold each value, most common first, ties alphabetical, for the filter options and the stats' moods and tags

## Folio/Views

### Library

- LibraryView.swift: the library screen's state: what the shelves are built from, View all, selecting, the alerts and keeping the shelves fresh
- LibraryShelves.swift: everything under the sage band: active filters, the category row, Continue reading, the week and the shelves or the empty state
- LibraryHeader.swift: the sage band: the greeting or section name with its count line, stats and settings, search, the sort and filter menu, Select and import
- LibraryCategoryRow.swift: small book tiles that switch to a section or filter by a mood or tag
- LibraryOptionsMenu.swift: the round menu that sorts, filters by tag and mood, hides warnings and spice and resets
- LibraryActiveFilters.swift: the filters that are on as chips under the header, each removable, and Clear all
- LibraryEmptyState.swift: what an empty library, section, search or filter says and does next
- LibraryShortcuts.swift: hardware keyboard shortcuts for search, import and selecting
- LibrarySearchField.swift: the search field with a clear button, keeps typing local and reports the text once typing pauses
- ContinueReadingCard.swift: the book to pick up again, with its progress, the time left at its pace and a Resume button, and the other books in progress beside it
- StatsSummaryCard.swift: the week at a glance under Continue reading (time, seven bars, streak, books this year), opens the stats
- ShelfSection.swift: one shelf with its title and count line, a sideways row with previous, next and View all, or a wrapping grid with a way back
- BookCardView.swift: a cover with its title, author and status line, tap the cover to read and the title for details (either ticks while selecting), hold for select, details, finished, unread and delete
- BookStatusLine.swift: progress while reading, "Finished" and the rating when done, "Unread"
- BookCardActions.swift: what a book card can ask the library to do
- RenameBookAlert.swift: the alert with a text field that renames a book
- SelectionBar.swift: the bar with the count and the actions while selecting
- SelectionBarHost.swift: shows the selection bar and its confirmations, reading the selection itself so a tick redraws only the bar and that card
- SelectionMark.swift: the tick on a cover while selecting
- BookSelectionMark.swift: a card's tick, reading the selection itself so a tick redraws the ticks, not the cards
- BookSelectedTrait.swift: the modifier that tells VoiceOver a card is ticked, without redrawing the card
- SectionRail.swift: round icon buttons that switch sections

### BookDetail

- BookDetailView.swift: one book in the studio look: the cover on a sage band, a cream sheet with categories, title, author, rating, status and place, Read and rate buttons, the synopsis, your reading, review, reading log, book info (hidden when no source found the book, its moods and tags filter the library when opened from it), language and ISBN
- ReadingStrip.swift: outlined cells with a number and a label each, for time so far, time left and pace
- EditBookSheet.swift: the sheet from the details' three dots menu to edit the title, authors, ISBN, Kindle ASIN and language, with Cancel asking before throwing away changes

### Review

- StarRating.swift: five stars to tap in half steps, tap the same value to clear, adjustable with VoiceOver
- FinishedBook.swift: a book just finished (or opened to rate again, with its own heading), and the `reviewSheet(for:)` that asks for its rating and review
- ReviewSheet.swift: the sheet to rate a book and write a private review, shown when a book is finished and when editing
- RatingStars.swift: a rating shown as stars with its words
- ReviewCard.swift: your latest review on the detail screen, or an invitation to rate
- ReadingLogRow.swift: one read-through with its dates, days and rating
- BookReviewSection.swift: the review card and reading log of one book

- BookDataSection.swift: from the screen's lookup, what the sources agree on, a card per source or why it has nothing, and loading
- BookDataCard.swift: one source's score, spice, moods, tags, content warnings and link, with moods and tags that filter the library
- BookDataAgreementCard.swift: the tags and moods more than one source names
- BookDataNoticeCard.swift: a source that needs a token or couldn't be reached

### Stats

- StatsView.swift: the reading stats screen in the studio look: the sage band, year chips, the hero card and a button to set a goal, the time, pace, pages and streak tiles, the other tiles, charts, time by book, moods and tags, ratings and the footnotes
- StatsHeader.swift: the stats' sage band with the title, since when you've been reading and the share button
- StatsHeroCard.swift: books finished on a studio card, with a sage ring toward the yearly goal and the pace, stacked at accessibility sizes
- StatsTraitsCard.swift: the moods and tags of the period's finished books as outlined lilac and sky capsules with their counts
- StatsRecap.swift: what the shared recap image shows, drawn to a PNG only when the person shares it
- StatsRecapCard.swift: the recap image itself: the band, the hero card and the four time tiles, no book titles
- StudioBarChart.swift: outlined bars in each chart's own color on an ink baseline with values over them and labels under, shared by the stats charts
- StatTile.swift: one number with its label and context, and how VoiceOver says it
- WeekActivityChart.swift: seven small bars for this week, today named in words, empty days a thin dash
- BookTimeCard.swift: the five books with the most time in the period with their pace on a studio card, a row opens the details
- StatsBucketChart.swift: books finished or time read per month, or per year for all time, with the busiest one named
- RatingSpreadChart.swift: how many reads got each half star rating, whole stars labelled, with the rating given most named

### Settings

- SettingsView.swift: the settings sheet in the studio look with the app appearance, the yearly reading goal and the Hardcover token

### Reader

- ReaderView.swift: the full-screen reader with the top bar, the scrubber, the bottom bar and a "Back to" button after a jump, controls dark on the Night page, hands back the sitting's recap on close, tap the middle to hide them
- EPUBNavigatorView.swift: Readium's EPUB navigator in SwiftUI, tap the edges to turn pages, applies the reader settings, keeps the side margins fixed whatever the text size
- ReaderController.swift: what the sheets and keys ask of the navigator: turn a page (and say whether it moved), go to a position or a place through the book
- ReaderTopBar.swift: close, the book and chapter being read, the percent read and time left
- ReaderChrome.swift: the room the controls take over the page, shared by the text insets and the undo toast
- ReaderSheetContent.swift: the sheet the reader is showing: contents, search, annotations or reading settings
- ReadingLookChoices.swift: the page color and pages choices, on cards in the sheet or plain in the Aa popover
- ReaderBottomBar.swift: the round studio buttons for contents, search, bookmark, annotations, auto-turn on and off (with pace presets on long press) and the Aa text options popover, with hover and tooltips
- ReaderTextOptions.swift: the Aa popover with text size, page color, pages, the auto-turn pace and a link to all reading settings
- TextSizeStepper.swift: smaller and larger text around the current size, each turned off at its limit
- AutoTurnStepper.swift: slower and faster around the auto-turn pace, each turned off at its limit
- AutoTurnRing.swift: the ring in the page's corner while auto-turn is on, reading the turner itself so only it redraws, filling until the next turn, empty while paused or held, tap to pause or resume, long press to turn off
- ReaderScrubber.swift: the drag track through the book with chapter ticks and a bubble naming where it lands
- JumpBackButton.swift: "Back to 42%" for a few seconds after a jump
- ReaderActions.swift: what the Reader menu can do in the open book, handed over as a focused value
- ReaderCommands.swift: the Reader menu with every Command shortcut, including previous and next chapter and auto-turn
- DictionarySheet.swift: the system dictionary for a passage, offered only when it has a definition
- LookUpTerm.swift: a passage to look up, as a sheet item
- ReaderSettingsSheet.swift: text size, page color, pages and the auto-turn pace on outlined studio cards
- ContentsSheet.swift: the chapters list, opened at the current chapter, which is marked
- SearchSheet.swift: search in the book, the field focused on open, results shown in context with their chapter and percent
- ChoiceChips.swift: a row of outlined studio capsule choices, the chosen one sage with a checkmark
- StoredReaderSettings.swift: the reader settings and the auto-turn pace as stored, shared by the reader and its settings sheet
- ReaderRow.swift: the outlined paper row style of the reader sheets' lists
- SheetHeader.swift: the serif title and round studio close button every sheet starts with

- ReaderAnnotations.swift: ties the selection popover, the highlight store and the navigator together
- ReaderBookmarks.swift: bookmarking the page being read
- ReaderSheet.swift: the sheets the reader can show
- ReaderShortcuts.swift: the arrow, space and escape keys as invisible buttons
- PopoverLayer.swift: puts the selection popover over the page
- RowMenuLabel.swift: the ellipsis that opens a row's menu
- ReaderLocation.swift: where the reader is now, as plain values
- SelectionSnapshot.swift: a text selection as plain values
- HighlightDecorations.swift: turns highlights into Readium decorations
- SelectionPopover.swift: the color dots, comment, copy, look up, share and delete capsule over a selection or a tapped highlight
- PopoverPlacement.swift: where the popover goes near a selection, inside the screen
- UndoToast.swift: the "deleted" message with an Undo button
- CommentSheet.swift: write or edit the private comment on a highlight, asks before dropping typed changes, Command-Return saves
- AnnotationsSheet.swift: the panel with every highlight and bookmark, search and a color filter for highlights, jump, delete, comment and export
- HighlightRow.swift: one highlight in the panel
- BookmarkRow.swift: one bookmark in the panel

### Shared

- HighlightColor+Style.swift: the color of each highlight color
- HighlightSwatch.swift: a highlight color as a dot with an ink outline
- Ribbon.swift: the bookmark ribbon shape with a notched end
- BookCoverView.swift: a book drawn as a small hardback in the studio look: ink outlined spine in the cover's color, paper pages, a red ribbon and a serif placeholder, finer on small books
- StatusPill.swift: a reading status as an icon plus words on an outlined studio capsule
- RecapToast.swift: "24 min, 8 pages read" for a few seconds after the reader closes, and the `recapToast(_:)` that shows it
- CardSurface.swift: the padded cream card the book info and settings cards share
- FlowLayout.swift: places chips in rows that wrap
- TagChip.swift: a read-only outlined studio capsule for a tag, mood or warning
- StudioSurface.swift: the studio outline widths (full and fine), the outlined paper card, the outlined capsule action, any shape filled inside an ink outline, the sage band a screen opens with and the cream sheet look
- StudioSearchField.swift: the outlined capsule search field used inside studio sheets
- StudioTextEditor.swift: the outlined text box with a placeholder for comments and reviews
- StudioLabel.swift: a small uppercase typewriter label, on a lilac marker when it heads a section
- StudioCircleButton.swift: a round outlined studio icon button, filled with ink for the main action, and its face for menus
- StudioStepButton.swift: one side of a studio stepper, turned off and faded at its limit
- ReadingStatus+Style.swift: label, symbol and color of each reading status

## Folio/Preview

- PreviewData.swift: sample books, reading days, the week summary and `previewEnvironment()` for previews (debug only)
