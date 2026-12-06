# Folio: iPad EPUB reader

Personal, local-first EPUB reader. Import books, read them, highlight, comment and bookmark, rate and review when finished (private comment), and pull public book data (score, tags, spice, content warnings) from Fable and Hardcover. iPad first, iPhone comes along when the layout adapts.

## Code Standards

- **Clean code first**: no leftover stubs, no dead code, no placeholder comments once a section is built
- **One responsibility per file**: each view, model and service lives in its own file
- **Organized by feature**: files go in their designated folder (Models/, Views/Library/, Services/, etc.)
- **Minimal comments**: only when the why is non-obvious, never describe what the code already says
- **Git hooks**: `.githooks/` (enable once per clone: `git config core.hooksPath .githooks`). pre-commit formats staged Swift files with swift-format (`.swift-format`). pre-push checks each pushed commit in its own checkout (`.git/pre-push-checkout`): formatting lint, `check-conventions` (flags the performance rules below in added lines), `check-file-list` (`docs/Structure.md` lists every Swift file and nothing that is gone) and the tests on an iPad Pro 11-inch simulator
- **Xcode note**: the project uses `PBXFileSystemSynchronizedRootGroup` (Xcode 16). New files on the filesystem are auto-discovered, no pbxproj edits needed
- **Logging**: failures that would otherwise vanish (`try?` on saves, files, network) are logged through `AppLog`. Never log book text, highlights, notes, comments or titles: only counts, ids and error text. New code saves with `saveOrLog()`, never `try? context.save()`. Wrap slow work in an `AppLog.signposter` interval
- **Previews**: a new screen or row gets a `#Preview` at the bottom of its file, built from `PreviewData` and wrapped in `.previewEnvironment()`. Add a "Dark, largest text" variant (`.preferredColorScheme(.dark)` + `.dynamicTypeSize(.accessibility3)`) for screens with dense text. New samples go in `PreviewData`, never in the view file
- **Book data is fetched, never typed**: scores, tags, spice levels and warnings come from the sources on demand, cached once per book with the source and fetched date. Anything that can't be found shows as visible ("no data found"), never skipped, except the details' Book info section, which hides when no source found the book
- **Performance always**: no computed `var` on View structs (use `@State` + a rebuild on `onAppear`/`onChange`), no heavy work in row bodies during scroll, no `.regularMaterial` inside `ScrollView` or `List`, no `GeometryReader` in list rows, covers downsampled once (never `UIImage(data:)` in `body`), heavy work out of view `init`, import and parsing off the main actor on `Sendable` copies, fetch with a `#Predicate` (and `fetchLimit = 1` for one record), never fetch all and filter, `ForEach` ids stable (never `UUID()` in `body`), one reader navigator alive at a time and released on close, no `@Query` in the reader (annotations live in `AnnotationStore`), reading position saved debounced (about 1 s), highlight decorations updated by diff, a search over many records waits about 250 ms

## Style

The look is in `docs/Design.md`: warm cream pages, rounded cards, one coral accent, 3D book covers with a spine and bookmark ribbon. Every new screen, row or widget follows these rules.

1. Every color comes from a token in `AppColors.swift` with a dark value, a `boost` when it is text or an icon, and a contrast test. No system hues in views, no `Color(red:` outside the token file
2. Identity and status never mix: the cover says what a book is, the status pill says where you are. Status always has an icon or words, never color alone
3. Text on a tinted card is `ink`, never the accent. The book details, library, reader and stats screens (with every sheet that uses `SheetHeader`) are the exception: they use the studio tokens (`studioSage`, `studioCream`, `studioPaper`, `studioInk`, `studioRed`, `studioGold`, `studioLilac`, `studioSky`, `studioRose`), thin `studioInk` outlines through `StudioSurface` and `StudioLabel`, and serif and typewriter type from the studio `Typography` tokens. Other screens move to it one at a time
4. Pages sit on flat `pageCream`, cards use `cardCream`, inputs and chips on a card use `fieldCream`. No gradients, no material and no shadows inside scroll views
5. Corner radii come from `CornerRadius`, chips, pills and round buttons are capsules
6. System font with text styles, never fixed point sizes. Titles, numbers, chips and capsule buttons use the `Typography` tokens (SF Rounded), never `design: .rounded` in a view. Two weights, regular and semibold, sentence case
7. Book covers are always drawn by `BookCoverView` in the studio look (ink outlines, `StudioStroke.fine` under 96 pt, `studioCoverFace` when there is no image), with the accent color derived from the cover at import, never typed by hand
8. Every new screen or row has a light preview and a "Dark, largest text" preview, look at both before calling it done

