# Style: Rackside

> A club night in a dim church hall: maple tiles on the table, the standings on the wall.

## Idea
Rackside runs a Scrabble club's tournament night: check-in, divisions by rating, pairings each round, results, standings, and full-screen slides on the hall's projector. It is for the club director at a trestle table with a laptop and forty people waiting for the next pairing. The tension is a quiet game of small wooden tiles run for a room that must read a slide from the back row: the page has to be loud enough for the hall and calm enough for the players. The why-reviewer ran as the same writer, one decision at a time.

## Principles
- The hall reads it, not the laptop.
- Tiles are the type; nothing else is decoration.
- One bright thing per screen: the tiles, or the slide.
- Legible before loud: the standings beat the logo.

## Signature
Tile poster: the first screen spells RACKSIDE in eight drawn maple tiles with their point values, standing on two wooden racks, RACK over SIDE, on the dark of the hall. Display sits far above body: tile letters at 96px against 18px text at 1440, 52px on a phone. Under it, the projector slide the hall sees is shown at full width, in the beam's warm white, as the product. The tiles are whole; none is cut by the edge.

## Decisions

### D1. Bricolage Grotesque for the hall, Atkinson Hyperlegible for the back row
- **Decision:** Bricolage Grotesque at weight 800 for the tile letters, headings and the price; Atkinson Hyperlegible for sentences, the slide and the standings. Both ship with the page: Bricolage Grotesque as fonts/bricolage-normal-400-800.woff2 (SIL OFL 1.1, fonts/OFL-bricolage.txt), Atkinson Hyperlegible as fonts/atkinson-normal-400.woff2 and fonts/atkinson-normal-700.woff2 (SIL OFL 1.1, fonts/OFL-atkinson.txt). Bricolage falls back to Arial Black, then sans-serif; Atkinson to Verdana, then sans-serif. Sizes 15px, 18px, 22px, 28px, 40px, 52px and 96px.
- **Why:** the owner wants loud and graphic for the name and standings that read from the back row for players who forgot their glasses; Bricolage's heavy, slightly irregular letters look cut like tile letters, and Atkinson Hyperlegible was drawn for low-vision readers, with distinct shapes for 1, l and I, which a projected list of names and scores needs. Shipping both files keeps the slide the same on the hall's laptop, whatever it runs; Verdana is the fallback because it shares the wide, open letters.
- **Instead of:** a neutral system sans, which on a projector at the back of a hall is a grey blur, or a serif, whose thin strokes vanish in the beam.
- **Breaks if removed:** the tiles become boxes with letters in them, and the standings stop being readable from the back.
- **Trade-off:** two families and about 100 KB of fonts; Bricolage is too loud for anything longer than a heading.
- **Source:** user answer Q2
- **Reviewed:** kept (Q2)

### D2. A dim hall with the projector on
- **Decision:** ground hall #14161f, raised panel #1f2230, beam #f4f1e8 for text and the slide, note #a9adbd, maple #e7c27d for tiles with tile ink #1b1712, tile edge #b88f4a under each tile, signal orange #ff7a45 for the one action with hall text on it, rule #2c3042. Contrast: beam on hall 16.0:1, note on hall 8.1:1, note on panel 7.1:1, tile ink on maple 10.5:1, hall on signal 7.0:1.
- **Why:** the owner set the color in a church hall with the lights down and the projector on; the dark ground makes the tiles and the slide the brightest things on the screen, the way the beam is the brightest thing in that room, so the eye goes where the players' eyes go.
- **Instead of:** a red and blue premium-square board, the cliché of every Scrabble site, or white SaaS chrome, which would put the page in the office instead of the hall.
- **Breaks if removed:** the slide stops looking like light on a wall and becomes one more white card.
- **Trade-off:** a dark page; the explanatory copy stays short.
- **Source:** user answer Q3
- **Reviewed:** kept (Q3)

