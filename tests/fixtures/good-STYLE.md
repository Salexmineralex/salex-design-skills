# Style: Harbor Tide

> A harbor master's almanac: plain, exact, trusted at dawn.

## Idea
Tide tables for working harbors, read by skippers at dawn. The tension: it must feel as old and trusted as an almanac, yet be fast on a phone in the rain.

## Principles
- Exact, not decorated.

## Signature
A bookish serif on warm paper, like a printed almanac, with one coral action the colour of a harbor buoy. Display type is clearly larger than the tables. Charts and marks stay whole; they are not cropped to silence overflow.

## Decisions

### D1. Serif text on warm paper
- **Decision:** Lora on sand #f6efe3 with navy ink #12304a; Lora ships with the page as fonts/lora-latin.woff2 (SIL OFL 1.1, fonts/OFL.txt), falling back to Georgia, then serif.
- **Why:** skippers trust printed almanacs, and a bookish serif on paper carries that trust while staying legible in low dawn light; shipping the file means the same serif on every phone, and Georgia is the nearest serif a slow connection shows first.
- **Instead of:** a neutral sans on white, which would read as one more weather app and lose the almanac's trust.
- **Breaks if removed:** the page stops feeling like a reference skippers already rely on.
- **Trade-off:** less compact than a sans, so tables take more room.
- **Source:** brief
- **Reviewed:** kept

### D2. One coral action, with quiet greys
- **Decision:** coral #c8412b for the one action; muted text #6b5f4c; white on coral.
- **Why:** coral matches harbor buoys, so the single action stands out at a glance when hands are busy on deck.
- **Instead of:** several accent colors, which would make skippers hunt for the action.
- **Breaks if removed:** the main action blends into the table.
- **Trade-off:** no color left for categories.
- **Source:** brief
- **Reviewed:** kept

### D3. Layout: one column in almanac order
- **Decision:** a single column, headline, then the action, then the harbor picture, then the note, at every width.
- **Why:** a skipper reads an almanac top to bottom with one thumb, so one column keeps the order the same on deck and at the desk.
- **Instead of:** a split hero, which reorders itself on a phone and hides the action under the picture.
- **Breaks if removed:** the reading order changes between the phone and the desk.
- **Trade-off:** wide screens carry empty space to the right.
- **Source:** brief
- **Reviewed:** kept

## Tokens
```css
:root {
  --color-ink: #12304a; /* D1 */
  --color-paper: #f6efe3; /* D1 */
  --color-action: #c8412b; /* D2 */
  --color-muted: #6b5f4c; /* D2 */
  --color-white: #ffffff; /* D2 */
  --color-rule: #d9cdb6; /* D2 */
  --font-text: Lora, Georgia, serif; /* D1 */
}
```
