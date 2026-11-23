# Style: Trailing

> A routed trail sign standing in a real trail: the record of what the ground took, not who took it.

## Idea
Trailing is an app for volunteer trail stewards. On a work day they log damage, most of it shortcuts cut across switchbacks, with a photo, the segment, the kind of damage and its length; the app prints a waterproof sticker tag for the nearest post so the next steward can scan it and find the record. It is for a steward on a Saturday work day, gloves on, phone in a chest pocket, no signal past the trailhead. The tension is a job done in mud for a record exact enough to plan repairs from, and a product built around a bad habit that must never shame anyone. The why-reviewer ran as the same writer, one decision at a time.

## Principles
- The ground, not the hiker.
- Signs, not screens: show the trail, then the record.
- Exact enough to plan from, plain enough to read in the rain.
- Orange marks what needs doing, as flagging tape does.

## Signature
Trail sign: the first screen is a real photograph of a trail, full-bleed, with the name TRAILING routed in cream into a brown trail sign standing at its lower left, as a sign would at a trailhead. Display sits far above body: 120px against 18px at 1440, 56px on a phone. Below, one log entry and the sticker tag it printed are shown at working size, then the season's log. No phone frame anywhere.

## Decisions

### D1. Overpass, the trail-sign letter, shipped with the page
- **Decision:** Overpass for everything: weight 800 for the sign, headings and tag code, 400 for text. It ships with the page as fonts/overpass-normal-400-800.woff2 (SIL OFL 1.1, fonts/OFL-overpass.txt), falling back to Arial, then sans-serif. Sizes 15px, 18px, 22px, 28px, 44px, 56px and 120px.
- **Why:** the owner asked for the routed letters of a forest-service trail sign; Overpass is drawn from Highway Gothic, the letter of North American road and park signs, which stewards already read at a glance outdoors, so the name on the sign and the codes on the tag look like they belong on a post. Shipping the file keeps the sign the same on the cheap Android phones most volunteers carry; Arial is the fallback because its widths are close enough that the sign doesn't overflow while the file loads.
- **Instead of:** DIN Condensed, which reads as signage too but exists only on Macs (owner taste H5).
- **Breaks if removed:** the sign stops looking routed and the tag looks like a label printer's default.
- **Trade-off:** one family; hierarchy comes from size and weight only.
- **Source:** user answer Q2
- **Reviewed:** kept (Q2)

### D2. Routed cream, sign brown and flagging-tape orange
- **Decision:** ground cream #f1e6cc, card #fbf5e6, ink and sign brown #3b2a1e, note #6b5644, rule #d2c3a2, sign edge #6b5644, flagging orange #ff6a13 for the one action and for the marks on the tag, with dark ink #1c140e on orange. Contrast: brown on cream 11.0:1, cream on brown 11.0:1, note on cream 5.6:1, dark ink on orange 6.3:1. Orange is never used for text.
- **Why:** the owner set the color in the stewards' own kit, routed cream letters on a brown sign and orange flagging tape; stewards already tie orange tape where something needs doing, so orange on the page means the same thing: the action and the mark on the tag.
- **Instead of:** fitness-app green and gradients, which would make volunteer work a workout.
- **Breaks if removed:** the sign is a brown box and the action has no reason to be the color it is.
- **Trade-off:** orange fails as text on cream (4.2:1), so it only fills.
- **Source:** user answer Q3
- **Reviewed:** kept (Q3)

### D3. Documentary photographs of real trails and repairs
- **Decision:** real photographs, downloaded into photos/ and credited under Photo credits: a trail across open ground as the full-bleed hero, cropped only to the frame's width; a gabion repair beside a trail and a historic trail crew at work shown whole, with a one-line caption saying where each is. No mood shots, no people's faces as the subject, no phone frames.
- **Why:** the owner asked for photographs of real trails, damage and repair, because stewards know what this work looks like and a drawing would read as a brochure; documentary captions say where each picture is, so nobody mistakes them for this app's users.
- **Instead of:** a phone mock-up as the hero, which the owner added to the taste file in this brief (owner taste H6).
- **Breaks if removed:** the page has no trail on it, only an app.
- **Trade-off:** the photographs aren't of damage logged with the app; the captions say so.
- **Source:** user answer Q4
- **Reviewed:** kept (Q4)

