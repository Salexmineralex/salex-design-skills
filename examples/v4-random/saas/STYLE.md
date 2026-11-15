# Style: Symphysis

> One number at poster size, the miss distance, for the engineer awake at 3am.

## Idea
Symphysis tells a small satellite operator when two orbiters will pass close, the point where their paths grow together, and how many metres apart they will be. It is for the one flight-dynamics engineer at a twelve-satellite company who gets the warning at 3am and decides whether to burn. The tension: the danger is a single number read half awake, and the category sells it with a glowing globe. The why-reviewer ran as the same writer, one decision at a time.

## Principles
- The number is the picture.
- Calm ground, one loud color.
- A call to make, not a dashboard to explore.
- Read from across a dark room.

## Signature
Miss distance: the first screen is the number of metres, 212, set in Futura Bold at 400px in sodium yellow on night blue, with the pair and the time in one line beneath. Display is twenty times body. There is no picture and no globe. Remove the number and the page is a table.

## Decisions

### D1. Planetarium night with one sodium lamp
- **Decision:** Ground #0b1026, star white #f2f4fb for text, sodium #ffb627 only for the number, the burn calls and the action, dim #9aa6cf for labels, row #161d3d behind every other table row.
- **Why:** the owner wants it dark and calm like a planetarium dome before the show, because at 3am the page must not add alarm; one sodium yellow is then the only thing that asks for attention, and it marks the decision.
- **Instead of:** an alert red on black, which would make every approach feel like an emergency and train the engineer to ignore it.
- **Breaks if removed:** the number loses its one color and the table its calls.
- **Trade-off:** yellow cannot also mean "safe", so safe rows stay white.
- **Source:** user answer Q3
- **Reviewed:** kept (Q3)

### D2. Futura at poster scale
- **Decision:** Futura Bold for the number, headings and calls; Futura Medium for sentences and table cells. Sizes 20px, 28px, 48px, 176px and 400px. No monospace, even for figures.
- **Why:** the owner asked for loud and graphic because one number has to be read from across a dark room, and a geometric face at 400px makes 212 a shape the eye catches before it reads it.
- **Instead of:** a monospace dashboard figure at 48px, which looks precise and is unreadable from the bed.
- **Breaks if removed:** the miss distance becomes a cell in the table.
- **Trade-off:** Futura's round figures are less exact at small sizes, so table figures are 20px, never smaller.
- **Source:** user answer Q2
- **Reviewed:** kept (Q2)

### D3. Layout: a type poster, then the table, then the sign-up
- **Decision:** one column. The first screen is the number alone with its one-line caption and the action under it. Below it, the table of the next six approaches, with a call for each. Then two sentences on what it will not do, then a one-field sign-up for the 03:00 list. On a phone the table reflows: each approach is a block of label and value pairs. Not a split hero, no picture column.
- **Why:** the direction the owner picked puts the one call first and the context after; a poster first screen means the engineer has the decision before scrolling, and the table below is where they check that the next one is not worse.
- **Instead of:** a split hero with a globe beside the copy over two prose sections, the skeleton every earlier sample used.
- **Breaks if removed:** the number shares the screen with a picture and loses half its size.
- **Trade-off:** the sign-up is three screens down; this page is for the night, not for selling.
- **Source:** user answer Q6
- **Reviewed:** kept (Q6)

### D4. Type only
- **Decision:** no image, drawing, globe, orbit line or icon. The number, the words and the table are the whole page.
- **Why:** the owner chose type only because an orbit render lies about scale, which is the very thing the engineer has to judge, and the number is the honest picture of the danger.
- **Instead of:** an orbit diagram behind the number.
- **Breaks if removed:** a drawing would claim a geometry the service does not show.
- **Trade-off:** the page explains nothing about orbits to a visitor; it is not for them.
- **Source:** user answer Q4
- **Reviewed:** kept (Q4)

