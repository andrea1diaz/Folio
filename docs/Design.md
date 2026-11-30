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
- **Reader**: chrome hides on tap. Reader themes (paper, sepia, night) follow the same cream and brown family. Toolbar uses round cream buttons.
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
| `heroStart` / `heroEnd` | the stats hero card gradient, the only gradient, text on it is `ink` | peach `#F6D5C4` to gold `#F3DFA6` |
| `statusReading` / `statusFinished` / `statusUnread` | status pills, each with an icon | purple `#8E7BC4`, green `#5E9E6E`, blue-grey `#6F8BA8` |

Identity and status never mix: the cover shows what a book is, the status pill shows where you are with it. Status always has an icon or words.

Type, through tokens only: SF Rounded for titles, numbers, chips and capsule buttons (the references use a rounded display face), SF for body and captions. Sizes come from text styles so Dynamic Type works. Two weights, regular and semibold. Sentence case.

Shape: `CornerRadius` inner 12 and small 8 today (add card 20 and row 16 when a screen first needs them). Chips, pills and round buttons are capsules. No gradients except the hero card, no material in scroll views, no shadows inside scroll views.

## The 3D book cover (`BookCoverView`)

- The EPUB cover image fills the front face, clipped to a rounded rectangle.
- A bottom spine strip in the book's accent color, with a small ribbon in `bookmarkGold`. The accent color is **derived from the cover image once** at import (dominant color, stored on the book), never typed by hand.
- Cover downsampled once and cached. No cover: a flat color card with the title, in the derived color or a neutral.
- The ribbon doubles as a status cue: gold ribbon when bookmarked or in progress, hidden when unread.
- VoiceOver reads "Title, by Author, status", the ribbon is decorative.

## Accessibility notes

- Ink on cream and white on coral must hit 4.5:1 in light, dark and Increase Contrast. Coral text on cream usually fails, so use it for fills and icons, and use `ink` for text, except large author names if the contrast test passes.
- Category icons need labels. Round icon-only buttons (search, previous, next) need accessibility labels.
- Layout stacks at accessibility text sizes, the icon rail collapses to a menu on narrow widths.

## Library details

- **Book card**: cover, title, author, then the status line (a progress bar and percent while reading, an icon and word for finished or unread, a star and number for the rating). Inside a section that is one status the word is left out
- **Continue reading card**: flat `cardCream`, the cover, title, progress and a coral Resume capsule. It is not a hero, the stats card stays the one gradient
- **This week card**: flat `cardCream` under Continue reading, only in the plain library view. "This week" and a chevron, the week's time in `cardTitle`, the streak with a flame and the year's books (or "8 of 20") as labels with icons, seven `accentCoral` capsule bars at most 360 pt wide in all, empty days a thin `inkSoft` dash, "Today" named in words. Stacks at accessibility sizes. The whole card is one button
- **Goal ring**: on the stats hero only, an `accentCoral` arc on a `fieldCream` track, always beside the words "of 20" or "Goal reached"
- **Selecting**: a coral check on a covered ring in the cover's corner, and a `cardCream` bar along the bottom with capsule actions

## Studio look (book details)

A second direction taken from a book page reference (cover on a colored band, a rounded sheet rising under it, outlined capsule buttons) and a studio website reference (sage and cream, thin dark brown outlines, small uppercase typewriter labels on a marker, serif display). The book details screen uses it, other screens move to it one at a time.

- **Colors**: `studioSage` (band, main button, leading chip), `studioCream` (the sheet), `studioPaper` (outlined cards), `studioInk` and `studioInkSoft` (text and outlines), `studioRed` (the author line), `studioGold` (rating stars), `studioLilac` (the marker behind a section label). Each has a dark value and a contrast test. Red never sits on sage
- **Outlines**: 1.5 pt `studioInk` around cards, buttons and the strip, 1 pt around chips (`StudioStroke`, `studioCard()`, `studioPillLabel()`)
- **Type**: serif `studioTitle`, `studioHeading`, `studioNumber` and the italic `studioByline`, typewriter `studioLabel` in uppercase through `StudioLabel`. All text styles, so Dynamic Type scales them
- **Layout**: a 170 pt sage band with the 150 pt cover overlapping a cream sheet with `CornerRadius.sheet` top corners and an outlined top edge, content capped at 560 pt. Category line, title, "by author", rating line, status pill with place, two outlined capsules side by side (stacked when they don't fit), a divider, then Synopsis, Your reading, Your review, Book info and Details
- **Status stays separate**: the status pill keeps its icon and word, so sage is never read as "finished"
