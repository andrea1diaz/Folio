# Design

Direction taken from the three reference images: a warm, soft, bookish look. Flat cream pages, rounded cards, chunky pill buttons, one coral accent, and book covers drawn as little 3D books with a colored spine and a bookmark ribbon.

Hex values below are estimates read off the images. Tune them in a preview before they become tokens.

## What we take from each reference

| Reference | Take | Leave |
|---|---|---|
| Phone home (Hi, Sarah) | Greeting header with avatar, rounded search field with a round coral search button, a row of category icons, "Popular" and "eBooks" rows with "View all" pill and prev/next round buttons, bottom tab bar | Cart, shop, sale banner |
| iPad dashboard | Left icon rail (library, favorites, finished, reading, bookmarks), big cover shelf, a feature banner with a stack of books, a right side panel | Chat (the right panel becomes **book info**: score, tags, spice, warnings, and later annotations), subscribe button |
| Bestsellers and profile cards | Gradient hero card for a "reading stats" or "year in books" card, list rows with a round icon, a pill "sign out" style button | Audiobook player (maybe later) |
| Spec sheet | 24 pt page margin, 12 pt between chips, 16 pt between cover cards, 24 pt between sections | none |

## Mapping to Folio screens

- **Library (iPad)**: left rail with icons for Library, Reading, Finished, Shelves, Bookmarks and Settings. Main column: search field, shelf and tag chips, then rows "Currently reading", "Recently added", "Finished". Right panel appears when a book is selected (book info).
- **Library (iPhone)**: same rows, bottom tab bar with the same five icons.
- **Book detail**: big 3D cover, title and author, status pill, rating, Fable and Hardcover data cards (score, tags, spice, content warnings as pills), private comment card.
- **Reader**: chrome hides on tap. Reader themes (paper, sepia, night) follow the same cream and brown family. The controls are in the studio look (below) and take the page's colors: dark on Night, light on Paper and Sepia, whatever the app's appearance.
- **Annotations panel**: rows with a round icon badge in the highlight color plus its name, like the profile list rows.

## Tokens to define (in `AppColors.swift` and `Typography.swift`)

Colors, each with a dark value, a `boost` when used for text or an icon, and a contrast test:

| Token | Role | Light (approx) |
|---|---|---|
| `pageCream` | page background | `#F3EBDD` |
| `cardCream` | cards and rows | `#EFE3D3` |
| `fieldCream` | inputs and chips on a card | `#F8F2E8` |
| `ink` | body text and titles | `#5B4A42` |
| `inkSoft` | secondary text | `#8A776C` |
| `accentCoral` | primary buttons, search button, author names | `#E8575A` |
| `bookmarkGold` | bookmark ribbon, selected chip | `#F2B04C` |
| `highlightViolet` / `highlightBlue` / `highlightGreen` / `highlightPink` | highlight colors, the same in light and dark, drawn with an ink outline and always named | `#9C79D6`, `#5F8CDB`, `#928E4E`, `#DC8CC1` |
| `onHighlight` | a mark on a highlight color | `#2B211C` |
| `statusReading` / `statusFinished` / `statusUnread` | status pills, each with an icon | purple `#8E7BC4`, green `#5E9E6E`, blue-grey `#6F8BA8` |

Identity and status never mix: the cover shows what a book is, the status pill shows where you are with it. Status always has an icon or words.

Type, through tokens only: SF Rounded for titles, numbers, chips and capsule buttons (the references use a rounded display face), SF for body and captions. Sizes come from text styles so Dynamic Type works. Two weights, regular and semibold. Sentence case.

Shape: `CornerRadius` inner 12 and small 8 today (add card 20 and row 16 when a screen first needs them). Chips, pills and round buttons are capsules. No gradients, no material in scroll views, no shadows inside scroll views.

## The 3D book cover (`BookCoverView`)

Drawn in the studio look everywhere it appears (library, Continue card, details, stats).

- The EPUB cover image fills the front face, clipped to a rounded top corner (`CornerRadius.small`, smaller on small books).
- A rounded spine in the book's accent color, the cover and the pages each carry a `studioInk` outline: 1.5 pt from 96 pt wide, `StudioStroke.fine` (1 pt) below. The accent color is **derived from the cover image once** at import (dominant color, stored on the book), never typed by hand, with `studioInkSoft` when there is none.
- The pages are `studioPaper` with two 1 pt `studioInkSoft` page lines, left out under 96 pt.
- The ribbon is `studioRed` with a 1 pt ink outline, running from the cover's bottom edge to just below the book, so it never covers the cover. The cover's outline sits outside the image, so the image keeps its full size. It doubles as a status cue: shown while bookmarked or in progress, hidden when unread. This is the one exception to "identity and status never mix", and the status pill or line next to the cover still says it in words.
- Cover downsampled once and cached. No cover: `studioCoverFace` (the accent faded 75% into `studioCream`, contrast tested) inside a 1 pt ink rule, the title in `studioRowTitle` scaling down to fit, or only its first letter in `studioHeading` under 60 pt.
- The whole drawing is hidden from VoiceOver: the card, row or header next to it says the title.

## Accessibility notes