### D5. No globe, no gradient, no glowing cards
- **Decision:** no gradients, no glow or shadow, no rounded cards, no astronaut. Table rows are flat bands.
- **Why:** the owner named those as what they would hate, because that dress is every space startup's and none of it helps someone deciding whether to burn.
- **Instead of:** three glowing feature cards under a gradient headline.
- **Breaks if removed:** the page becomes the category default.
- **Trade-off:** it looks spare to a buyer browsing in daylight.
- **Source:** user answer Q5
- **Reviewed:** kept (Q5)

### D6. Written for 3am
- **Decision:** times in UTC, the two objects by name, the miss distance in metres, a chance as one in so many, and a call: burn or watch. Sentences are one line where they can be.
- **Why:** the engineer is half awake and alone; they need the pair, the time and the call without converting anything, and anything longer waits for the day shift.
- **Instead of:** "Advanced collision intelligence for modern constellations."
- **Breaks if removed:** the page is a pitch, not a warning.
- **Trade-off:** the language is blunt.
- **Source:** user answer Q1
- **Reviewed:** kept (Q1)

### D7. The action under the number
- **Decision:** "Open Thursday's pair" is a sodium block with night-blue text, 48px tall, directly under the caption. The sign-up button uses the same block. Focus is a 3px sodium outline offset from the block.
- **Why:** the only thing to do at 3am is open the pair and decide, so the act sits where the eyes already are, under the number.
- **Instead of:** a "Request demo" link in the header.
- **Breaks if removed:** the warning has no way into the detail.
- **Trade-off:** the sign-up looks like the same act, though it is a different one.
- **Source:** user answer Q1
- **Reviewed:** kept (Q1)

## Assumptions
- **A1:** Theme words cytasters, orbiters, symphyses, from https://random-word-api.herokuapp.com/word?number=9 on 2026-11-15, words four to six in order.
- **A2:** Satellite names, the fragment and the numbers are invented for the sample.

## Questions asked
- **Q1:** Who is this for, at the moment they care? Answer: the one flight-dynamics engineer at a twelve-satellite company, at 3am, deciding whether to burn. Answered by the owner's assistant at the owner's request. Why: that is the only moment the service matters.
- **Q2:** Type character? Options shown as samples: editorial and serious, technical and precise, warm and handmade, loud and graphic, or I don't know, you decide. Answer: loud and graphic. Answered by the owner's assistant at the owner's request. Why: one number has to be read from across a dark room.
- **Q3:** Color vibe? Light or dark, calm or intense, and an object, place or era that evokes it. Answer: dark and calm, a planetarium dome before the show, deep night blue with one sodium-yellow lamp. Answered by the owner's assistant at the owner's request. Why: at 3am the page should not add alarm.
- **Q4:** Imagery? Photos, illustration, type only, or a big product. Answer: type only. Answered by the owner's assistant at the owner's request. Why: an orbit render lies about scale.
- **Q5:** What would you hate to see? Answer: a spinning 3D globe, purple-to-pink gradients, glowing dashboard cards, an astronaut photo. Answered by the owner's assistant at the owner's request. Why: none of it helps at 3am.
- **Q6:** Which direction? Answer: Miss distance. Answered by the owner's assistant at the owner's request. Why: Ray chart needed a legend, and Logbook was calm enough to sleep through.

## Tokens
```css
:root {
  --color-night: #0b1026; /* D1 */
  --color-star: #f2f4fb; /* D1 */
  --color-sodium: #ffb627; /* D1 */
  --color-dim: #9aa6cf; /* D1 */
  --color-row: #161d3d; /* D1 */
  --font-poster: Futura, "Avenir Next", sans-serif; /* D2 */
  --text-body: 20px; /* D2 */
  --text-caption: 28px; /* D2 */
  --text-head: 48px; /* D2 */
  --text-number-phone: 176px; /* D2 */
  --text-number: 400px; /* D2 */
  --space-1: 8px; /* D3 */
  --space-2: 16px; /* D3 */
  --space-3: 24px; /* D3 */
  --space-4: 40px; /* D3 */
  --space-5: 80px; /* D3 */
}
```
