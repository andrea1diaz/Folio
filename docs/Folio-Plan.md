# Folio: iPad EPUB reader (working title)

Personal, local-first EPUB reader for iPad. Import books, read them, highlight, comment and bookmark, rate and review when finished, and pull public data (score, tags, reviews) from book services.

## 1. Decisions that shape everything

| Topic | Recommendation | Why |
|---|---|---|
| EPUB engine | **Readium Swift Toolkit** (BSD-3) | Parsing, pagination, locators, highlight "decorations", text selection hooks and TTS are solved. Writing an EPUB paginator and CFI handling by hand is months of work. |
| Dependencies | Readium as the **only** external package | MedAssist has "no external dependencies". This is the one justified exception, documented in CLAUDE.md. |
| Persistence | SwiftData, designed CloudKit-safe from day one | Every attribute optional or defaulted, no unique constraints, relationships optional. Sync can be switched on later without a migration. |
| UI | SwiftUI shell, `NavigationSplitView`, Readium navigator wrapped in `UIViewControllerRepresentable` | Same stack as MedAssist, iPad-first layouts. |
| Min OS | iPadOS 26 | Same as MedAssist, Swift 6 mode, strict concurrency. |
| Book data sources | Signed-in web extraction for Goodreads and Fable (personal use), Hardcover as the stable fallback | See section 6. Goodreads and Fable have no usable official API. |
| Devices | iPad first, iPhone comes along if the layout adapts for free | Not a priority, never at the cost of iPad layouts. |
| Sync | None for now (free Apple account has no iCloud). Backup via export/import file. Model stays CloudKit-safe. | CloudKit needs the paid Developer Program. |

## 2. Features

**Library**
- Import EPUB from Files, share sheet ("Open in Folio"), drag and drop, multi-select
- Cover grid and list, sort (recent, title, author, rating), filter (reading, finished, unread, tag)
- Shelves (custom collections) and tags
- Search by title, author, tag, and later inside highlights and notes
- Duplicate detection by content hash

**Reader**
- Paginated and scroll modes, themes (light, sepia, night), font family and size, margins, line spacing
- Table of contents, in-book search, progress and time left
- Resume at last position (locator saved on page change, debounced)
- iPad: two-page spread in landscape, hardware keyboard (arrows, space, cmd+F, cmd+B), Stage Manager resizing
- Text selection menu: Highlight (colors), Add note, Look up, Copy

**Annotations**
- Highlights with 4 to 5 colors, optional note on each
- Standalone comment on a passage (highlight with a note)
- Bookmarks (page-level, optional title)
- Annotations panel per book: all highlights, notes and bookmarks, tap to jump
- Export per book as Markdown or CSV, share sheet

