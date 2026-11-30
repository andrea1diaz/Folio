# Features

Folio is a personal EPUB reader for iPad. What works today:

- Import DRM-free EPUBs from the Files app or by opening one in Folio from the share sheet. A book already in the library is recognized and not added twice
- Each book shows its cover as a small 3D book with a spine in a color taken from the cover, and a gold ribbon while you are reading it
- Library with a Continue reading card, "Currently reading" (last opened first), "Recently added" (with See all past 12 books) and "Finished" rows, a section switcher (library, reading, finished, unread) and search by title or author inside the section. Shelves show how many books they hold
- Every cover has a status line: a progress bar and percent while reading, "Finished" with your stars, or "Unread"
- The slider button next to search sorts the library (title, author, date added, last opened, rating) and filters it by tag or mood (books with any of the chosen ones) or hides content warnings or spice levels, using the book data you already fetched. The filters that are on show as chips under the header, each with a remove button, and Clear all. VoiceOver reads the sort and how many filters are on. It also starts selecting
- Select several books to mark them finished or unread, or delete them, with a confirmation for the last two. Hold a book and choose Select to start
- Hold a book and choose Rename to change its title. The file is untouched and a blank title is ignored
- With a hardware keyboard in the library: Cmd-F searches, Cmd-I imports, Cmd-A selects everything while selecting, Esc ends selecting

- Tap a book's title (or hold the book) for its details. Hold a book to mark it finished or unread, or to delete it (with a confirmation). The details screen has its own sage, cream and brown look: the cover on a sage band, then a cream sheet with a category line, the title, author, the public rating, the status with your progress and time left, a Read button and a second button to mark it finished or rate it. Below come the synopsis from Fable, or Hardcover when Fable has none (Read more for long ones, or "No synopsis found"), your reading time and pace, your review, reading log, the book info and language and ISBN
- Drag EPUB files onto the library to import them
- Tap a book's cover to read it. The page turns by tapping the left or right edge, the middle shows or hides the controls, and Folio remembers where you stopped
- While reading, the bottom bar opens the table of contents, a search in the book (matches shown in context) and the reading settings: text size, page color (paper, sepia or night), one or two pages on a wide iPad, and Folio's own light, dark or system appearance
- With a hardware keyboard: arrows and space turn pages, Cmd-T contents, Cmd-F search, Cmd-comma settings, Cmd-W or Esc close the book
- Select text to highlight it in violet, blue, green or pink, tap a highlight to change its color, add a private comment, copy it or delete it. Highlights stay marked every time you open the book
- Bookmark a page with one tap, and tap again to remove it. Deleting a highlight or a bookmark can be undone for a few seconds
- The annotations panel lists the highlights (with comments) and bookmarks of the book in reading order, tap one to jump there. It exports them as a Markdown file through the share sheet
- More keys: Cmd-D bookmarks the page, Cmd-L opens annotations, Cmd-Shift-H highlights the selection. VoiceOver has "Highlight selection" and "Bookmark this page" actions on the reader
- When you reach the last page, or mark a book finished from the library, its details or the reader, Folio asks for a star rating (half stars allowed) and an optional private review, which you can skip. The book's details show your review and let you edit it. Each time you read a book again adds a line to its reading log with the dates, days and rating
- Opening a book's details asks Fable and Hardcover about it, every time: score and ratings count, spice, moods (from Hardcover, such as dark or tense, most voted first), tags and content warnings, each with its source and the date it was fetched, and a link to the source. What was stored shows at once while the lookup runs, and pulling the screen down asks again. Only the ISBN is sent, or the title and author to Open Library's search when the book has no ISBN. A source with nothing says "No data found", and when neither source found the book the Book info section is hidden. Searches use only the title before a subtitle or series. The first time a source finds the book, its title becomes the source's own title without the series ("Book title: extra info (series)" becomes "Book title", while "2001: A Space Odyssey" stays whole), and a later rename of yours is kept. When the sources can't be reached, the book info stays with a "Pull down to try again" card and the synopsis says so. When two sources name the same tag or mood, a "Sources agree" card shows it on top. Opened from the library, a mood or tag chip goes back to the library filtered by it. A Hardcover card without moods says "No moods found"
- The gear in the library header opens Settings, where the Hardcover token is saved in the Keychain
- The chart button in the library opens your reading stats: books finished, time reading, pages an hour, pages read, your streak of days in a row, days per book, average rating, time per month, the books you spent most time in (tap one for its details), books per month and a rating chart, for one year or all time. A page there is about 1,000 characters, the same at any text size
- Folio counts your reading time while a book is open and you're turning pages. A page left for more than 5 minutes counts as 5, so a book left open stops counting. Jumps from the contents or search don't count as pages read. Time is counted from the day this arrived, older books have none
- Under Continue reading, a "This week" card shows your time this week, a bar per day, your streak and the books finished this year. Tap it for the full stats
- The reader's top bar, the Continue reading card and a book's details show about how long the book still needs at your pace, once you've read 20 pages of it. Before that the details say how many pages to go. The details also show the time spent in it and your pace
- Closing a book after a minute or more shows "24 min, 8 pages read" for a few seconds
- Set a yearly goal in Settings, or from the stats screen, to see "8 of 20 books" in the library and a ring on the stats card
- Say "Continue reading in Folio" to open the book you were last reading, "Mark Fourth Wing as finished in Folio", or "How much is left in my book in Folio". The same three actions are in the Shortcuts app
- Folio is light by default, matching its cream design

Not built yet: widgets, the accessibility and performance passes and sync. See `docs/Roadmap.md`.
