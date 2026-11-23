# salex-design-skills

Design skills for AI coding agents (Claude Code, Codex and others that read `SKILL.md`). Each skill lives in `skills/<name>/`.

## Install

```bash
npx skills add Salexmineralex/salex-design-skills --skill '*'
```

`/taste` needs all of them. To pick only some, leave out `--skill '*'` and choose. Install into a project (the default) or for every project with `-g`.

Needs Python 3 and Node (the screenshot helper uses Playwright, which downloads its own Chromium the first time, about 150 MB).

## `/taste`

**`STYLE.md` is the product:** a handbook good enough to hand to a designer or another agent, so they know what to build and why.

**The one rule:** every decision needs a why, measured against your original idea. Nothing is banned for its form. A gradient that carries an illustration is fine; the same gradient because it "looks modern" isn't. If a decision conflicts with your idea, your idea wins.

**The order:** document first, design second. Nothing gets built until `STYLE.md` is finished, because a reason written after the design is an excuse.

1. **Your idea** (`/taste-brief`): short, with its tension. If the idea is thin, it stops and asks in one batch of at most five. The batch includes type character (rendered samples, never “which font”), color vibe, imagery and what you would hate to see, when you have not already said. Each question accepts “I don’t know, you decide”; that choice is logged as an assumption, not as your why. It does not invent the answers.
2. **Two or three directions** (`/taste-directions`), shown as small real screens, each with a named signature move and a named layout. They differ in material, color, type and layout from projects already in the repo, unless you asked for the match. You pick (at most one more question).
3. **The handbook** (`/taste-why`): a Signature, then one decision at a time, each past an anti-slop reviewer that judges the reason and never the style. “The source already did it” is not a why unless this is brand mode.
4. **The build:** one sample page, or your app if you ask, only from `STYLE.md`.
5. **Measurement** (`/taste-validate`): objective checks and captures at 1440 and 375, then a look at whether the signature shows — no score. A landing hero has to dominate the first viewport, and the page has to show something after it, not only paragraphs. The shared document default (beige paper, mono, hairline rules, small type, no imagery; four of the five is enough) fails unless you asked for it. A split hero needs a layout decision that says why.

Only you start it: type `/taste`, optionally with your idea.

### Your taste file

`~/.salex-taste/taste.md` (or the path in `$SALEX_TASTE`) holds two lists, **Always hate** and **Always want**, each entry with its why, the date and the project it came from. `/taste-brief` reads it first and doesn't re-ask what it settles, so its five questions go to what's specific to the project. When one of your answers sounds general, it offers to add it (`taste.py add`), never silently. An answer in a project's `STYLE.md` wins over the file. Entries with a `Match` pattern are counted by validate as tics.

### What v5 checks on top

- **Fonts load everywhere.** The type decision names a Google Font or a shipped open-license file, plus a fallback stack. `why-lint.py` rejects system-only fonts (Didot, Futura, DIN, Seravek, Charter…) with no web source, and validate asks Chrome what each family really rendered in at 1440 and 375 (`font-fallback`).
- **Text stays whole and clear.** `text-clipped`, `text-overflow` and `text-overlap` catch text cut off by its box, sticking out of a box or an SVG shape, or crossed by a line, a shape or other text, each with a crop in `crops/`.
- **A hero you can see.** `hero-washed` measures the hero's dominant element against its ground, not just text contrast; a quiet hero needs an owner why.
- **Phones.** `table-mobile` fails wide tables left as tables at 375, `section-growth` flags blocks that grow into a long scroll, and the report gives the page length at both widths.
- **Tics.** Eyebrows, decorative numbering, redundant subtitles, captions restating the picture, badges, status dots, glows and your always-hate entries are listed, never deleted; each needs a why in `STYLE.md` or a fix.
- **Claims and photos.** Copy may only claim what the brief's **Facts** or `STYLE.md` support (`unsupported-claim`). Photos are real, license-free and credited under `## Photo credits` (`photo-credit`, `photo-missing`).

