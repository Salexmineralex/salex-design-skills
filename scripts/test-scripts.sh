#!/usr/bin/env bash
# Smoke-test every script in shared/scripts against tests/fixtures.
# Run from anywhere: scripts/test-scripts.sh
set -u
cd "$(dirname "$0")/.."
s=shared/scripts
f=tests/fixtures
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
export SALEX_TASTE="$tmp/no-taste.md"
fails=0

check() { # check <name> <command that must succeed>
  if eval "$2" >"$tmp/last" 2>&1; then echo "ok    $1"; else echo "FAIL  $1"; sed 's/^/      /' "$tmp/last"; fails=$((fails + 1)); fi
}

check "contrast: passing pair exits 0" "python3 $s/contrast.py '#12304a:#f6efe3'"
check "contrast: failing pair exits 1" "! python3 $s/contrast.py '#ddd:#fff'"
check "screenshot: captures a page" "bash $s/screenshot.sh $f/brand.html $tmp/shot.png 375 && test -s $tmp/shot.png"

check "why-lint: a finished handbook passes" "python3 $s/why-lint.py $f/good-STYLE.md"
python3 $s/why-lint.py $f/bad-STYLE.md >"$tmp/lint.txt" 2>&1; code=$?
check "why-lint: an unfinished one exits 1" "test $code = 1"
check "why-lint: catches a fashion reason" "grep -q 'rests on fashion' $tmp/lint.txt"
check "why-lint: catches an unresolved decision" "grep -q 'unresolved' $tmp/lint.txt"
check "why-lint: catches tokens not last" "grep -q 'must be the last' $tmp/lint.txt"
check "why-lint: catches a missing number" "grep -q 'needs a number' $tmp/lint.txt"
variant() { # variant <out> <reviewed text> [question line]: good-STYLE.md with its first Reviewed changed
  python3 - "$f/good-STYLE.md" "$1" "$2" "${3:-}" <<'PY'
import sys
src, out, reviewed, question = sys.argv[1:]
text = open(src).read().replace("- **Reviewed:** kept", "- **Reviewed:** " + reviewed, 1)
if question:
    text = text.replace("## Tokens", "## Questions asked\n" + question + "\n\n## Tokens", 1)
open(out, "w").write(text)
PY
}
variant "$tmp/history.md" "kept, after six reviews"
check "why-lint: kept with a history isn't kept" "python3 $s/why-lint.py $tmp/history.md | grep -q 'must be \"kept\"'"
variant "$tmp/onq.md" "kept (Q2)"
check "why-lint: kept on a missing answer fails" "python3 $s/why-lint.py $tmp/onq.md | grep -q 'has no Q2'"
variant "$tmp/onq-ok.md" "kept (Q2)" "- **Q2:** which lettering, rough or smooth? Answer: smooth."
check "why-lint: kept on a recorded answer passes" "python3 $s/why-lint.py $tmp/onq-ok.md"
check "why-lint: inherit-only why fails off brand" "python3 $s/why-lint.py $f/inherit-STYLE.md | grep -q 'source already did it'"
check "why-lint: inherit-only why is allowed in brand mode" "python3 $s/why-lint.py $f/inherit-brand-STYLE.md"
python3 - "$f/good-STYLE.md" "$tmp/sixq.md" <<'PY'
import sys
src, out = sys.argv[1:]
text = open(src).read()
qs = "\n".join("- **Q%s:** q%s? Answer: a." % (i, i) for i in range(1, 7))
text = text.replace("## Tokens", "## Questions asked\n" + qs + "\n\n## Tokens")
open(out, "w").write(text)
PY
check "why-lint: six questions are allowed" "python3 $s/why-lint.py $tmp/sixq.md"
python3 - "$f/good-STYLE.md" "$tmp/sevenq.md" <<'PY'
import sys
src, out = sys.argv[1:]
text = open(src).read()
qs = "\n".join("- **Q%s:** q%s? Answer: a." % (i, i) for i in range(1, 8))
text = text.replace("## Tokens", "## Questions asked\n" + qs + "\n\n## Tokens")
open(out, "w").write(text)
PY
check "why-lint: seven questions fail" "python3 $s/why-lint.py $tmp/sevenq.md | grep -q 'limit is 6'"
python3 - "$f/good-STYLE.md" "$tmp/thinsig.md" <<'PY'
import sys
text = open(sys.argv[1]).read().replace(
    "A bookish serif on warm paper, like a printed almanac, with one coral action the colour of a harbor buoy. Display type is clearly larger than the tables. Charts and marks stay whole; they are not cropped to silence overflow.",
    "Serif.",
)
open(sys.argv[2], "w").write(text)
PY
check "why-lint: a thin signature fails" "python3 $s/why-lint.py $tmp/thinsig.md | grep -q 'Signature is too thin'"

