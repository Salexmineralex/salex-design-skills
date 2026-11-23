# Style: Carbo

> A dealer's catalogue plate on black cloth: one real old volume at a time, then the next.

## Idea
Carbo sells second-hand belles-lettres, the essays of Lamb, Hazlitt, Emerson, Montaigne and Woolf, in old editions, in three echelons: one volume, a run of five chosen for you, and a standing order of one a month. It is for a reader who already owns these essayists in paperback and wants one in the edition its first readers held, choosing on a phone on the train home. The tension is an old, slow object sold through a small, fast screen: the book has to look like something you could hold, and the echelons have to read as a reading order, not a price ladder. The why-reviewer ran as the same writer, one decision at a time.

## Principles
- The volume, not a thumbnail of it.
- A reading order, not a price ladder.
- Black cloth and worn gilt, with nothing else bright.
- The dealer talks in italics; the facts stand upright.

## Signature
Dealer's plate: the first screen is the name Carbo set enormous in Instrument Serif, and under it one real photograph of old volumes, whole, mounted on a pale mat like a catalogue plate on charcoal. The plate is the brightest thing on the page and stands well off the dark ground. Display sits far above body: 168px against 18px at 1440, 88px against 18px on a phone. The photograph is never cropped to fit; its mat shrinks instead. Below it the echelons run as one sentence of three steps, and the shelf lists the five volumes.

## Decisions

### D1. Instrument Serif over Newsreader, shipped with the page
- **Decision:** Instrument Serif for the name, headings and the dealer's italic notes; Newsreader for sentences, facts, prices and actions. Both ship with the page: Instrument Serif as fonts/instrument-serif-normal-400.woff2 and fonts/instrument-serif-italic-400.woff2 (SIL OFL 1.1, fonts/OFL-instrument-serif.txt), Newsreader as fonts/newsreader-normal-400-600.woff2 (SIL OFL 1.1, fonts/OFL-newsreader.txt). Both fall back to Georgia, then serif. Sizes 15px, 18px, 22px, 28px, 40px, 88px and 168px. No monospace.
- **Why:** the owner chose editorial and serious with an italic like a pencil note in the margin; Instrument Serif's narrow, high-contrast italic is that note, and Newsreader is cut for reading at small sizes, so the prices and conditions stay legible on a phone on a train. Shipping both files means the reader on Android sees the same plate as the one on a Mac; Georgia is the fallback because its wide serif keeps the line lengths close while the files load.
- **Instead of:** Didot over Charter, which only exist on a Mac and turned the v4 pages into different pages elsewhere (owner taste H5).
- **Breaks if removed:** the italics lose their voice and the page looks like any shop's serif.
- **Trade-off:** about 160 KB of fonts before the first plate draws; Instrument Serif has one weight, so headings can't get bolder, only bigger.
- **Source:** user answer Q2
- **Reviewed:** kept (Q2)

### D2. Black cloth under a reading lamp
- **Decision:** ground charcoal #161412, raised band #221f1b, bone ink #eee6d4, note #b3a891, worn gilt #c9a25a for the one action with charcoal text on it, plate mat #f3f1ec around photographs, rule #3a342d. Contrast: bone on charcoal 14.8:1, note on charcoal 7.8:1, note on the raised band 7.0:1, charcoal on gilt 7.7:1.
- **Why:** the owner set the color at night, black cloth under a lamp with the gilt worn off the spine, which is when this reader buys; the dark ground makes the pale plate the brightest thing on the screen, so the volume is what the eye lands on first.
- **Instead of:** warm paper with brown ink, the document default the owner hates (owner taste H1), where a photograph of old paper would melt into the page.
- **Breaks if removed:** the photograph's own white ground becomes the page and the plate disappears.
- **Trade-off:** a dark page is harder to read long passages on; the copy stays short.
- **Source:** user answer Q3
- **Reviewed:** kept (Q3)

### D3. Photographs of real volumes, on a plate
- **Decision:** real photographs of old volumes, downloaded into photos/ and credited under Photo credits. Each sits whole on a 12px plate mat #f3f1ec (8px on a phone), never cropped, with the credit in 15px note color beneath. The hero plate is up to 760px wide at 1440 and the full column on a phone.
- **Why:** the owner wants photographs because the edges, marbled boards and worn gilt are the reason to buy an old copy and only a photo shows them; the mat makes each photo a catalogue plate, which says "this kind of volume" honestly, since these are not the listed copies.
- **Instead of:** drawn books, which the owner's taste file calls a stand-in for a photo nobody took (owner taste W1), or full-bleed mood photos, which hide the object in the dark.
- **Breaks if removed:** the page is type on black, and the reader can't see what makes an old copy worth more than the paperback.
- **Trade-off:** the photos are of the kind of book, not the copy for sale; the page says so.
- **Source:** user answer Q4
- **Reviewed:** kept (Q4)

### D4. Layout: product stage, the reading order, then the shelf
- **Decision:** one centred column. First the stage: the name, then the hero plate, then one line with the price range and the action. Then the three echelons as one reading order across the width: one volume, then a run of five, then one a month, joined by the italic word "then", with no cards, no tiers and no numbers. Then the shelf: a table of the five volumes with author, title, first edition, condition and price; on a phone each row becomes a card of its own, author and title first, the rest as lines beneath. Then a band with the standing order beside a second photograph, stacked on a phone. Not a split hero.
- **Why:** the owner wants the echelons to read as a reading order, start with one and want the next, so they sit in one line joined by "then" rather than three priced boxes; the shelf becomes cards on a phone because a five-column table on 375px would be a sideways scroll on the train (owner taste W3).
- **Instead of:** three Basic / Pro / Premium cards, which the owner ruled out for this shop, or a split hero over two prose sections (owner taste H2).
- **Breaks if removed:** the echelons become an upsell and the shelf is unreadable on a phone.
- **Trade-off:** no side-by-side comparison of the three ways to buy; the shelf takes a long scroll on a phone.
- **Source:** user answer Q5
- **Reviewed:** kept (Q5)

