# Reference

## SwiftData models

| Model | Purpose | Key fields |
|---|---|---|
| `Book` | An EPUB in the library | title, titleEdited, authors, isbn, asin, language, fileName, coverFileName, accentRGB, contentHash, status, progress, lastLocatorJSON |
| `Highlight` | A marked passage | bookID, locatorJSON, quote, chapterTitle, color, comment, position, createdAt |
| `Bookmark` | A saved page | bookID, locatorJSON, chapterTitle, position, createdAt |
| `BookDataSnapshot` | One source's data for a book, or that it had none | bookID, source, sourceURL, isFound, score, ratingsCount, spice, spiceDetail, synopsis (Fable's description, or Hardcover's `description`, paragraphs split by a blank line), tags, moods (Hardcover only, most voted first), warnings (name and count), fetchedAt |
| `ReadingSession` | One read-through | bookID, startedAt (nil when unknown), finishedAt (nil while reading), rating (in half stars, 0 means none, 1 to 10), review |
| `ReadingDay` | Time read in one book on one day | bookID, day (start of day), seconds, pages (Readium positions moved forward), progress (share of the book those pages covered) |

Annotations link to a book by `bookID`, not a relationship, so saving one never changes a `Book`. `BookActions.delete` removes them with the book. Reading sessions, reading days and book data snapshots link the same way, and are deleted with the book.

Planned: `Shelf`, `Tag`. See `docs/Roadmap.md`.

## Book data sources