bash $s/read-tokens.sh $f/brand.html "$tmp/x" >"$tmp/read.log" 2>&1
check "read-tokens: runs" "test -s $tmp/x/tokens.json && test -s $tmp/x/page-1440.png && test -s $tmp/x/page-375.png"
check "read-tokens: reads colors and font" "grep -q '#c8412b' $tmp/x/tokens.json && grep -q Georgia $tmp/x/tokens.json"
check "read-tokens: reads CSS variables" "grep -q harbor-coral $tmp/x/tokens.json"
check "read-tokens: reads a border on any side" "grep -q '#a8a29a' $tmp/x/tokens.json"
check "read-tokens: lists greys apart" "python3 -c \"import json;assert '#a8a29a' in json.load(open('$tmp/x/tokens.json'))['greys']\""
check "read-tokens: reads hover states" "grep -q '#9e3220' $tmp/x/tokens.json"
check "read-tokens: reads elevation and radii" "grep -q '\"elevation\"' $tmp/x/tokens.json && grep -q '2px' $tmp/x/tokens.json"
check "read-tokens: finds the logo, not the photo" "test \$(grep -c '\"kind\": \"logo\"' $tmp/x/assets.json) = 1"
check "read-tokens: strips scripts from SVGs" "! grep -lE '<script|onclick' $tmp/x/assets/*.svg"

bash $s/validate.sh $f/sloppy.html "$tmp/v1" >"$tmp/sloppy.txt" 2>&1; code=$?
check "validate: sloppy page exits 1" "test $code = 1"
check "validate: writes captures and a report" "test -s $tmp/v1/page-1440.png && test -s $tmp/v1/page-375.png && test -s $tmp/v1/report.md"
for rule in contrast typefaces line-length touch-target sideways-scroll empty-box focus; do
  check "validate: catches $rule" "grep -q '^FAIL $rule:' $tmp/sloppy.txt"
done
check "validate: gives no score" "! grep -qiE 'penalty|score' $tmp/sloppy.txt"

touch $f/good-page.html
bash $s/validate.sh $f/good-page.html "$tmp/v2" --style $f/good-STYLE.md >"$tmp/good.txt" 2>&1; code=$?
check "validate: a page built from its handbook passes" "test $code = 0"
check "validate: the brand's own border isn't off-token" "! grep -q 'off-token' $tmp/good.txt"

bash $s/validate.sh $f/good-page.html "$tmp/v3" --source $f/source-menu.html >"$tmp/menu.txt" 2>&1
check "bug: a nav behind a mobile menu isn't missing" "! grep -qE '^FAIL text-(removed|hidden)' $tmp/menu.txt"
check "bug: replacing an emoji isn't a text change" "! grep -qE '^FAIL text-' $tmp/menu.txt"
check "bug: replacing an emoji is an improvement" "grep -q '^INFO better:.*emoji replaced by drawn icons' $tmp/menu.txt"

bash $s/validate.sh $f/sloppy.html "$tmp/v4" --source $f/sloppy.html >"$tmp/inherit.txt" 2>&1; code=$?
check "bug: a sloppy source's problems still fail" "test $code = 1 && grep -q 'also in the source' $tmp/inherit.txt"

bash $s/validate.sh $f/sloppy.html "$tmp/v5" --style $f/good-STYLE.md >"$tmp/off.txt" 2>&1
check "validate: catches an off-token color" "grep -q '^FAIL off-token: color' $tmp/off.txt"
check "validate: a pattern with no decision is unreasoned" "grep -q '^FAIL unreasoned:.*gradient' $tmp/off.txt"
check "validate: refuses an unfinished handbook" "bash $s/validate.sh $f/good-page.html $tmp/v6 --style $f/bad-STYLE.md | grep -q '^FAIL style-lint'"
cp $f/good-page.html $f/brand-logo.svg $f/brand-photo.svg "$tmp/"; touch -t 200001010000 "$tmp/good-page.html"
check "validate: refuses a handbook newer than the build" "bash $s/validate.sh $tmp/good-page.html $tmp/v7 --style $f/good-STYLE.md | grep -q '^FAIL style-after-build'"

bash $s/validate.sh $f/over-pictures.html "$tmp/v8" >"$tmp/pics.txt" 2>&1
check "contrast: catches pale text on a gradient" "grep -q '^FAIL contrast: p.pale-text.*over a gradient' $tmp/pics.txt"
check "contrast: passes white text on a deep gradient" "! grep -q 'deep-text' $tmp/pics.txt"
check "contrast: says what it couldn't measure" "grep -q '^INFO contrast:.*1 not measured' $tmp/pics.txt"

# Build order: a project with its own stylesheet, so the page file can stay untouched.
b="$tmp/build"; mkdir -p "$b"
cat >"$b/STYLE.md" <<'EOF'
# Style: Test

> A test.

## Idea
A small page for testing the build order, with a dark ink on a pale ground.

## Principles
- Plain, not decorated.

## Signature
Dark ink on pale ground, title clearly larger than body, no picture to crop.

## Decisions

### D1. Ink on a pale ground
- **Decision:** ink #111111 on paper #fefefe, text at 16px, 32px and 48px, space at 8px, 16px and 32px.
- **Why:** this test page has to read at once, so the darkest ink on the palest ground leaves nothing to check by eye.
- **Instead of:** grey on white, which would need a contrast check of its own.
- **Breaks if removed:** the test page has no style to compare against.
- **Trade-off:** it looks severe.
- **Source:** brief
- **Reviewed:** kept

### D2. Layout: one column
- **Decision:** the title above one paragraph, in one column.
- **Why:** this test page has two lines of content, so any composition beyond one column would be arranging nothing.
- **Instead of:** a split, which would need a second thing to show.
- **Breaks if removed:** the test has no layout decision to lint.
- **Trade-off:** nothing to look at.
- **Source:** brief
- **Reviewed:** kept