- Ink on cream and white on coral must hit 4.5:1 in light, dark and Increase Contrast. Coral text on cream usually fails, so use it for fills and icons, and use `ink` for text, except large author names if the contrast test passes.
- Category icons need labels. Round icon-only buttons (search, previous, next) need accessibility labels.
- Layout stacks at accessibility text sizes, the icon rail collapses to a menu on narrow widths.

## Library details

The library is on the studio look (below).

- **Sage band**: at the top of the content column, beside the rail, with `CornerRadius.sheet` bottom corners and an outlined bottom edge. The greeting for the time of day (or the section's name) in `studioTitle`, the count line ("12 books, 2 reading, 4 day streak") as a `StudioLabel`, round outlined stats and settings buttons, then the outlined search capsule, the round filter button (filled with ink while a sort or filter is on), a Select capsule (Done while selecting, sage filled) and an ink filled round import button. The top safe area is sage too
- **Category row**: 52 by 64 pt book tiles with a spine line, `studioSage` for sections, `studioLilac` for moods, `studioSky` (pastel blue) for tags, the name and count in typewriter under each. Only in the plain library view
- **Book card**: cover, serif title (`studioRowTitle`), italic serif author (`studioRowByline`), then the status line (a `studioGold` progress bar and percent while reading, an icon and word for finished or unread, a star and number for the rating). Inside a section that is one status the word is left out
- **Continue reading card**: an outlined `studioPaper` card with a marked "Continue reading" label, the cover, serif title, red "by author", a gold progress line, the percent and time left, and a sage Resume capsule. Under a rule, up to three small covers of the other books in progress, with View all past three
- **This week card**: an outlined `studioPaper` card under Continue reading, only in the plain library view. A marked "This week" label and a chevron, the week's time in `studioHeading`, the streak with a flame and the year's books (or "8 of 20") as labels with icons, seven `studioInk` capsule bars at most 360 pt wide in all, empty days a thin `studioInkSoft` dash, "Today" named in words. Stacks at accessibility sizes. The whole card is one button
- **Shelves**: a serif `studioHeading` title over a count line, and on rows round previous and next buttons and a View all capsule when the row doesn't fit. View all opens the row as a grid with its title and a "Back to library" capsule. Rows are New (the last two weeks), Recently added (left out when New already shows it) and Finished, with Currently reading only when there is no Continue card
- **Goal ring**: on the stats hero only, a `studioSage` arc on a `studioCream` track between two fine ink lines, always beside the words "of 20" or "Goal reached"
- **Stats**: the sage band with a serif title, "Reading since" as a `StudioLabel` and a round outlined share button, then outlined paper cards: the hero with the pace on a lilac marker, tiles with a typewriter label and a serif number, and charts drawn by `StudioBarChart` (outlined bars on an ink baseline, a different color per chart: `studioSky` for books, `studioLilac` for time, `studioRose` for ratings, values in typewriter over the bars, hidden at accessibility sizes). Moods are lilac capsules and tags sky capsules, each with its count
- **Rail**: `studioPaper` with an ink edge, the chosen section on a sage circle with an outline
- **Selecting**: an ink check on a cream ring in the cover's corner, and a `studioPaper` bar along the bottom with an ink top edge and outlined capsule actions

## Studio look (book details, library, reader and sheets)

A second direction taken from a book page reference (cover on a colored band, a rounded sheet rising under it, outlined capsule buttons) and a studio website reference (sage and cream, thin dark brown outlines, small uppercase typewriter labels on a marker, serif display). The book details, library, reader and stats screens use it, with the reader's sheets, Settings and the review sheet (`studioSheetStyle()`, `SheetHeader`).

- **Reader**: round outlined `StudioCircleButton`s over the page with hover and tooltips, the bookmark filled with ink when the page is marked. The top bar has a serif title, the chapter in italic and an outlined percent capsule. The scrubber is a `studioPaper` track with a `studioGold` fill, `studioInkSoft` chapter ticks and a cream thumb. The selection popover, undo toast and "Back to" button are outlined capsules with no shadow

- **Colors**: `studioSage` (band, main button, leading chip), `studioCream` (the sheet), `studioPaper` (outlined cards), `studioInk` and `studioInkSoft` (text and outlines), `studioRed` (the author line), `studioGold` (rating stars), `studioLilac` (the marker behind a section label, mood tiles), `studioSky` (tag tiles, the books chart), `studioRose` (the ratings chart), `studioCoverFace` (a cover without an image). Each has a dark value and a contrast test. Red never sits on sage
- **Outlines**: 1.5 pt `studioInk` around cards, buttons and the strip, 1 pt around chips and on books under 96 pt (`StudioStroke.width` and `.fine`, `studioCard()`, `studioPillLabel()`, `StudioCircleButton`). The main round button is filled with ink and its icon in cream
- **Type**: serif `studioTitle`, `studioHeading`, `studioNumber`, `studioRowTitle` and the italic `studioByline` and `studioRowByline`, typewriter `studioLabel` in uppercase through `StudioLabel`. All text styles, so Dynamic Type scales them
- **Layout**: a 170 pt sage band with the 150 pt cover overlapping a cream sheet with `CornerRadius.sheet` top corners and an outlined top edge, content capped at 560 pt. Category line, title, "by author", rating line, status pill with place, two outlined capsules side by side (stacked when they don't fit), a divider, then Synopsis, Your reading, Your review, Book info and Details
- **Status stays separate**: the status pill keeps its icon and word, so sage is never read as "finished"