| Source | Access | Gives |
|---|---|---|
| Fable | Public book page `fable.co/book/<isbn13>`, then `fable.co/book/<asin>` when the ISBN page has nothing and the book has a Kindle ASIN (Fable lists Kindle-only books by ASIN and answers their ISBN with "Book not found"), no login. Score and ISBN from the JSON-LD block, the synopsis from the paragraphs under the "Description" heading, spice, tags and content warnings from the page text | score, ratings count, synopsis, spice label, tags, content warnings with counts |
| Hardcover | GraphQL `editions` by `isbn_13` (`_in` a list, the first book with the library's title kept), or `books` by the slug stored from the last match, at `api.hardcover.app/v1/graphql`, token from the person's account entered in Settings (Keychain), sent as a Bearer header. Reads the book's `title` (it must match the library's, since an EPUB can carry another book's ISBN), `rating`, `ratings_count`, `description` (cleaned of HTML) and `cached_tags` (groups such as Genre, Mood and Content Warning). The Mood group becomes moods (at most 8), Content Warning becomes warnings and the rest become tags. Not yet checked against a real token | score, ratings count, synopsis, moods, tags, content warnings |
| Open Library | Free, no key. Not a source any more: only `search.json` by title and author, to find an ISBN for a book that has none, and the other editions' ISBNs to try on Fable (at most 4) and Hardcover (at most 10, in one request) when one of them has nothing for the book. Its old snapshots are hidden and removed on the next lookup | ISBN-13s |
| Goodreads | No API (keys closed since 2020), not used yet | none |

Fable's page layout uses hashed CSS class names, so extraction anchors on visible text and is covered by a saved page fixture in the tests: spice follows "Most readers rated this", warnings follow "Content Warnings" as name and count lines, tags are the short lines above the "About <author>" heading that follows "Description" (the site menu has its own "About" earlier), the synopsis is the first text block under "Description" with paragraphs split by double line breaks. Fable answers any ISBN with some book (an unknown one gets an unrelated title), so the page title must pass `BookMatcher` against the library's title.

## Services

| Service | Purpose |
|---|---|
| `EPUBImporter` | Hash, duplicate check, copy, metadata and cover through `EPUBMetadataReader`, accent color through `DominantColor`, then insert and save. Heavy work runs off the main actor |
| `ImportSession` | `@Observable`, runs many imports, words the result for the alert, then runs a `BookDataLookup` for each new book, one at a time (duplicates are not looked up again) |
| `LibraryStorage` | Application Support/Folio/Books and /Covers. Tests pass their own root |
| `BookShelf.make` | Pure builder for the library shelves. The whole library with no search, sort or filter is three rows (reading by last opened, recently added capped at 12, finished), anything else one grid. A search stays inside the selected section |
| `LibraryFacts` | Loaded on each refresh with two predicate fetches: the stars of each book's latest finished read-through and the merged tags, moods, warnings and spice of the snapshots that found the book, and the ids of every book some source was asked about. Feeds the cards, the rating sort, the filter menu and the "No book data yet" note |
| `LibrarySelection` | The books ticked while selecting, read by cards only while active |
| `BookActions` | `rename` (trims the title, ignores a blank one, marks it `titleEdited` so no lookup replaces it), `updateDetails` (saves a valid `BookDetailsDraft`, dropping the book data when a new ISBN or ASIN, or a new title or author without an ISBN, makes it stale), `setStatus` (finished sets progress to 1 and closes the reading session, unread resets position and progress and drops an open session, finished reads are kept) and `delete` (removes the EPUB, the cover and the row, never the original file). Both also take several books: the batch status skips the rating prompt and the batch delete returns how many were kept because they couldn't be removed |
| `ReadingLog` | `startIfNeeded` opens a session when reading begins, `finish` closes it (or records a finished read with no start), `save` keeps a clamped rating and a trimmed review, `latestFinishedOrRecord` finds the read to rate, `days` counts a read's length |
| `PublicationLoader.open` | Readium opener shared by the import and the reader |
| `ProgressSaver` | Debounced save of the locator JSON, progress and status while reading |
| `ReaderSettings`, `ReaderPreferences` | Text size, page color and layout kept in `@AppStorage` for every book, mapped to Readium preferences |
| `AutoTurnPace`, `AutoTurnState`, `AutoTurner` | The auto-turn pace in `@AppStorage` for every book, what holds the countdown (the person's pause from the ring, a sheet, the highlight popover or the Aa popover), and the turner: one sleeping task that turns the page through `ReaderController.turnPage`, restarts on every page change and pace change, stops when a turn can't move or the reader leaves the screen, keeps the screen awake while on, and publishes when each wait began for the countdown ring |
| `TableOfContents.entries`, `BookSearch.hits` | Chapters in reading order and in-book search (200 matches at most), both return plain values with a locator JSON to jump to |
| `AnnotationStore` | `@Observable`, one per open book. Loads highlights and bookmarks once with a predicate, keeps them in reading order, undo of the last five deletes. The reader has no live query for annotations |
| `MarkdownExport` | Highlights by chapter with quotes, colors and comments, then bookmarks. Built from plain values and written to a temporary file that is removed when the panel closes |
| `ReadingStats.make` | Pure count of finished reads and reading days for a year or all time: books, days (reads with a known start only), average rating (rated only), a ten step rating spread, month or year buckets, time, pages, pace and time per bucket. `StatsLoader` and `ReadingDayStore` feed it plain rows |
| `ReadingActivity`, `ReadingTimeTracker` | Time counts between page changes while the reader is open and the app is in front, at most 5 minutes per page. A page is a Readium position (about 1,000 characters, the same at any text size), and only forward moves of 1 to 12 positions count, so jumps from the contents or search aren't reading. The clock starts once the book has opened. The tracker writes a `ReadingDay` every 30 s, counting the page being read up to now and booking the time to the day it was read, and when the reader closes or the app leaves the foreground. A page counts at most 5 minutes per sitting |
| `ReadingDayStore` | Adds a sitting to the book's row for the day (predicate, fetch limit 1), reads rows since a date or for a book as `DayRecord` values, deletes a book's rows |
| `BookPace` | Pages an hour once 10 pages were read, time left in a book once 20 of its pages were read: the seconds spent over the share of the book covered, times what is left |
| `SittingRecap` | The minutes and pages one time in the reader wrote, handed to the library or detail screen on close. Sittings under a minute show no recap |
| `ReadingStreak`, `StatsSummary` | The current run of reading days (alive until today ends) and the longest. The library's week card: time per day of this week (calendar's first weekday), the streak from every day read (the same as the stats screen), books finished this year and the goal from `ReadingGoal`. `HomeStats` loads it for the library |
| `BookLookup` | Predicate fetches by id, title, the current book (unfinished, opened last) and recent ones, shared by the intents and the library |
| `ContinueReadingIntent`, `MarkBookFinishedIntent`, `TimeLeftIntent` | Siri and Shortcuts. Continue hands the book to `AppRouter` and opens the app, mark finished goes through `BookActions.setStatus` without opening it and leaves the book unrated, time left answers from `BookPace` without opening it, and says so when a named book can't be found |
| `BookDataFetcher` | Asks Fable and Hardcover at once off the main actor, finding an ISBN through Open Library's search when the book has none. When Fable or Hardcover has nothing for the book, each tries the book's other editions from one shared Open Library search: up to 4 Fable pages one at a time, up to 10 ISBNs in one Hardcover request. Hardcover without a token never gets there. `BookDataHints` from the stored snapshots send each source to the page it found the book on before (Fable's page, Hardcover's book by slug) and skip the other editions for a source that had nothing in the last 7 days, unless the lookup is thorough (pull to refresh). Each source answers found, not found, needs a token, token rejected or failed. A failed ISBN search fails every source rather than storing "no data" |
| `BookDataLookup` | Owned by the details screen. Shows the stored snapshots at once and hides Book info when no source found the book (unless a token needs fixing or a first lookup is running), then asks again each time the screen opens and when the person pulls down, keeping the header, the agreement and the notices from the same snapshots. The running lookup belongs to it, not to the view task, so a cancelled task still stores the answers and a second caller waits for the same lookup. One lookup per book at a time, and a book deleted during the lookup is skipped. The first time a source finds the book, the title becomes that source's own title without its series when it is shorter, so later lookups never undo a rename. Book info stays visible when a source couldn't be reached, and `couldNotReach` tells the synopsis to say so. Off in previews |
| `BookHeadline` | Built from a book's snapshots for the details header: up to 3 categories (Hardcover tags, then Fable, repeats skipped), the score with the most ratings behind it and its source, the synopsis from Fable or else Hardcover with its source, and whether any source was checked |
| `BookDataAgreement` | The tags and moods two or more sources share, spelled as the first source wrote them, most sources first, at most 8 |
| `BookDataStore` | Snapshots by predicate, replaced per source. Not found is stored with its date, failed and needs-token keep what was there |
| `BookMatcher` | Title match ignoring series, subtitle, case and accents, an exact title preferred over a subtitle edition, author match by surname plus first name or initial, `searchTitle` (the part before the first ":" or "(", whole when the title starts with one) for searches, and `shownTitle` (a source's title without its trailing series) for the first-match rename |
| `KeychainTokenStore` | The Hardcover token in the Keychain, never in the store or the logs |
| `ReadingProgress.status` | Unread becomes reading once progress moves, finished stays finished |
| `ISBN.normalized` | ISBN-13 from a URN, a bare ISBN-13 or an ISBN-10 |
| `ASIN.normalized` | A Kindle ASIN (10 letters and digits starting with B) from a bare code, a URN or an Amazon or Fable link |

## Files on disk

Books are stored as `<uuid>.epub` and covers as `<uuid>.jpg`, named by the book's `fileName` and `coverFileName`. The EPUB document type is declared in `Folio/Info.plist` so Files and the share sheet offer Folio, and `onOpenURL` imports what is opened.