## Tokens
```css
:root {
  --color-ink: #111111; /* D1 */
  --color-paper: #fefefe; /* D1 */
  --text-body: 16px; /* D1 */
  --text-title: 32px; /* D1 */
  --text-big: 48px; /* D1 */
  --space-s: 8px; /* D1 */
  --space-m: 16px; /* D1 */
  --space-l: 32px; /* D1 */
}
```
EOF
cat >"$b/page.html" <<'EOF'
<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Test</title><link rel="stylesheet" href="styles.css"></head><body><h1>Tide tables</h1><p>Daily tide times.</p></body></html>
EOF
cp $f/fonts/lora-latin.woff2 "$b/"
css() { printf '@font-face{font-family:Lora;src:url(lora-latin.woff2) format("woff2")}:root{--color-ink:#111111;--color-paper:#fefefe;--text-body:16px;--text-title:32px;--text-big:48px;--space-s:8px;--space-m:16px;--space-l:32px}body{margin:0;padding:var(--space-l);color:var(--color-ink);background:var(--color-paper);font:var(--text-body)/1.5 Lora,serif}h1{font-size:var(--text-title);margin:0 0 var(--space-m)}p{margin:0}%s\n' "$1" >"$b/styles.css"; }
vb() { bash $s/validate.sh "$b/page.html" "$b/out" --style "$b/STYLE.md" 2>&1; }
css ""; touch -t 200001010000 "$b/STYLE.md"
vb >"$tmp/b1.txt"
check "build: a page built from its handbook passes" "grep -q '^Result: PASS' $tmp/b1.txt"
sed -i.bak 's/this test page has to read at once/this test page must read straight away/' "$b/STYLE.md"
vb >"$tmp/b2.txt"
check "build: rewording a reason needs no rebuild" "grep -q '^Result: PASS' $tmp/b2.txt"
sed -i.bak 's/--color-ink: #111111/--color-ink: #222222/' "$b/STYLE.md"
touch "$b/page.html" "$b/styles.css"
vb >"$tmp/b3.txt"
check "build: touching files doesn't clear a changed handbook" "grep -q '^FAIL style-after-build' $tmp/b3.txt"
check "build: a token with another value is drift" "grep -q '^FAIL token-drift: --color-ink' $tmp/b3.txt"
sed -i.bak 's/--color-ink:#111111/--color-ink:#222222/' "$b/styles.css"
vb >"$tmp/b4.txt"
check "build: changing only the stylesheet counts as a rebuild" "grep -q '^Result: PASS' $tmp/b4.txt"
css "h1{font-size:37px}"; sed -i.bak 's/--color-ink:#111111/--color-ink:#222222/' "$b/styles.css"
vb >"$tmp/b5.txt"
check "tokens: catches a text size off the scale" "grep -q '^FAIL off-token: text size 37px' $tmp/b5.txt"
css ""; sed -i.bak 's/--color-ink:#111111/--color-ink:#222222/' "$b/styles.css"
sed -i.bak 's#<h1>#<svg width="40" height="40" aria-hidden="true"><circle cx="20" cy="20" r="18" fill="\#ff00aa"/></svg><h1>#' "$b/page.html"
vb >"$tmp/b6.txt"
check "tokens: catches a drawing color off the handbook" "grep -q '^FAIL off-token: color #ff00aa in a drawing' $tmp/b6.txt"
sed -i.bak 's#<svg.*</svg>##' "$b/page.html"
# A drawing in the handbook's ink, with a group and a line, which report a default black fill.
sed -i.bak 's#<h1>#<svg width="40" height="40" aria-hidden="true"><g><line x1="2" y1="2" x2="38" y2="38" stroke="\#111111" stroke-width="2"/><circle cx="20" cy="20" r="18" fill="none" stroke="\#111111"/></g></svg><h1>#' "$b/page.html"
vb >"$tmp/b6b.txt"
check "tokens: groups and lines aren't painted black" "! grep -q '^FAIL off-token: color #000000' $tmp/b6b.txt"
sed -i.bak 's#<svg.*</svg>##' "$b/page.html"
sed -i.bak 's#<h1>#<svg width="40" height="40" aria-hidden="true"><defs><linearGradient id="g"><stop offset="0" stop-color="\#ff00aa"/><stop offset="1" stop-color="\#111111"/></linearGradient></defs><rect width="40" height="40" fill="url(\#g)"/></svg><h1>#' "$b/page.html"
vb >"$tmp/b6c.txt"
check "tokens: catches a gradient stop off the handbook" "grep -q '^FAIL off-token: color #ff00aa in a drawing' $tmp/b6c.txt"
sed -i.bak 's#<svg.*</svg>##' "$b/page.html"
css "main{padding:13px 27px;margin:19px 23px}section{padding:11px;margin:29px}"
sed -i.bak 's/--color-ink:#111111/--color-ink:#222222/' "$b/styles.css"
css2="$(cat "$b/styles.css")"
sed -i.bak 's/<h1>/<main><section><h1>/; s#</p>#</p></section></main>#' "$b/page.html"
sed -i.bak 's/ink #111111 on paper #fefefe/a gradient, ink #111111 on paper #fefefe/; s/\*\*Instead of:\*\* grey on white/**Instead of:** grey on white/' "$b/STYLE.md"
printf '%s\nbody{background-image:linear-gradient(#fefefe,#fefefe)}\n' "$css2" >"$b/styles.css"
vb >"$tmp/b7.txt"
check "patterns: a decision that uses the pattern reasons it" "! grep -q '^FAIL unreasoned' $tmp/b7.txt"
sed -i.bak 's/a gradient, ink #111111/never a gradient; ink #111111/' "$b/STYLE.md"
vb >"$tmp/b8.txt"
check "patterns: a decision that rejects it doesn't" "grep -q '^FAIL unreasoned:.*gradient' $tmp/b8.txt"