## What's in `STYLE.md`

The idea and its tension, the principles that follow from it, a named signature move, then an entry per decision, then tokens as the last mechanical section:

```md
## Signature
The one named move the page must show, with hierarchy and how pictures stay whole.

### D1. Serif text on warm paper
- **Decision:** what it is, with values.
- **Why:** the problem it solves, tied to your idea.
- **Instead of:** the obvious alternative, and why not.
- **Breaks if removed:** what goes wrong without it.
- **Trade-off:** what this costs, accepted.
- **Source:** brief | moodboard <file> | user answer Q1 | brand <file> | handbook <rule>
- **Reviewed:** kept
```

`why-lint.py` checks the form before anything is built, including that every token names its decision.

## When it asks you

If the idea is thin, it asks before it writes any why: up to five questions in one batch at the brief. Type character, color vibe, imagery and what you would hate to see are in that batch when the brief does not already answer them, ahead of feeling, product truth and what to borrow once the five slots fill. Plus at most one question at the direction pick. Last resort means only what cannot be inferred from files and your words. It does not invent stand-in answers. Your answer goes into the brief and into `STYLE.md` as the source of that decision. “I don’t know, you decide” is logged as an assumption, never as your why. An assumption from a file is the same: an assumption, never dressed as a why.

## How results are judged

No single score and no pass mark.

1. **Measurement disqualifies.** Contrast, type scale, typefaces, line length, touch targets, overflow, spacing, image and text, and whether the page matches `STYLE.md`. A FAIL is a FAIL.
2. **A judge on another model** looks at the final result, if one is available. It sees it blind, then checks whether each written reason is honest and visible, or an excuse. It never sets a score.
3. **People decide.** For a redesign, show three people the before and after without saying which is new. The tool doesn't run or store a vote; that's yours to do.

## Brand mode: `/taste --brand`

For a product whose look you want to keep. It reads your style doc, your code and your rendered pages directly with `read-tokens.sh` (colors, greys, every border side, states, elevation, radii) and writes the handbook into your existing doc, or creates one. Problems a page already has aren't inherited: they still fail until they're fixed.

## The skills

Each works on its own. They hand over through files.

| Skill | Does | Writes |
|---|---|---|
| `/taste-brief` | The idea and its tension; stops to ask if the idea is thin | `style/brief.md`, `style/references/`, `style/assets/` |
| `/taste-directions` | Two or three directions with a signature move; one pick | `style/directions.html` |
| `/taste-why` | Writes the handbook, with the reviewer on every decision | `STYLE.md` |
| `/taste-validate` | Measures any page, captures it, then looks (no score) | `style/validate/<page>/` |

## Developing

The skills are linked into `.claude/skills/` (ignored by git) so `/taste` works inside this repo and edits show up at once. After a fresh clone, recreate the links:

```bash
mkdir -p .claude/skills && for d in skills/*/; do ln -sfn "../../$d" ".claude/skills/$(basename "$d")"; done
```

## Repo layout

```
skills/<name>/
  SKILL.md            the skill
  references/         copies of shared/references it needs
  scripts/            copies of shared/scripts it needs
  agents/             metadata for other agent tools
shared/
  references/         design handbook, assets guide
  scripts/            contrast checker, screenshots, token reader, handbook lint, page measurement, taste file
scripts/sync-shared.sh  copies shared/ into each skill
scripts/test-scripts.sh smoke-tests shared/scripts against tests/fixtures
tests/fixtures/       pages the smoke test runs on
```

Every skill installs on its own, so each carries its own copy of the shared files. Edit them in `shared/`, never in a skill, then run:

```bash
scripts/sync-shared.sh
```

`scripts/sync-shared.sh --check` fails if any copy is out of date.

After changing a script, run the smoke test:

```bash
scripts/test-scripts.sh
```