## Project Overview

- **Language**: Swift 6 language mode, default actor isolation `MainActor` (mark off-main code `nonisolated`), approachable concurrency, complete strict concurrency checking (keep the build at 0 warnings), test suites are `@MainActor`, explicit member imports
- **Appearance**: light by default (`AppearanceSetting`), dark and system stay supported by the tokens
- **UI**: SwiftUI. **Persistence**: SwiftData. **State**: `@Observable`
- **Minimum iOS**: 26.2. **Xcode**: 26+
- **Dependencies**: [Readium Swift Toolkit](https://github.com/readium/swift-toolkit) (`ReadiumShared`, `ReadiumStreamer`, `ReadiumNavigator`) is the only external package, used for EPUB parsing, pagination, locators and highlight decorations. Readium types stay inside `Services/Reading` and `Views/Reader`. Annotations store a locator as JSON, never a Readium type, so the engine can be swapped
- **Sync**: none yet (needs the paid Developer Program). Every model property has a default and no unique constraints, so CloudKit can be switched on later

## Project map

One line per folder, every file with what it does is in `docs/Structure.md`.

- `App/`: entry point, root view, shared store (`AppModelContainer`)
- `Models/`: SwiftData models and their pure helpers. `Schema/`: frozen schema versions and the migration plan
- `Services/`: no views. `Import/`, `Library/`, `Reading/`, `Annotations/`, `BookData/`, `Stats/`
- `Intents/`: Siri and Shortcuts (App Intents), the book entity and the router that hands a book to the library
- `Support/`: small shared helpers, logging, radius tokens
- `Views/`: one folder per feature (`Library`, `BookDetail`, `Reader`, `Review`, `Stats`, `Settings`)
- `Preview/`: preview and sample data (debug only)
- `FolioTests/`: swift-testing suites, one per builder or service, all `@MainActor`

## Schema versions

The store is versioned (`Models/Schema/`). The latest `SchemaVn` names the live model classes.
- **Lightweight changes** (a new model, a new field with a default, a new optional or to-many relationship): add `SchemaVn+1` naming the live classes (the new model included) and a lightweight `MigrationStage` to `FolioMigrationPlan`, point `AppModelContainer.schema` at it, and add a test that a `SchemaVn` store opens. Never edit a model in place once a version has shipped
- **Anything else** (rename, type change, a new required field without a default, splitting or merging models): copy every changed class as it is now into `SchemaVn`, then the same steps with a custom `MigrationStage`
- Never edit a frozen `SchemaVn` class

## Privacy

Local-first. The private comment, highlights and comments never leave the device, except in a Markdown export the person chooses to share. Only an ISBN goes to a book data source (and to Fable a Kindle ASIN when the book has one, for books Fable lists only by it), once when a book is imported and each time its details open or the person pulls them down to refresh, never while typing or in the library list. A book with no ISBN, or one Fable or Hardcover has nothing for, sends its title and author to Open Library's search, only to find an ISBN or the other editions' ISBNs. Fable's public book pages and Open Library are read without an account. The one credential is the Hardcover token the person pastes in Settings: it lives in the Keychain only, goes only to api.hardcover.app, and is never logged

## Where to look

- `docs/Structure.md`: every Swift file and what it does. Read the part for the folders you are about to touch, and keep it current (the pre-push hook checks it)
- `docs/Reference.md`: models, services and data sources
- `docs/Roadmap.md`: completed and pending work
- `docs/Features.md`: what the app does, from the user's side