cat >"$tmp/cut.html" <<'EOF'
<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Positions</title>
<style>body{margin:0;padding:16px;font:16px/1.5 Georgia,serif;color:#111;background:#fff}.box{overflow-x:auto;border:1px solid #111}td{padding:8px 16px;white-space:nowrap}button{min-height:44px;padding:0 16px;font:inherit}</style></head>
<body><h1>Positions</h1><div class="box"><table><tr><td>Bitcoin</td><td>0.25</td><td>$61,200.00</td><td>+$812.40</td><td><button>Close</button></td></tr></table></div></body></html>
EOF
bash $s/validate.sh "$tmp/cut.html" "$tmp/v9" >"$tmp/cut.txt" 2>&1
check "controls: a button cut off on a phone fails" "grep -qE '^FAIL control-cut-off: button is (cut off|out of view) inside div.box at 375' $tmp/cut.txt"
check "controls: a button that fits at 1440 doesn't" "! grep -q 'control-cut-off:.*at 1440' $tmp/cut.txt"

cat >"$tmp/doc.html" <<'EOF'
<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Lot sheet</title>
<style>body{margin:0;padding:16px;background:#f4ead3;color:#2a2118;font:13px/1.45 "Liberation Mono",monospace}h1{font-size:22px;font-weight:400;margin:0 0 12px}td{border-bottom:1px solid #2a2118;padding:8px 12px;font-size:13px}a:focus-visible{outline:3px solid #2a2118}</style></head>
<body><h1>Lot sheet</h1><table><tr><td>Neck</td><td>Lot</td></tr><tr><td>A</td><td>12</td></tr><tr><td>B</td><td>13</td></tr><tr><td>C</td><td>14</td></tr><tr><td>D</td><td>15</td></tr><tr><td>E</td><td>16</td></tr></table></body></html>
EOF
bash $s/validate.sh "$tmp/doc.html" "$tmp/v10" >"$tmp/doc.txt" 2>&1
check "default: warm paper, mono, hairlines, small type and no imagery is flagged" "grep -q '^FAIL document-default:' $tmp/doc.txt"
python3 - "$f/good-STYLE.md" "$tmp/owned.md" <<'PY'
import sys
text = open(sys.argv[1]).read()
text = text.replace("## Tokens", """## Questions asked
- **Q1:** What would you hate to see, and may this be a paper ledger? Answer: yes, call-sheet paper, mono lots, hairline rules, small type, no photos. Answered by the owner's assistant at the owner's request.

## Tokens""")
text = text.replace("- **Source:** brief\n- **Reviewed:** kept", "- **Source:** user answer Q1\n- **Reviewed:** kept (Q1)", 1)
text = text.replace("Lora on sand #f6efe3 with navy ink #12304a;", "Space Mono (fonts.googleapis.com/css2?family=Space+Mono, OFL) on sand #f6efe3, 13px body, 1px hairline rules, no photos;")
text = text.replace("--font-text: Lora, Georgia, serif; /* D1 */", "--font-text: Space Mono, monospace; /* D1 */\n  --text-body: 13px; /* D1 */")
open(sys.argv[2], "w").write(text)
PY
check "default: an owner why clears the handbook flag" "python3 $s/why-lint.py $tmp/owned.md"
python3 - "$tmp/owned.md" "$tmp/assumed.md" <<'PY'
import sys
text = open(sys.argv[1]).read().replace(
    "Answer: yes, call-sheet paper, mono lots, hairline rules, small type, no photos. Answered by the owner's assistant at the owner's request.",
    "Answer: I don't know, you decide.",
)
open(sys.argv[2], "w").write(text)
PY
check "default: a delegated answer does not clear it" "python3 $s/why-lint.py $tmp/assumed.md | grep -q 'document-default'"
check "why-lint: a delegated answer is not an owner why" "python3 $s/why-lint.py $tmp/assumed.md | grep -q 'delegates the choice'"

cat >"$tmp/flat.html" <<'EOF'
<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Flat</title>
<style>body{margin:0;padding:24px;background:#fff;color:#111;font:16px/1.5 Georgia,serif}h1{font-size:28px;font-weight:400}a{color:#111}a:focus-visible{outline:3px solid #111}</style></head>
<body data-landing><h1>A quiet title</h1><p>This page is a document with a small heading and a paragraph.</p><p><a href="#next">Continue</a></p></body></html>
EOF
bash $s/validate.sh "$tmp/flat.html" "$tmp/v11" >"$tmp/flat.txt" 2>&1
check "hero: a landing with a small heading fails" "grep -q '^FAIL hero-scale:.*at 1440' $tmp/flat.txt && grep -q '^FAIL hero-scale:.*at 375' $tmp/flat.txt"
hero() { # hero <h1 size> <what follows the hero>
  cat <<EOF
<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Hero</title>
<style>body{margin:0;background:#102018;color:#f4f1ea;font:18px/1.4 Helvetica,sans-serif}.hero{min-height:70vh;display:flex;align-items:flex-end;padding:32px}h1{font-size:$1;line-height:0.95;margin:0}a{color:#f4f1ea;display:inline-block;min-height:44px;padding:12px 0}a:focus-visible{outline:3px solid #f4f1ea}td{padding:8px}</style></head>
<body data-landing><section class="hero" data-hero><h1>Night market opens</h1></section>$2</body></html>
EOF
}
hero "min(26vw,160px)" '<p><a href="#in">Enter</a></p>' >"$tmp/hero.html"
bash $s/validate.sh "$tmp/hero.html" "$tmp/v12" >"$tmp/hero.txt" 2>&1
check "hero: a landing with a dominant first screen passes" "! grep -q '^FAIL hero-scale:' $tmp/hero.txt"
check "layout: reports the hero's form" "grep -q '^INFO layout: type-led hero at 1440' $tmp/hero.txt"
hero "64px" '<p><a href="#in">Enter</a></p>' >"$tmp/tall.html"
bash $s/validate.sh "$tmp/tall.html" "$tmp/v13" >"$tmp/tall.txt" 2>&1
check "hero: a tall empty section doesn't make a mid-size heading dominant" "grep -q '^FAIL hero-scale:.*at 1440' $tmp/tall.txt"
check "body: a landing with only prose below the hero fails" "grep -q '^FAIL prose-body:' $tmp/hero.txt"
hero "min(26vw,160px)" '<h2>Stalls</h2><table><tr><td>Fish</td><td>6pm</td></tr><tr><td>Bread</td><td>7pm</td></tr></table>' >"$tmp/shown.html"
bash $s/validate.sh "$tmp/shown.html" "$tmp/v14" >"$tmp/shown.txt" 2>&1
check "body: a landing that shows something below the hero passes" "! grep -q '^FAIL prose-body:' $tmp/shown.txt"

cat >"$tmp/split.html" <<'EOF'
<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Split</title>
<style>body{margin:0;font:16px/1.6 Georgia,serif;color:#12304a;background:#f6efe3}.hero{display:grid;grid-template-columns:1fr 1fr;gap:32px;padding:32px}h1{font-size:40px;margin:0}svg{width:100%;height:auto}</style></head>
<body><section class="hero"><div><h1>Tide tables</h1><p>Daily tide times.</p></div><svg viewBox="0 0 10 10" aria-hidden="true"><rect width="10" height="10" fill="#12304a"/></svg></section></body></html>
EOF
bash $s/validate.sh "$tmp/split.html" "$tmp/v15" --style $f/good-STYLE.md >"$tmp/split.txt" 2>&1
check "layout: a split hero with no decision is unreasoned" "grep -q '^FAIL unreasoned:.*split' $tmp/split.txt"
sed 's/- \*\*Decision:\*\* a single column, headline/- **Decision:** a split hero, headline/' $f/good-STYLE.md >"$tmp/split-STYLE.md"
bash $s/validate.sh "$tmp/split.html" "$tmp/v16" --style "$tmp/split-STYLE.md" >"$tmp/split2.txt" 2>&1
check "layout: a split hero with a decision is reasoned" "! grep -q '^FAIL unreasoned:.*split' $tmp/split2.txt"

sed 's/"Liberation Mono",monospace/Georgia,serif/' "$tmp/doc.html" >"$tmp/doc4.html"
bash $s/validate.sh "$tmp/doc4.html" "$tmp/v17" >"$tmp/doc4.txt" 2>&1
check "default: four of the five traits is still flagged" "grep -q '^FAIL document-default:.*4 of' $tmp/doc4.txt"
python3 - "$f/good-STYLE.md" "$tmp/nolayout.md" <<'PY'
import sys
text = open(sys.argv[1]).read()
open(sys.argv[2], "w").write(text.split("### D3.")[0].rstrip() + "\n\n## Tokens" + text.split("## Tokens")[1])
PY
check "why-lint: a handbook with no layout decision fails" "python3 $s/why-lint.py $tmp/nolayout.md | grep -q 'no layout decision'"

# Fonts: a type decision names a font that loads everywhere, and the page really renders it.
sed 's/--font-text: Lora, Georgia, serif;/--font-text: Didot, serif;/' $f/good-STYLE.md >"$tmp/didot.md"
check "fonts: a system-only font fails the lint" "python3 $s/why-lint.py $tmp/didot.md | grep -q '\"Didot\" is a system font'"
sed 's/--font-text: Lora, Georgia, serif;/--font-text: Fraunces, Georgia, serif;/' $f/good-STYLE.md >"$tmp/nosrc.md"
check "fonts: a web font with no source fails the lint" "python3 $s/why-lint.py $tmp/nosrc.md | grep -q '\"Fraunces\" has no web source'"
sed 's#Lora on sand#Fraunces (https://fonts.googleapis.com/css2?family=Fraunces) on sand#' "$tmp/nosrc.md" >"$tmp/google.md"
check "fonts: a Google Fonts URL is a web source" "python3 $s/why-lint.py $tmp/google.md"
check "fonts: a shipped web font renders at both widths" "! grep -q '^FAIL font-fallback' $tmp/good.txt"
cat >"$tmp/fallback.html" <<'EOF'
<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Fallback</title>
<style>body{margin:0;padding:24px;background:#fff;color:#111;font:18px/1.5 Fraunces,Georgia,serif}</style></head>
<body><h1>Tide tables</h1><p>Daily tide times.</p></body></html>
EOF
bash $s/validate.sh "$tmp/fallback.html" "$tmp/v18" >"$tmp/fallback.txt" 2>&1
check "fonts: a font with no web source fails as a fallback" "grep -q '^FAIL font-fallback: \"Fraunces\".*no web font' $tmp/fallback.txt"

# Look: text cut off, sticking out of its box or shape, or run over.
look() { # look <body>
  cat <<EOF
<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Look</title>
<style>@font-face{font-family:Lora;src:url(lora-latin.woff2) format("woff2")}body{margin:0;padding:24px;background:#fff;color:#111;font:18px/1.5 Lora,serif}svg{display:block;width:320px;height:120px}</style></head>
<body><h1>Route</h1>$1</body></html>
EOF
}
cp $f/fonts/lora-latin.woff2 "$tmp/"
look '<p style="width:90px;overflow:hidden;white-space:nowrap" class="tag">Tank fourteen plus three</p><p class="chip" style="width:90px;white-space:nowrap;background:#eee">Second tank on the left</p>' >"$tmp/cut-text.html"
bash $s/validate.sh "$tmp/cut-text.html" "$tmp/v19" >"$tmp/cut-text.txt" 2>&1
check "look: text cut off by its box fails" "grep -q '^FAIL text-clipped: p.tag \"Tank fourteen' $tmp/cut-text.txt"
check "look: text sticking out of a drawn box fails" "grep -q '^FAIL text-overflow: p.chip \"Second tank' $tmp/cut-text.txt"
check "look: each text problem has a crop" "ls $tmp/v19/crops/text-clipped-1440-*.png >/dev/null"
look '<svg viewBox="0 0 320 120" aria-label="Route"><rect x="10" y="20" width="70" height="40" fill="#ddd"/><text x="16" y="46" font-size="18">TANK 14 + 3</text><line x1="150" y1="20" x2="150" y2="110" stroke="#111" stroke-width="2" stroke-dasharray="4 4"/><text x="128" y="70" font-size="18">JAM</text></svg>' >"$tmp/svg-bad.html"
bash $s/validate.sh "$tmp/svg-bad.html" "$tmp/v20" >"$tmp/svg-bad.txt" 2>&1
check "look: svg text sticking out of its shape fails" "grep -q '^FAIL text-overflow: svg text \"TANK 14 + 3\" sticks out of the rect' $tmp/svg-bad.txt"
check "look: a line through svg text fails" "grep -q '^FAIL text-overlap: svg text \"JAM\" is crossed by a line' $tmp/svg-bad.txt"
look '<svg viewBox="0 0 320 120" aria-label="Route"><rect x="10" y="20" width="130" height="40" fill="#ddd"/><text x="16" y="46" font-size="18">TANK 14 + 3</text><line x1="230" y1="20" x2="230" y2="110" stroke="#111" stroke-width="2" stroke-dasharray="4 4"/><text x="160" y="90" font-size="18">JAM</text></svg><p>Two tanks on the left.</p>' >"$tmp/svg-ok.html"
bash $s/validate.sh "$tmp/svg-ok.html" "$tmp/v21" >"$tmp/svg-ok.txt" 2>&1
check "look: text that fits and stays clear passes" "! grep -qE '^FAIL text-(clipped|overflow|overlap)' $tmp/svg-ok.txt"
look '<p>Two tanks.</p><span style="position:absolute;width:1px;height:1px;overflow:hidden;clip:rect(0 0 0 0);white-space:nowrap">Skip to the route map</span>' >"$tmp/sr.html"
bash $s/validate.sh "$tmp/sr.html" "$tmp/v40" >"$tmp/sr.txt" 2>&1
check "look: text hidden for screen readers isn't cut off" "! grep -q '^FAIL text-clipped' $tmp/sr.txt"
look '<div style="position:relative;height:60px"><p style="position:absolute;top:0;left:0;margin:0" class="a">Northbound jam</p><p style="position:absolute;top:6px;left:40px;margin:0" class="b">Exit closed</p></div>' >"$tmp/overlap.html"
bash $s/validate.sh "$tmp/overlap.html" "$tmp/v22" >"$tmp/overlap.txt" 2>&1
check "look: text over other text fails" "grep -q '^FAIL text-overlap: p.a \"Northbound jam\" and p.b' $tmp/overlap.txt"

# The hero against its ground.
washed() { # washed <hero fill>
  cat <<EOF
<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Tray</title>
<style>@font-face{font-family:Lora;src:url(lora-latin.woff2) format("woff2")}body{margin:0;padding:24px;background:#dde2e5;color:#111;font:18px/1.5 Lora,serif}h1{font-size:24px;margin:0 0 16px}.hero svg{display:block;width:100%;height:60vh}</style></head>
<body data-landing><section class="hero" data-hero><h1>Six trays</h1><svg viewBox="0 0 100 60" preserveAspectRatio="none" role="img" aria-label="A tray"><rect x="0" y="0" width="100" height="60" fill="$1"/></svg></section><table><tr><td>Tray</td><td>6</td></tr></table></body></html>
EOF
}
washed "#b9c1c7" >"$tmp/washed.html"; washed "#12304a" >"$tmp/bold.html"
bash $s/validate.sh "$tmp/washed.html" "$tmp/v23" >"$tmp/washed.txt" 2>&1
check "hero: a pale hero on a pale ground fails" "grep -q '^FAIL hero-washed:' $tmp/washed.txt"
bash $s/validate.sh "$tmp/bold.html" "$tmp/v24" >"$tmp/bold.txt" 2>&1
check "hero: a hero that stands off its ground passes" "! grep -q '^FAIL hero-washed' $tmp/bold.txt"
python3 - "$f/good-STYLE.md" "$tmp/quiet.md" <<'PY'
import sys
text = open(sys.argv[1]).read()
text = text.replace("- **Source:** brief\n- **Reviewed:** kept\n\n## Tokens", "- **Source:** user answer Q1\n- **Reviewed:** kept (Q1)\n\n## Tokens", 1)
text = text.replace("## Tokens", "## Questions asked\n- **Q1:** Should the hero shout or whisper? Answer: whisper; a quiet, pale tray on grey, like the shop window.\n\n## Tokens", 1)
text = text.replace("- **Decision:** a single column,", "- **Decision:** a quiet, pale hero in a single column,", 1)
open(sys.argv[2], "w").write(text)
PY
bash $s/validate.sh "$tmp/washed.html" "$tmp/v25" --style "$tmp/quiet.md" >"$tmp/quiet.txt" 2>&1
check "hero: an owner why clears a quiet hero" "! grep -q '^FAIL hero-washed' $tmp/quiet.txt"

# Phones: wide tables and blocks that become a scroll.
look '<table><tr><td>Port</td><td>High</td><td>Low</td><td>Range</td><td>Moon</td><td>Note</td></tr><tr><td>Brest</td><td>06:12</td><td>12:30</td><td>6.1m</td><td>full</td><td>spring tide</td></tr></table>' >"$tmp/table.html"
bash $s/validate.sh "$tmp/table.html" "$tmp/v26" >"$tmp/table.txt" 2>&1
check "mobile: a six-column table on a phone fails" "grep -q '^FAIL table-mobile: table is a 6-column table at 375' $tmp/table.txt"
check "mobile: a two-column table passes" "! grep -q '^FAIL table-mobile' $tmp/shown.txt"
check "mobile: reports page length at both widths" "grep -q '^INFO length: [0-9]*px at 1440, [0-9]*px at 375' $tmp/table.txt"
look "<section class=\"grid\" style=\"display:grid;grid-template-columns:repeat(auto-fill,minmax(160px,1fr));gap:8px\">$(for i in 1 2 3 4 5 6 7 8 9 10 11 12; do printf '<div style="height:140px;background:#eee">Tray %s</div>' $i; done)</section>" >"$tmp/grow.html"
bash $s/validate.sh "$tmp/grow.html" "$tmp/v27" >"$tmp/grow.txt" 2>&1
check "mobile: a block that grows into a scroll fails" "grep -q '^FAIL section-growth: section.grid' $tmp/grow.txt"
check "mobile: a block that reflows in proportion passes" "! grep -q '^FAIL section-growth' $tmp/table.txt"

# Tics: listed, never removed; each needs a why or a fix.
look '<p style="font-size:12px;text-transform:uppercase;letter-spacing:.1em">New this week</p><h2>Tide tables</h2><p>Daily tide times.</p>' >"$tmp/tic.html"
bash $s/validate.sh "$tmp/tic.html" "$tmp/v28" >"$tmp/tic.txt" 2>&1
check "tics: an eyebrow is listed without a handbook" "grep -q '^WARN tic: eyebrow: p \"New this week\"' $tmp/tic.txt"
bash $s/validate.sh "$tmp/tic.html" "$tmp/v29" --style $f/good-STYLE.md >"$tmp/tic2.txt" 2>&1
check "tics: an eyebrow with no why fails against a handbook" "grep -q '^FAIL tic: eyebrow:' $tmp/tic2.txt"
sed 's/- \*\*Decision:\*\* a single column, headline/- **Decision:** a single column, an eyebrow over the headline/' $f/good-STYLE.md >"$tmp/eyebrow.md"
bash $s/validate.sh "$tmp/tic.html" "$tmp/v30" --style "$tmp/eyebrow.md" >"$tmp/tic3.txt" 2>&1
check "tics: a decision that names the eyebrow clears it" "! grep -q '^FAIL tic: eyebrow' $tmp/tic3.txt && grep -q '^INFO tics: 1 found, 1 with a why' $tmp/tic3.txt"
look '<div><span class="n">01</span><h2>Pick a port</h2></div><div><span class="n">02</span><h2>Read the tide</h2></div><div><span class="n">03</span><h2>Sail</h2></div>' >"$tmp/num.html"
bash $s/validate.sh "$tmp/num.html" "$tmp/v38" >"$tmp/num.txt" 2>&1
check "tics: decorative 01, 02, 03 numbering is listed" "test \$(grep -c '^WARN tic: numbering' $tmp/num.txt) = 3"
look '<dl><dt>Cells</dt><dd>41</dd><dt>Weight</dt><dd>58</dd><dt>Price</dt><dd>36</dd></dl>' >"$tmp/measures.html"
bash $s/validate.sh "$tmp/measures.html" "$tmp/v39" >"$tmp/measures.txt" 2>&1
check "tics: a column of measurements isn't numbering" "! grep -q 'tic: numbering' $tmp/measures.txt"
printf '# Owner taste\n\n## Always hate\n- **H1:** Glass panels. Why: they blur what is behind them. Match: `glass|frosted` (2026-11-15, test)\n\n## Always want\n' >"$tmp/taste.md"
look '<div class="glass-card"><p>Daily tide times.</p></div>' >"$tmp/hate.html"
bash $s/validate.sh "$tmp/hate.html" "$tmp/v31" --taste "$tmp/taste.md" >"$tmp/hate.txt" 2>&1
check "tics: an owner's always-hate is counted" "grep -q '^WARN tic: owner hates H1: Glass panels' $tmp/hate.txt"
bash $s/validate.sh "$tmp/svg-ok.html" "$tmp/v32" --taste "$tmp/taste.md" >"$tmp/nohate.txt" 2>&1
check "tics: a page without it is clean" "! grep -q 'owner hates' $tmp/nohate.txt"

# Copy claims only what the brief or handbook supports.
c="$tmp/claims"; mkdir -p "$c/style"; cp $f/good-STYLE.md "$c/STYLE.md"; cp $f/fonts/lora-latin.woff2 "$c/"
printf '# Brief\n\n## Facts\n- Tide times for 340 ports, checked by harbor masters.\n' >"$c/style/brief.md"
look '<p>Tide times for 340 ports.</p>' >"$c/ok.html"
look '<p>Tide times for 340 ports, trusted by 12,000 skippers. Integrates with Slack.</p>' >"$c/bad.html"
bash $s/validate.sh "$c/bad.html" "$tmp/v33" --style "$c/STYLE.md" >"$tmp/claims.txt" 2>&1
check "claims: a number the brief doesn't support fails" "grep -q '^FAIL unsupported-claim: \"12,000\"' $tmp/claims.txt"
check "claims: an invented integration fails" "grep -q '^FAIL unsupported-claim: \"Integrates with Slack\"' $tmp/claims.txt"
bash $s/validate.sh "$c/ok.html" "$tmp/v34" --style "$c/STYLE.md" >"$tmp/claims2.txt" 2>&1
check "claims: a number from the brief passes" "! grep -q '^FAIL unsupported-claim' $tmp/claims2.txt"

# Photographs: real ones, credited.
p="$tmp/photo"; mkdir -p "$p"; cp $f/fonts/lora-latin.woff2 "$p/"
python3 -c "import base64;open('$p/harbor.png','wb').write(base64.b64decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg=='))"
look '<img src="harbor.png" alt="Brest harbor at low tide" width="320" height="200">' >"$p/page.html"
python3 - "$f/good-STYLE.md" "$p/STYLE.md" "$p/credited.md" <<'PY'
import sys
text = open(sys.argv[1]).read().replace("then the harbor picture", "then a photograph of the harbor", 1)
open(sys.argv[2], "w").write(text)
open(sys.argv[3], "w").write(text.replace("## Tokens", "## Photo credits\n- harbor.png: Brest harbor, by A. Photographer, CC0, https://commons.wikimedia.org/wiki/File:Brest_harbor.png\n\n## Tokens", 1))
PY
# The page must be newer than the handbook, or style-after-build fires first.
touch "$p/page.html"
bash $s/validate.sh "$p/page.html" "$tmp/v35" --style "$p/STYLE.md" >"$tmp/photo.txt" 2>&1
check "photos: an uncredited photo fails" "grep -q '^FAIL photo-credit: harbor.png' $tmp/photo.txt"
touch "$p/page.html"
bash $s/validate.sh "$p/page.html" "$tmp/v36" --style "$p/credited.md" >"$tmp/photo2.txt" 2>&1
check "photos: a credited photo passes" "! grep -qE '^FAIL photo-(credit|missing)' $tmp/photo2.txt"
look '<p>No picture yet.</p>' >"$p/none.html"
touch "$p/none.html"
bash $s/validate.sh "$p/none.html" "$tmp/v37" --style "$p/credited.md" >"$tmp/photo3.txt" 2>&1
check "photos: a handbook that chose photos needs one" "grep -q '^FAIL photo-missing' $tmp/photo3.txt"
sed 's#, https://commons.wikimedia.org/wiki/File:Brest_harbor.png##' "$p/credited.md" >"$tmp/nourl.md"
check "photos: a credit without a source URL fails the lint" "python3 $s/why-lint.py $tmp/nourl.md | grep -q 'photo credit without a source URL'"

# The owner's taste file: added to on purpose, cited by id.
SALEX_TASTE="$tmp/t.md" python3 $s/taste.py add hate "Glass panels" --why "they blur what is behind them" --project test --match "glass" >/dev/null 2>&1
check "taste: an entry is added with its why, date and project" "grep -qE '^- \*\*H1:\*\* Glass panels\. Why: they blur what is behind them\. Match: \`glass\` \([0-9-]+, test\)' $tmp/t.md"
check "taste: an entry without a why is refused" "! SALEX_TASTE=$tmp/t.md python3 $s/taste.py add want 'Photos' --project test"
variant "$tmp/onh.md" "kept (H1)"
check "taste: kept on an entry not copied fails" "python3 $s/why-lint.py $tmp/onh.md | grep -q \"kept on H1, but ## Owner taste doesn't copy\""
python3 -c "import sys;t=open(sys.argv[1]).read();open(sys.argv[2],'w').write(t.replace('## Tokens','## Owner taste\n- **H1:** Glass panels. Why: they blur what is behind them. (2026-11-15, test)\n\n## Tokens',1))" "$tmp/onh.md" "$tmp/onh-ok.md"
check "taste: kept on a copied entry passes" "python3 $s/why-lint.py $tmp/onh-ok.md"

check "sync: skill copies match shared/" "scripts/sync-shared.sh --check"

[ "$fails" = 0 ] && echo "all passed" || { echo "$fails failed"; exit 1; }