### D4. Layout: the sign in the photograph, the entry and its tag, the season's log
- **Decision:** first the full-bleed photograph, 80% of the first viewport tall, with the sign at its lower left and one line and the action under the photograph. Then one log entry as a card beside the sticker tag it printed, stacked on a phone. Then the season's log: a table of segment, damage, length, logged and state at 1440; on a phone each row becomes a card with the segment as its title and the rest beneath. Then the trail crew photograph with what stewards did before an app. Then the price line and the action again. Not a split hero.
- **Why:** the steward decides by seeing the trail first and the record second, in that order, and the season's log turns into cards on a phone because a five-column table is a sideways scroll in a chest pocket (owner taste W3).
- **Instead of:** a split hero with a phone screenshot beside the copy (owner taste H2 and H6).
- **Breaks if removed:** the app is explained, not shown.
- **Trade-off:** the first screen spends most of its space on a photograph, not on what the app does.
- **Source:** user answer Q1
- **Reviewed:** kept (Q1)

### D5. The sticker tag, drawn whole
- **Decision:** the tag is drawn in SVG at 300 by 180px on the page: a cream sticker with a 6px brown edge, an orange stripe at the top, the tag code in Overpass 800 at 44px, and the segment in 18px, every line inside the sticker with at least 16px to its edge. On a phone it is the column's width and keeps its proportions.
- **Why:** the tag is the part of the product that stays on the trail, so the steward needs to see what will be stuck to the post and that the code is readable from a step back.
- **Instead of:** a QR code in a box, which says nothing about where it goes.
- **Breaks if removed:** the page never shows what the next steward finds on the post.
- **Trade-off:** a drawing of a real object; the owner prefers photographs of real things (W1), and the tag is drawn because it is invented for this sample.
- **Source:** user answer Q1
- **Reviewed:** kept (Q1)

### D6. Voice: the damage, never the hiker
- **Decision:** copy names the ground and the damage: segment, kind, length, state. It never names or blames hikers, and the word for the habit that caused it never appears. Claims are only the brief's Facts: the entry, the tag, working with no signal, free for volunteer groups.
- **Why:** the owner ruled out shaming hikers because it turns stewards into wardens; a record of damage is something a whole group can work from.
- **Instead of:** "catch shortcutters", the obvious headline.
- **Breaks if removed:** the page reads as enforcement.
- **Trade-off:** the cause is left implied.
- **Source:** user answer Q5
- **Reviewed:** kept (Q5)

### D7. One flagging-tape action
- **Decision:** one filled action per screen in flagging orange #ff6a13 with dark ink #1c140e, Overpass 800 at 18px, 52px tall for gloved thumbs, 2px radius; other links brown and underlined. Focus: a 3px brown outline, 3px out. Hover darkens to #e85d0c.
- **Why:** orange is what stewards tie to the thing that needs doing, and 52px is what a gloved thumb hits first time.
- **Instead of:** a brown button, which would read as part of the sign.
- **Breaks if removed:** the action blends into the sign and the photograph.
- **Trade-off:** orange appears once per screen.
- **Source:** user answer Q3
- **Reviewed:** kept (Q3)

## Photo credits
- trail-iceland.jpg: hiking trail from Dettifoss to Ásbyrgi, Iceland, by Michal Klajban, CC BY-SA 4.0, https://commons.wikimedia.org/wiki/File:Path,_Hiking_trail_from_Dettifoss_to_%C3%81sbyrgi,_Iceland_04.jpg
- gabion-edge.jpg: trailside erosion control at Munson Creek Falls State Natural Site, Oregon, by Ian Poellet, CC BY-SA 4.0, https://commons.wikimedia.org/wiki/File:Erosion_control_1_-_Munson_Creek_Falls_SNS_Oregon.jpg
- trail-crew-bryce.jpg: trail maintenance and erosion prevention at Bryce Canyon, nitrate negative, by Maurice N. Cope, public domain, https://commons.wikimedia.org/wiki/File:Nitrate_negative_of_trail_maintenance_and_erosion_prevention_in_BRCA._Four_men_working._;_BRCA_Museum_and_Archives_Image_(d2d1ef6d82214d82a5b5fd60866a28e2).tif