### D5. One gilt action, underlined links
- **Decision:** one filled action per screen in gilt #c9a25a with charcoal text, 48px tall, 4px radius, set in Newsreader 18px; every other link is bone, underlined. Focus: a 3px bone outline 3px out. Hover darkens the gilt to #b08a45.
- **Why:** the reader is deciding on one volume, so one gilt action is the only bright mark besides the plate; underlined links keep the rest of the page reading as text.
- **Instead of:** outlined pills in several colors, which turn the page into a dashboard (owner taste H4).
- **Breaks if removed:** the action blends into the dark or competes with the plate.
- **Trade-off:** a second action on a screen has to be a link.
- **Source:** handbook components
- **Reviewed:** kept

### D6. Voice: the dealer's italic, the facts upright
- **Decision:** headings and the dealer's remarks in Instrument Serif italic; facts, years, conditions and prices upright in Newsreader. The copy claims only what the brief's Facts list: titles, first-edition years, prices, the run of five at €110, the standing order at €22 a month, wrapping and the 14-day return. The page says the photographs show the kind of volume, not the listed copy, and that the prices are for the sample.
- **Why:** the owner chose an italic like a pencil note, so the italic is where the dealer speaks and the upright is what can be checked; a reader who knows these books will check.
- **Instead of:** "rare", "pristine", "investment-grade", claims nobody supplied.
- **Breaks if removed:** the page starts selling adjectives instead of volumes.
- **Trade-off:** little room for persuasion.
- **Source:** user answer Q2
- **Reviewed:** kept (Q2)

## Photo credits
- old-books-stack.jpg: four old leather-bound books, stacked, by Ch. Maderthoner, CC0, https://commons.wikimedia.org/wiki/File:Old_Books_02.JPG
- bookshop-stacks.jpg: a narrow aisle between towers of old books, by Eli Francis (Unsplash), CC0, https://commons.wikimedia.org/wiki/File:Old_books_(Unsplash).jpg
## Assumptions
- **A1:** Theme words echelon, carbo, belletrists, from https://random-word-api.herokuapp.com/word?number=9 on 2026-11-20, first three in order. Carbo is read as Latin for charcoal.
- **A2:** Titles and first-edition years are public facts; prices and conditions are invented for the sample, and the page says so.

## Questions asked
- **Q1:** Who is this for, at the moment they care? Answer: a reader who owns the essayists in paperback and wants one in the edition its first readers held, choosing on a phone on the train home. Answered by the owner's assistant at the owner's request. Why: that reader knows the text, so the page sells the object, on a phone.
- **Q2:** Type character? Options shown as samples: editorial and serious, technical and precise, warm and handmade, loud and graphic, or I don't know, you decide. Answer: editorial and serious, with an italic like a pencil note in the margin. Answered by the owner's assistant at the owner's request. Why: these are books people annotate.
- **Q3:** Color vibe? Light or dark, calm or intense, and an object, place or era that evokes it. Answer: dark and calm, black cloth under a reading lamp with the gilt worn off the spine. Answered by the owner's assistant at the owner's request. Why: that is the shelf at night, when this reader buys.
- **Q4:** Imagery? Photos, illustration, type only, or a big product. Answer: photographs of real volumes, whole, on a plain ground, like a dealer's catalogue plate. Answered by the owner's assistant at the owner's request. Why: the edges, boards and gilt are the reason to buy an old copy.
- **Q5:** The three echelons: a price ladder or a reading order? Answer: a reading order, one then five then one a month; never Basic / Pro / Premium cards. Answered by the owner's assistant at the owner's request. Why: nobody upgrades a book; you read one and want the next.
- **Q6:** Which direction? Answer: Dealer's plate. Answered by the owner's assistant at the owner's request. Why: Reading lamp hid the book, Catalogue had no picture big enough.

## Owner taste
- **H5:** Fonts that only exist on a Mac. Why: the page I opened on Linux was a different page, with labels cut off. (2026-11-15, v4 review)
- **W1:** Real photographs when the product is a real, physical thing. Why: a drawing of a real object reads as a stand-in for a photo nobody took. (2026-11-15, v4 review)
- **W3:** Tables that fit a phone. Why: Symphysis's comparison table was a sideways scroll on a phone. (2026-11-15, v4 review)

## Tokens
```css
:root {
  --font-display: "Instrument Serif", Georgia, serif; /* D1 */
  --font-text: Newsreader, Georgia, serif; /* D1 */
  --text-small: 15px; /* D1 */
  --text-body: 18px; /* D1 */
  --text-lead: 22px; /* D1 */
  --text-price: 28px; /* D1 */
  --text-head: 40px; /* D1 */
  --text-name-phone: 88px; /* D1 */
  --text-name: 168px; /* D1 */
  --color-ground: #161412; /* D2 */
  --color-band: #221f1b; /* D2 */
  --color-ink: #eee6d4; /* D2 */
  --color-note: #b3a891; /* D2 */
  --color-gilt: #c9a25a; /* D2 */
  --color-gilt-hover: #b08a45; /* D5 */
  --color-mat: #f3f1ec; /* D3 */
  --color-rule: #3a342d; /* D2 */
  --mat: 12px; /* D3 */
  --mat-phone: 8px; /* D3 */
  --space-1: 8px; /* D4 */
  --space-2: 16px; /* D4 */
  --space-3: 24px; /* D4 */
  --space-4: 40px; /* D4 */
  --space-5: 64px; /* D4 */
  --space-6: 96px; /* D4 */
}
```