**Finish, rate, review**
- Auto-prompt at 98 percent progress or manual "Mark as finished"
- Star rating (half stars), finished date, **private comment** (never leaves the device or the user's private iCloud)
- Reading log: started and finished dates, re-reads kept as separate entries

**Book data (opt-in, per book)**
- "Get book info" button fetches score, ratings count, tags or genres, description, community reviews where the source allows it
- Cached once per book, refreshable manually, always shows source and fetched date
- Unresolved or not found shows visibly ("no data found"), never silently skipped

**Later**
- Widgets (currently reading), Siri shortcut "Mark as finished", Apple Pencil margin notes (PencilKit), iPhone companion, reading stats charts

## 3. Architecture

```
Folio/
  App/               entry point, ContentView, AppModelContainer
  Models/            SwiftData models, pure helpers
    Schema/          frozen schema versions, migration plan
  Services/          no views
    Import/          EPUBImporter, MetadataExtractor, CoverStore, FileHasher
    Reading/         ReadingSession, LocatorCodec, ProgressSaver
    Annotations/     AnnotationActions (return UndoTokens), AnnotationExporter
    BookData/        MetadataProvider protocol, providers, BookMatcher, BookDataCache
    System/          background tasks, file access
  Support/           AppLog, colors, type tokens, UserDefaults keys
  Views/
    Library/  Reader/  Annotations/  Review/  BookDetail/  Settings/  Shared/
  Preview/           PreviewData (debug only)
FolioTests/          swift-testing, @MainActor suites
```

Layering rule: Views call `*Actions` and builders, Services never import SwiftUI, Readium types stay inside `Services/Reading` and `Views/Reader`. Annotations store a `Locator` JSON string, never a Readium type, so the engine could be swapped.

### Data model (SwiftData)

| Model | Fields |
|---|---|
| `Book` | id, title, authors, language, isbn, publisher, fileName, contentHash, coverFileName, addedAt, status (unread, reading, finished), lastLocatorJSON, progress, lastOpenedAt, shelves, tags |
| `Highlight` | id, bookID, locatorJSON, selectedText, color, note, createdAt |
| `Bookmark` | id, bookID, locatorJSON, title, createdAt |
| `ReadingSessionEntry` | id, bookID, startedAt, finishedAt, rating, privateComment (one per read-through) |
| `BookDataSnapshot` | id, bookID, source, sourceURL, score, ratingsCount, tags, descriptionText, reviewsJSON, fetchedAt |
| `Shelf`, `Tag` | name, color, books |

EPUB files live in the app container (`Application Support/Books/<id>.epub`), excluded from nothing so they back up, covers in `Caches` as downsampled thumbnails plus one full image on disk. Never keep `Data` of a book in a model.

### Reader integration

1. `EPUBImporter` copies the file, hashes it, and opens it with Readium's `AssetRetriever` and `PublicationOpener` to read metadata and cover.
2. `ReaderView` wraps `EPUBNavigatorViewController`. Delegate callbacks feed `ProgressSaver` (debounced 1 s, saves a `Locator` and progress).
3. Highlights render through Readium's `DecorableNavigator` decorations. On open and on change, rebuild decorations from the book's `Highlight` rows.
4. Custom selection actions (`EditingAction`) add Highlight and Note to the system edit menu.
5. Bookmarks are locators at the current page, shown with a ribbon in the toolbar.

## 4. Style and conventions (carry over from MedAssist)

Reuse the MedAssist CLAUDE.md rules that apply: clean code, one responsibility per file, minimal comments, tokens for every color, `AppLog` with `saveOrLog()`, previews (light and dark largest text), performance rules (no computed vars on views, no material in scroll views, thumbnails downsampled once, lazy lists), swift-format, git hooks (`check-conventions`, `check-file-list`), `docs/Structure.md`, `docs/Reference.md`, `docs/Roadmap.md`, `docs/Features.md`.

New for this app:
- Reader chrome hides on tap, content gets the full screen
- Reader themes are tokens too (paper, sepia, night) with contrast tests, and highlight colors always carry a name for VoiceOver, never color alone
- Library family color per status (reading, finished, unread) with an icon, not color only

## 5. Performance and memory notes

- Library grid: `LazyVGrid`, covers pre-downsampled once, no `@Query` that loads highlights or snapshots, per-book counts pre-computed
- Import runs off the main actor, large batches show progress
- Reader: one navigator alive at a time, release on close, save locator debounced, never rebuild all decorations on every page turn (diff by id)
- Metadata fetch only on tap, cached, cancelled when the screen closes
- Search over highlights waits about 250 ms and filters cached rows

## 6. Book data sources (checked November 2026)

**Chosen approach for Goodreads and Fable:** the user signs in inside a `WKWebView` (the app never sees the password, session cookies stay in WebKit's own store). Folio then loads the book's page in a hidden web view and reads the data from the rendered page or its embedded JSON, or replays the site's own calls with that session. Personal use only. These are not official APIs, so they can break or violate terms, which is why every source sits behind the `MetadataProvider` protocol and Hardcover stays as the stable fallback. The table below is what each site offers officially.

| Source | Status | Use |
|---|---|---|
| **Goodreads** | [No new API keys since Dec 2020](https://www.infodocket.com/2020/12/13/report-goodreads-plans-to-retire-api-access-disables-existing-api-keys/), API being retired. Scraping the site breaks its terms and breaks often. | Do **not** build on it. Offer **import of the user's own Goodreads library export (CSV)** to bring ratings, shelves and dates in. That is the user's own data. |
| **Fable (inspected)** | Book pages at `fable.co/book/<slug>-<isbn13>` load **without signing in** and contain, in the server-rendered HTML, the genre tags, the spice rating ("Most readers rated this: No Spice", with a one-line description), content warnings with reader counts, and the score. The JSON-LD block has score, ratings count, ISBN, cover and description. Spice, tags and warnings are only in the page markup (hashed CSS class names, so parse by text anchors, not class names). **The URL needs only the ISBN-13**: `fable.co/book/<isbn13>` (any slug, or none, resolves), so Folio can read the ISBN from the EPUB and fetch directly, no search needed. Spice block seen so far: "No Spice / PG romance / No suggestive dialogue" and "🔥 Spicy / Open-door romance / Some explicit descriptions of intimate scenes" (spice label, one-line category, one-line detail). Other levels still to confirm. Fable also has an authenticated backend at `api.fable.co` using the user's Firebase login, which Folio will not touch. Title search runs inside the page and no request was observed, so it is not used: fall back to ISBN, then to Hardcover or Open Library to find an ISBN from title and author. | No login needed, so Folio never handles Fable credentials. A `FableProvider` fetches the page by URL and extracts from JSON-LD plus text anchors, with tests against saved page fixtures so a layout change is caught. |
| **Fable (old note)** | I found no public API or developer program. Its [App Store listing](https://apps.apple.com/us/app/fable-books-tv/id1488170618) shows Goodreads and Kindle list import but nothing outbound. | Not integrable today. Ask support@fable.co if an API exists. Until then, a "Open on Fable" link only. |
| **Hardcover** | [GraphQL API](https://docs.hardcover.app), free token from account settings, exposes rating, ratings count and user-made tags. Docs are still thin and the API has changed before. | **Primary** source for score and tags. The closest thing to Goodreads. |
| **Open Library** | Free, no key, ISBN and title search, subjects, some ratings | Fallback for metadata and subjects |
| **Google Books** | Free key, averageRating, categories, description | Fallback for score and description |

Design: a `MetadataProvider` protocol (`search`, `fetch`) with one implementation per source, a `BookMatcher` (ISBN first, then normalized title plus author), and `BookDataSnapshot` rows so each source shows its own score and its fetched date. Reviews text is only stored where the source's terms allow caching, otherwise link out. The Hardcover token is entered by the user in Settings and stored in Keychain, never bundled.

Privacy: only title, author or ISBN go to these services, only after the user taps "Get book info". The private comment, highlights and notes never leave the device (or private iCloud when sync is on). State this in the app's privacy section like MedAssist does.

## 7. Build phases

Each phase leaves the app building and tests passing.

0. **Foundation**: Xcode project (Swift 6, iPadOS 26), Readium via SPM, CLAUDE.md, swift-format, hooks, docs skeleton, `AppLog`, tokens, `PreviewData`
1. **Library**: models, `EPUBImporter`, cover store, grid and list, import from Files and share sheet, duplicate detection, tests for importer and matcher
2. **Reader**: navigator wrapper, themes and typography settings, TOC, search, resume position, keyboard shortcuts, iPad layouts
3. **Annotations**: highlights with decorations, notes, bookmarks, annotations panel, undo, export to Markdown
4. **Finish and review**: progress detection, finish sheet, rating, private comment, reading log, book detail screen
5. **Book data**: provider protocol, Hardcover, Open Library, Google Books, matcher, snapshots, Goodreads CSV import
6. **Polish**: accessibility pass, performance pass, CloudKit sync, widgets, Siri shortcut, stats

Use the new global skills as you go: `/implement` to plan each phase, `/ux-review`, `/accessibility-review` and `/perf-review` after phases 2 to 4, `/refactor-review` before each PR, `/ship` to open it.

## 8. Risks

- **Readium learning curve**: spike phase 2 first (open a book, highlight, restore position) before building the library UI around it
- **Highlight anchoring**: use Readium locators with text before and after the selection so highlights survive minor re-imports of the same book
- **DRM**: only DRM-free EPUBs, say so in the import error
- **Data source drift**: Hardcover's API is young, keep providers behind the protocol and show "no data" states
- **CloudKit constraints**: keep the model CloudKit-safe from phase 1 so sync is a switch, not a rewrite

## 9. Answered and open

Answered: name Folio for now, iPad first with iPhone as a bonus, no sync until a developer account exists, Goodreads CSV import dropped in favor of signed-in extraction.

Open:
1. OK with Readium as the one dependency? (explained in chat)
2. Fable: which pages show the tags and spice ratings you want? A short signed-in look at the site's network calls will settle what can be fetched.