## Assumptions
- **A1:** Theme words adherable, dishonorable, trailing, from https://random-word-api.herokuapp.com/word?number=9 on 2026-11-20, words seven to nine in order.
- **A2:** The photographs are real trails and repairs, not this app's users; the entry, tag code and season's log are invented.

## Questions asked
- **Q1:** Who is this for, at the moment they care? Answer: a volunteer trail steward on a Saturday work day, gloves on, phone in a chest pocket, no signal past the trailhead. Answered by the owner's assistant at the owner's request. Why: if it can't be used with gloves and no signal, it isn't used.
- **Q2:** Type character? Options shown as samples: editorial and serious, technical and precise, warm and handmade, loud and graphic, or I don't know, you decide. Answer: technical and precise, like the routed letters on a forest-service trail sign. Answered by the owner's assistant at the owner's request. Why: stewards trust those signs.
- **Q3:** Color vibe? Light or dark, calm or intense, and an object, place or era that evokes it. Answer: light and outdoors, routed cream letters, trail-sign brown, flagging-tape orange. Answered by the owner's assistant at the owner's request. Why: flagging tape is what stewards use to mark damage.
- **Q4:** Imagery? Photos, illustration, type only, or a big product. Answer: photographs of real trails, damage and repair, whole and documentary. Answered by the owner's assistant at the owner's request. Why: a drawing would look like a brochure.
- **Q5:** The shortcuts: talk about the hikers, or the damage? Answer: the damage only, never the hiker, and never the word on the page; and never a phone mock-up as an app page's hero. Answered by the owner's assistant at the owner's request. Why: shaming turns stewards into wardens. The second half was offered as a taste-file entry and added as H6.
- **Q6:** Which direction? Answer: Trail sign. Answered by the owner's assistant at the owner's request. Why: Field notebook was the paper document, Topo map hid the damage.

## Owner taste
- **H6:** A phone mock-up as the hero of an app page. Why: it shows a screen instead of what the app is for, and every app page does it. Match: `phone-mock|device-frame|mockup` (2026-11-20, v5 app: Trailing)
- **W1:** Real photographs when the product is a real, physical thing. Why: a drawing of a real object reads as a stand-in for a photo nobody took. (2026-11-15, v4 review)
- **W3:** Tables that fit a phone. Why: Symphysis's comparison table was a sideways scroll on a phone. (2026-11-15, v4 review)

## Tokens
```css
:root {
  --font-text: Overpass, Arial, sans-serif; /* D1 */
  --text-small: 15px; /* D1 */
  --text-body: 18px; /* D1 */
  --text-lead: 22px; /* D1 */
  --text-card: 28px; /* D1 */
  --text-head: 44px; /* D1 */
  --text-sign-phone: 56px; /* D1 */
  --text-sign: 120px; /* D1 */
  --color-ground: #f1e6cc; /* D2 */
  --color-card: #fbf5e6; /* D2 */
  --color-ink: #3b2a1e; /* D2 */
  --color-note: #6b5644; /* D2 */
  --color-rule: #d2c3a2; /* D2 */
  --color-flag: #ff6a13; /* D2 */
  --color-flag-ink: #1c140e; /* D2 */
  --color-flag-hover: #e85d0c; /* D7 */
  --space-1: 8px; /* D4 */
  --space-2: 16px; /* D4 */
  --space-3: 24px; /* D4 */
  --space-4: 40px; /* D4 */
  --space-5: 64px; /* D4 */
  --space-6: 96px; /* D4 */
}
```