### D3. Type only: the tiles as the type, the slide as the product
- **Decision:** no photographs and no illustrations. The only drawn things are the tiles (maple squares, 6px radius, a 6px edge in #b88f4a beneath, letter centred, point value small at the lower right), the two racks they stand on (a bar in #b88f4a behind the foot of each row), and the projector slide, built in HTML at 16:9 in beam white with the pairings of one round. The slide's names and scores are marked as a sample.
- **Why:** the owner asked for type only, with the tiles as the type and the slide as the product, because every Scrabble site uses the same overhead board photo and a row of tiles says the game at a glance; showing the actual slide is what tells a director what the hall will see.
- **Instead of:** a photograph of a board from above, or a laptop mock-up with a dashboard in it.
- **Breaks if removed:** the page is a name on a dark ground with nothing to recognise the game by.
- **Trade-off:** the sample slide is invented data, and the page says so.
- **Source:** user answer Q4
- **Reviewed:** kept (Q4)

### D4. Layout: tile poster, the slide, the standings, one price
- **Decision:** one column. First the tile poster: the name in tiles, a one-line description, and the action. Then the slide at full column width, 16:9, with a one-line note under it. Then the standings of one division as a table numbered by rank: rank, player, won, lost, spread and next table at 1440; on a phone it is reduced to rank, player and won–lost, and the spread and next table are dropped, because a player checking a phone between rounds wants their place and record. Then a single price line and the action again. Not a split hero.
- **Why:** the director decides in the pause between rounds, so the page shows the two things the hall will see, the slide and the standings, in the order the evening produces them; the standings are numbered because the rank is the information, and the phone table is reduced, not scrolled sideways (owner taste W3).
- **Instead of:** a split hero with copy beside a screenshot over two prose sections (owner taste H2), or three feature cards.
- **Breaks if removed:** the page explains the product instead of showing the room.
- **Trade-off:** no feature list; what the slide doesn't show, the page doesn't say.
- **Source:** user answer Q1
- **Reviewed:** kept (Q1)

### D5. The division label is the page's one eyebrow
- **Decision:** a small capitals label, "Division A", in Atkinson 700 at 15px, letter-spaced 0.08em, in maple, sits over the standings heading, and the same label heads the slide. It appears nowhere else.
- **Why:** the owner kept this one eyebrow against the taste file's rule because it is what the director reads out and what players look for before their own name; in this room the label is the information that sorts forty people into the right table.
- **Instead of:** no label, which on a club night means players reading the wrong division's pairings.
- **Breaks if removed:** the standings lose the one word players scan for.
- **Trade-off:** an eyebrow on a page whose owner dislikes them; it has to stay the only one.
- **Source:** user answer Q5
- **Reviewed:** kept (Q5)

### D6. One signal-orange action
- **Decision:** one filled action per screen in signal orange #ff7a45 with hall text, Atkinson 700 at 18px, 48px tall, 6px radius like a tile; links elsewhere are beam white and underlined. Focus: a 3px beam outline, 3px out. Hover lightens the fill to #ff9466.
- **Why:** the orange is the only color in the hall that is neither tile nor beam, so the one thing to press can't be mistaken for part of the game.
- **Instead of:** a maple button, which would read as one more tile.
- **Breaks if removed:** the action disappears among the tiles.
- **Trade-off:** orange appears once per screen and nowhere else.
- **Source:** handbook components
- **Reviewed:** kept

## Assumptions
- **A1:** Theme words subdepartment, slides, scrabblers, from https://random-word-api.herokuapp.com/word?number=9 on 2026-11-20, words four to six in order.
- **A2:** Swiss and King of the Hill are real Scrabble pairing methods; tile values are the standard English set. Names and results on the page are invented.

## Questions asked
- **Q1:** Who is this for, at the moment they care? Answer: the club director at a church-hall tournament night, laptop on a trestle table, forty people waiting for the next pairing. Answered by the owner's assistant at the owner's request. Why: the moment that decides it is the pause between rounds.
- **Q2:** Type character? Options shown as samples: editorial and serious, technical and precise, warm and handmade, loud and graphic, or I don't know, you decide. Answer: loud and graphic for the name, with standings that read from the back row for players who forgot their glasses. Answered by the owner's assistant at the owner's request. Why: the hall is the screen this product is judged on.
- **Q3:** Color vibe? Light or dark, calm or intense, and an object, place or era that evokes it. Answer: dark and warm, a church hall with the lights down and the projector on, the beam's warm white, maple tiles. Answered by the owner's assistant at the owner's request. Why: the slide is the brightest thing in that room.
- **Q4:** Imagery? Photos, illustration, type only, or a big product. Answer: type only, with the tiles as the type and the slide as the product; no photographs of boards. Answered by the owner's assistant at the owner's request. Why: every Scrabble site uses the same board photo.
- **Q5:** Your taste file hates eyebrow labels (H3). Clubs announce "Division A" above each table. Keep that label here? Answer: yes, over each division's standings and nowhere else. Answered by the owner's assistant at the owner's request. Why: in this room the label is information, not decoration.
- **Q6:** Which direction? Answer: Tile poster. Answered by the owner's assistant at the owner's request. Why: Projector beam had no name, and Score sheet was the paper document.

## Owner taste
- **H3:** Eyebrow labels over headings. Why: a small capitals word over every heading announces instead of saying anything the heading doesn't. Match: `eyebrow|kicker|overline` (2026-11-15, v4 review)
- **W3:** Tables that fit a phone. Why: Symphysis's comparison table was a sideways scroll on a phone. (2026-11-15, v4 review)

## Tokens
```css
:root {
  --font-display: "Bricolage Grotesque", "Arial Black", sans-serif; /* D1 */
  --font-text: "Atkinson Hyperlegible", Verdana, sans-serif; /* D1 */
  --text-label: 15px; /* D1 */
  --text-body: 18px; /* D1 */
  --text-lead: 22px; /* D1 */
  --text-slide: 28px; /* D1 */
  --text-head: 40px; /* D1 */
  --text-tile-phone: 52px; /* D1 */
  --text-tile: 96px; /* D1 */
  --color-hall: #14161f; /* D2 */
  --color-panel: #1f2230; /* D2 */
  --color-beam: #f4f1e8; /* D2 */
  --color-note: #a9adbd; /* D2 */
  --color-maple: #e7c27d; /* D2 */
  --color-tile-ink: #1b1712; /* D2 */
  --color-tile-edge: #b88f4a; /* D2 */
  --color-signal: #ff7a45; /* D2 */
  --color-signal-hover: #ff9466; /* D6 */
  --color-rule: #2c3042; /* D2 */
  --radius-tile: 6px; /* D3 */
  --space-1: 8px; /* D4 */
  --space-2: 16px; /* D4 */
  --space-3: 24px; /* D4 */
  --space-4: 40px; /* D4 */
  --space-5: 64px; /* D4 */
  --space-6: 96px; /* D4 */
}
```
