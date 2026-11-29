# Reference

## SwiftData models

| Model | Purpose | Key fields |
|---|---|---|
| `Book` | An EPUB in the library | title, authors, isbn, language, fileName, coverFileName, accentRGB, contentHash, status, progress, lastLocatorJSON |
| `Highlight` | A marked passage | bookID, locatorJSON, quote, chapterTitle, color, comment, position, createdAt |
| `Bookmark` | A saved page | bookID, locatorJSON, chapterTitle, position, createdAt |
| `BookDataSnapshot` | One source's data for a book, or that it had none | bookID, source, sourceURL, isFound, score, ratingsCount, spice, spiceDetail, tags, warnings (name and count), fetchedAt |
| `ReadingSession` | One read-through | bookID, startedAt (nil when unknown), finishedAt (nil while reading), rating (in half stars, 0 means none, 1 to 10), review |

Annotations link to a book by `bookID`, not a relationship, so saving one never changes a `Book`. `BookActions.delete` removes them with the book. Reading sessions and book data snapshots link the same way.

Planned: `Shelf`, `Tag`. See `docs/Roadmap.md`.

## Book data sources

| Source | Access | Gives |
|---|---|---|
| Fable | Public book page `fable.co/book/<isbn13>`, no login. Score and ISBN from the JSON-LD block, spice, tags and content warnings from the page text | score, ratings count, spice label, tags, content warnings with counts |
| Hardcover | GraphQL `editions` by `isbn_13` at `api.hardcover.app/v1/graphql`, token from the person's account entered in Settings (Keychain), sent as a Bearer header. Reads the book's `rating`, `ratings_count` and `cached_tags` (groups such as Genre, Mood and Content Warning). Not yet checked against a real token | score, ratings count, tags, content warnings |
| Open Library | Free, no key. `api/books?jscmd=data` by ISBN, `search.json` by title and author to find an ISBN | subjects as tags (12 at most), no score |
| Goodreads | No API (keys closed since 2020), not used yet | none |

Fable's page layout uses hashed CSS class names, so extraction anchors on visible text and is covered by a saved page fixture in the tests: spice follows "Most readers rated this", warnings follow "Content Warnings" as name and count lines, tags are the short lines above the "About <author>" heading. Fable answers any ISBN with some book (an unknown one gets an unrelated title), so the page title must pass `BookMatcher` against the library's title.

## Services

| Service | Purpose |
|---|---|
| `EPUBImporter` | Hash, duplicate check, copy, metadata and cover through `EPUBMetadataReader`, accent color through `DominantColor`, then insert and save. Heavy work runs off the main actor |
| `ImportSession` | `@Observable`, runs many imports and words the result for the alert |
| `LibraryStorage` | Application Support/Folio/Books and /Covers. Tests pass their own root |
| `BookShelf.make` | Pure builder for the library shelves. The whole library with no search, sort or filter is three rows (reading by last opened, recently added capped at 12, finished), anything else one grid. A search stays inside the selected section |
| `LibraryFacts` | Loaded on each refresh with two predicate fetches: the stars of each book's latest finished read-through and the merged tags and warnings of the snapshots that found the book. Feeds the cards, the rating sort and the filter menu |
| `LibrarySelection` | The books ticked while selecting, read by cards only while active |
| `BookActions` | `rename` (trims the title, ignores a blank one), `setStatus` (finished sets progress to 1 and closes the reading session, unread resets position and progress and drops an open session, finished reads are kept) and `delete` (removes the EPUB, the cover and the row, never the original file). Both also take several books: the batch status skips the rating prompt and the batch delete returns how many were kept because they couldn't be removed |
| `ReadingLog` | `startIfNeeded` opens a session when reading begins, `finish` closes it (or records a finished read with no start), `save` keeps a clamped rating and a trimmed review, `latestFinishedOrRecord` finds the read to rate, `days` counts a read's length |
| `PublicationLoader.open` | Readium opener shared by the import and the reader |
| `ProgressSaver` | Debounced save of the locator JSON, progress and status while reading |
| `ReaderSettings`, `ReaderPreferences` | Text size, page color and layout kept in `@AppStorage` for every book, mapped to Readium preferences |
| `TableOfContents.entries`, `BookSearch.hits` | Chapters in reading order and in-book search (200 matches at most), both return plain values with a locator JSON to jump to |
| `AnnotationStore` | `@Observable`, one per open book. Loads highlights and bookmarks once with a predicate, keeps them in reading order, undo of the last five deletes. The reader has no live query for annotations |
| `MarkdownExport` | Highlights by chapter with quotes, colors and comments, then bookmarks. Built from plain values and written to a temporary file that is removed when the panel closes |
| `ReadingStats.make` | Pure count of finished reads for a year or all time: books, days (reads with a known start only), average rating (rated only), a ten step rating spread and month or year buckets. `StatsLoader` feeds it plain rows |
| `BookLookup` | Predicate fetches by id, title, the current book (unfinished, opened last) and recent ones, shared by the intents and the library |
| `ContinueReadingIntent`, `MarkBookFinishedIntent` | Siri and Shortcuts. Continue hands the book to `AppRouter` and opens the app, mark finished goes through `BookActions.setStatus` without opening it and leaves the book unrated |
| `BookDataFetcher` | Asks Fable, Hardcover and Open Library at once off the main actor, finding an ISBN through Open Library when the book has none. Each source answers found, not found, needs a token, token rejected or failed. A failed ISBN search fails every source rather than storing "no data" |
| `BookDataStore` | Snapshots by predicate, replaced per source. Not found is stored with its date, failed and needs-token keep what was there |
| `BookMatcher` | Title match ignoring series, subtitle, case and accents, an exact title preferred over a subtitle edition, author match by surname plus first name or initial |
| `KeychainTokenStore` | The Hardcover token in the Keychain, never in the store or the logs |
| `ReadingProgress.status` | Unread becomes reading once progress moves, finished stays finished |
| `ISBN.normalized` | ISBN-13 from a URN, a bare ISBN-13 or an ISBN-10 |

## Files on disk

Books are stored as `<uuid>.epub` and covers as `<uuid>.jpg`, named by the book's `fileName` and `coverFileName`. The EPUB document type is declared in `Folio/Info.plist` so Files and the share sheet offer Folio, and `onOpenURL` imports what is opened.
