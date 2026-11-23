#!/usr/bin/env bash
# Measure a built page. Numbers only, no score and no opinion.
#
# Usage: validate.sh <file-or-url> <out-dir> [--source <file-or-url>] [--style <STYLE.md>]
#                    [--taste <taste.md>]
#   --source  the original page: report text added or removed, and what it already fails
#   --style   the handbook the page was built from: check it first with why-lint.py, and
#             report colors, fonts and patterns the handbook doesn't account for
#   --taste   the owner's taste file (default $SALEX_TASTE or ~/.salex-taste/taste.md):
#             its "always hate" entries with a Match pattern count as tics
#
# Writes <out-dir>/page-1440.png, page-375.png, report.md and crops/ (one image per
# text problem).
#
# FAIL (disqualifies; exit 1):
#   contrast, typefaces (more than 3), type-scale (near-duplicate sizes, more than 10
#   sizes), line-length (over 85 characters), touch-target (under 24px), sideways-scroll,
#   control-cut-off (a control cut through by its box, or out of view until scrolled
#   sideways), empty-box, broken-image, focus (no visible ring), text-removed, text-added,
#   text-hidden, off-token (colors, drawings, fonts and sizes), token-drift (the page
#   gives a token another value), unreasoned (a pattern with no decision that uses it),
#   style-lint, style-after-build, document-default (four or more of warm off-white
#   paper, monospace-led type, hairline rules, small text and no imagery, unless an
#   owner answer asks for that look), hero-scale (on a landing, no heading's letters
#   and no picture cover a fifth of the first viewport), prose-body (on a landing,
#   nothing below the hero but headings and paragraphs). A split hero is a
#   pattern like a gradient or card grid: it needs a decision that says why.
#   font-fallback (at either width a family isn't backed by a loaded web font, or Chrome
#   rendered its text in another font: on other systems it falls back), text-clipped,
#   text-overflow, text-overlap (text cut off, sticking out of its box or the SVG shape
#   it sits on, or crossed by a line, a shape or other text; each with a crop),
#   hero-washed (on a landing the hero's main tone is under 1.6:1 against its ground, or
#   its letters under 3:1, with no owner why for a quiet hero), table-mobile (a table of
#   4+ columns, or wider than the screen, still a table at 375), section-growth (a block
#   over 900px at 375 and over 3x its height at 1440), tic (eyebrow, decorative
#   numbering, redundant subtitle, caption that restates the picture, badge, status dot,
#   glow, or an "always hate" from the taste file, with no decision naming it; gradients
#   stay under unreasoned), unsupported-claim (with style/brief.md beside the handbook: a
#   number of two or more digits, an integration or a superlative in the copy that neither
#   file supports; drawings, a product mock marked data-sample and the © line are skipped),
#   photo-credit (a raster image with no line in ## Photo credits), photo-missing (the
#   handbook chooses photographs, the page has none or placeholders)
# INFO layout: the hero's form and what is shown below it, to compare across projects
# INFO length: page height at 1440 and 375; INFO tics: how many, how many with a why
# WARN (look at it): touch targets under 44px, weak spacing consistency, spacing off the
#   handbook's scale, overlaps and cut-off content from screenshot.sh
# INFO: image and text ratio, placeholders, emoji replaced by drawn icons
#
# Anything the source already fails still fails here, marked "also in the source": a
# restyle fixes inherited problems, it doesn't keep them. Text hidden by design (a nav
# behind a mobile menu) isn't missing. Emoji are decoration, not copy: replacing one
# with a drawn icon changes no text and is reported as an improvement.
#
# Contrast reads the real stack where it's solid. Over a gradient or an image it hides
# the text, captures the page and measures the worst tenth of the pixels behind each line.
# Text filled with a gradient, blended, or covered by something else can't be measured; the report
# says how many.
#
# Build order: each run records a fingerprint of the handbook's decisions and tokens, and
# of the page and its stylesheets, in <out-dir>/build-record.json. If the handbook's
# decisions or tokens changed and the build didn't, that's style-after-build, and touching
# a file doesn't clear it. Editing only the reasons needs no rebuild. The first run has no
# record, so it compares file dates, with the stylesheets counted as the build.
#
# Mark a missing asset with data-placeholder="what's needed" and a specimen (a color
# swatch) with data-specimen.
#
# Uses Playwright, which downloads its own Chromium the first time (about 150 MB).
set -uo pipefail

if [ $# -lt 2 ]; then
  sed -n '2,68p' "$0"
  exit 2
fi

target="$1"; out="$2"; shift 2
source_page="" style="" taste="${SALEX_TASTE:-$HOME/.salex-taste/taste.md}"
while [ $# -gt 0 ]; do
  case "$1" in
    --source) source_page="$2"; shift 2 ;;
    --style) style="$2"; shift 2 ;;
    --taste) taste="$2"; shift 2 ;;
    *) echo "unknown option: $1" >&2; exit 2 ;;
  esac
done

here="$(cd "$(dirname "$0")" && pwd)"
to_url() {
  case "$1" in
    "") echo "" ;;
    http://*|https://*|file://*) echo "$1" ;;
    *) echo "file://$(cd "$(dirname "$1")" && pwd)/$(basename "$1")" ;;
  esac
}
url="$(to_url "$target")"
source_url="$(to_url "$source_page")"
mkdir -p "$out"
out="$(cd "$out" && pwd)"
if [ -n "$style" ] && [ ! -f "$style" ]; then
  echo "no such file: $style" >&2
  exit 2
fi

pre=""
if [ -n "$style" ]; then
  if ! lint="$(python3 "$here/why-lint.py" "$style" 2>&1)"; then
    pre="FAIL style-lint: the handbook isn't finished, so nothing should be built from it
$(echo "$lint" | sed 's/^/  /')"
  fi
fi

warnings=""
for w in 1440 375; do
  shot="$(bash "$here/screenshot.sh" "$target" "$out/page-$w.png" "$w" 2>&1 >/dev/null)" || { echo "$shot" >&2; exit 2; }
  warnings="$warnings$(echo "$shot" | grep '^warning:' | grep -v 'wider than the window' | sed "s/^warning: /WARN overflow at $w: /")
"
done

version="1.49.1"
modules="$(npx -y -p "playwright@$version" -c 'cd "$(dirname "$(command -v playwright)")/.." && pwd')"

NODE_PATH="$modules" PRE="$pre" WARNINGS="$warnings" TASTE="$taste" node - "$url" "$source_url" "$style" "$out" <<'JS'
const { chromium } = require("playwright");
const fs = require("fs");
const path = require("path");
const crypto = require("crypto");
const { fileURLToPath } = require("url");
const [url, sourceUrl, stylePath, out] = process.argv.slice(2);
// The owner's "always hate" entries that carry a Match pattern.
const hates = (() => {
  try {
    const text = fs.readFileSync(process.env.TASTE, "utf8");
    return [...text.matchAll(/^- \*\*(H\d+):\*\*\s*(.*?)\.\s+Why:.*?Match:\s*`([^`]+)`/gm)].map((m) => ({ id: m[1], label: m[2], re: m[3] }));
  } catch (e) { return []; }
})();

const measure = () => {
  const cs = (el) => getComputedStyle(el);
  const name = (el) => el.tagName.toLowerCase() + (el.id ? "#" + el.id : "") + [...el.classList].slice(0, 2).map((c) => "." + c).join("");
  const seen = (el) => el.checkVisibility({ checkOpacity: false, checkVisibilityCSS: true }) && el.getBoundingClientRect().width > 0;
  const color = (c) => { const p = (c.match(/[\d.]+/g) || [0, 0, 0, 0]).map(Number); return { r: p[0], g: p[1], b: p[2], a: p.length > 3 ? p[3] : 1 }; };
  const hex = (c) => "#" + [c.r, c.g, c.b].map((v) => Math.round(v).toString(16).padStart(2, "0")).join("");
  const lum = (c) => { const f = (v) => { v /= 255; return v <= 0.03928 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4; }; return 0.2126 * f(c.r) + 0.7152 * f(c.g) + 0.0722 * f(c.b); };
  const blend = (top, under) => ({ r: top.r * top.a + under.r * (1 - top.a), g: top.g * top.a + under.g * (1 - top.a), b: top.b * top.a + under.b * (1 - top.a), a: 1 });
  // The solid color behind an element, "pixels" when an image or gradient is in the way,
  // "covered" when something else sits on top. Read the real stack at the text's position,
  // because what's behind it may be a sibling layer rather than an ancestor.
  const behind = (el) => {
    const range = document.createRange();
    range.selectNodeContents(el);
    el.scrollIntoView({ block: "center", behavior: "instant" });
    const box = range.getBoundingClientRect();
    const stack = document.elementsFromPoint(box.left + box.width / 2, box.top + box.height / 2);
    const start = stack.indexOf(el);
    if (start < 0) return "covered";
    const layers = [];
    for (const e of stack.slice(start)) {
      const s = cs(e);
      if (s.backgroundImage !== "none" || e.matches("img, video, canvas, svg, svg *, picture, iframe") || +s.opacity < 1 || s.mixBlendMode !== "normal") return "pixels";
      const c = color(s.backgroundColor);
      if (c.a > 0) { layers.push(c); if (c.a === 1) break; }
    }
    let base = { r: 255, g: 255, b: 255, a: 1 };
    for (const l of layers.reverse()) base = blend(l, base);
    return base;
  };
  const all = [...document.querySelectorAll("body, body *")].filter((el) => !el.closest("svg, script, style, noscript, template") && seen(el));
  const specimen = (el) => !!el.closest("[data-specimen]") || !!el.parentElement?.closest("[data-placeholder]");
  const texted = all.filter((el) => !specimen(el) && [...el.childNodes].some((n) => n.nodeType === 3 && n.textContent.trim()));

  const contrast = new Map(), fonts = {}, sizes = {}, colors = {}, placeholders = [], overPixels = [];
  let solid = 0, unmeasured = 0;
  for (const el of texted) {
    const s = cs(el), px = parseFloat(s.fontSize);
    fonts[s.fontFamily.split(",")[0].replace(/["']/g, "").trim()] = 1;
    sizes[px] = (sizes[px] || 0) + 1;
    const under = behind(el), fg = color(s.color);
    if (fg.a === 1) colors[hex(fg)] = 1;
    if (under === "covered" || fg.a === 0 || /text/.test(s.webkitBackgroundClip || "")) { unmeasured++; continue; }
    if (under === "pixels") { overPixels.push(el); continue; }
    solid++;
    const f = lum(blend(fg, under)), b = lum(under), ratio = (Math.max(f, b) + 0.05) / (Math.min(f, b) + 0.05);
    const large = px >= 24 || (px >= 18.66 && +s.fontWeight >= 700);
    if (ratio < (large ? 3 : 4.5)) contrast.set(hex(blend(fg, under)) + " on " + hex(under), ratio.toFixed(2) + ":1 at " + px + "px");
  }

  // Where each line over a picture sits on the page, for sampling the capture.
  window.scrollTo({ top: 0, left: 0, behavior: "instant" });
  const pixelTexts = [];
  for (const el of overPixels) {
    let opacity = 1, blended = false;
    for (let e = el; e; e = e.parentElement) { opacity *= +cs(e).opacity; blended = blended || cs(e).mixBlendMode !== "normal"; }
    // Blended text has no color of its own to compare, and invisible text isn't read.
    if (blended || opacity < 0.05) { unmeasured++; continue; }
    const rects = [];
    for (const n of el.childNodes) {
      if (n.nodeType !== 3 || !n.textContent.trim()) continue;
      const r = document.createRange();
      r.selectNode(n);
      for (const b of r.getClientRects()) if (b.width >= 1 && b.height >= 1) rects.push({ x: b.left + scrollX, y: b.top + scrollY, w: b.width, h: b.height });
    }
    const s = cs(el), fg = color(s.color);
    if (rects.length) pixelTexts.push({ name: name(el), fg, hex: hex(fg), alpha: fg.a * opacity, px: parseFloat(s.fontSize), weight: +s.fontWeight, rects: rects.slice(0, 8) });
  }

  const longLines = [];
  const range = document.createRange();
  for (const el of texted.filter((e) => e.matches("p, li, blockquote, dd"))) {
    range.selectNodeContents(el);
    const tops = new Set([...range.getClientRects()].map((r) => Math.round(r.top)));
    const chars = el.textContent.trim().length;
    if (tops.size >= 3 && chars / tops.size > 85) longLines.push(name(el) + " about " + Math.round(chars / tops.size) + " characters a line");
  }

  const small = [], tight = [], cut = [];
  // The visible part of a box that clips or scrolls its content, inside its borders.
  const viewOf = (box) => { const b = box.getBoundingClientRect(); return { left: b.left + box.clientLeft, right: b.left + box.clientLeft + box.clientWidth, top: b.top + box.clientTop, bottom: b.top + box.clientTop + box.clientHeight }; };
  for (const el of document.querySelectorAll('a[href], button, input:not([type="hidden"]), select, textarea, [role="button"]')) {
    if (!seen(el) || (el.matches("a") && el.closest("p, li") && !el.matches("nav a, nav *"))) continue;
    const r = el.getBoundingClientRect(), side = Math.min(r.width, r.height);
    if (side < 24) small.push(name(el) + " " + Math.round(r.width) + "x" + Math.round(r.height));
    else if (side < 44) tight.push(name(el));
    // A control a box cuts through, or keeps out of view until someone scrolls it sideways.
    // Measured where it sits at rest: earlier steps scroll boxes to bring text into view.
    let sx = 0, sy = 0;
    for (let box = el.parentElement; box && box !== document.body; box = box.parentElement) {
      const s = cs(box);
      if (!/auto|scroll|hidden|clip/.test(s.overflowX + s.overflowY)) continue;
      sx += box.scrollLeft; sy += box.scrollTop;
      const r = { left: el.getBoundingClientRect().left + sx, right: el.getBoundingClientRect().right + sx, top: el.getBoundingClientRect().top + sy, bottom: el.getBoundingClientRect().bottom + sy };
      const v = viewOf(box);
      const outX = Math.max(0, r.right - v.right - 1) + Math.max(0, v.left - r.left - 1);
      const outY = /hidden|clip/.test(s.overflowY) ? Math.max(0, r.bottom - v.bottom - 1) + Math.max(0, v.top - r.top - 1) : 0;
      if (outX + outY > 0) {
        // Wholly hidden in a box that clips on purpose (a carousel, a closed drawer) is a
        // design; wholly hidden in a box that scrolls is a control nobody finds.
        const whole = r.left >= v.right || r.right <= v.left || r.top >= v.bottom || r.bottom <= v.top;
        if (!whole) cut.push(name(el) + " is cut off inside " + name(box));
        else if (/auto|scroll/.test(s.overflowX)) cut.push(name(el) + " is out of view inside " + name(box));
        break;
      }
    }
  }

  const spacing = [];
  for (const el of all) {
    const s = cs(el);
    for (const p of ["paddingTop", "paddingLeft", "marginTop", "marginBottom", "rowGap", "columnGap"]) { const v = parseFloat(s[p]); if (v > 0) spacing.push(v); }
  }
  const onBase = (b) => spacing.filter((v) => v % b === 0).length / (spacing.length || 1);
  const bases = [4, 5, 6, 8].map((b) => [b, onBase(b)]).sort((x, y) => y[1] - x[1]);

  const empties = [], broken = [];
  let picture = 0;
  for (const el of document.querySelectorAll("img, svg, video, canvas, picture")) {
    if (!seen(el) || el.parentElement?.closest("svg")) continue;
    const r = el.getBoundingClientRect();
    picture += r.width * r.height;
    if (el.matches("img") && el.complete && el.naturalWidth === 0) broken.push(el.getAttribute("src") || name(el));
  }
  for (const el of all) {
    if (/url\(/.test(cs(el).backgroundImage)) { const r = el.getBoundingClientRect(); picture += r.width * r.height; }
  }
  const media = "img, picture, video, canvas, svg, iframe, object, input, select, textarea, button, [data-placeholder]";
  for (const el of all) {
    if (el.hasAttribute("data-placeholder")) placeholders.push(el.getAttribute("data-placeholder") || el.textContent.trim().slice(0, 80));
    if (specimen(el) || el.matches("html, body, input, select, textarea, button, hr, progress, meter, pre, code, " + media)) continue;
    const s = cs(el), r = el.getBoundingClientRect();
    if (r.width < 100 || r.height < 60 || /absolute|fixed/.test(s.position) || el.closest('[aria-hidden="true"]')) continue;
    const drawn = color(s.backgroundColor).a > 0 || s.boxShadow !== "none" || (parseFloat(s.borderLeftWidth) > 0 && parseFloat(s.borderRightWidth) > 0 && parseFloat(s.borderTopWidth) > 0);
    if (drawn && s.backgroundImage === "none" && !el.textContent.trim() && !el.querySelector(media)) empties.push(name(el));
  }

  // Patterns aren't banned. Each one needs a decision in the handbook.
  const patterns = new Set();
  for (const el of all) if (!specimen(el) && /gradient/.test(cs(el).backgroundImage) && el.getBoundingClientRect().width >= 80) patterns.add("gradient");
  const emoji = /\p{Emoji_Presentation}|\p{Extended_Pictographic}️/u;
  if (texted.some((el) => [...el.childNodes].some((n) => n.nodeType === 3 && emoji.test(n.textContent)))) patterns.add("emoji");
  const labels = texted.map((el) => el.textContent.trim());
  if (labels.some((t) => /^step\s*0?\d+\b/i.test(t)) || labels.filter((t) => /^0[1-9][.)]?$/.test(t)).length >= 2) patterns.add("step");
  for (const el of all) {
    if (specimen(el) || !/flex|grid/.test(cs(el).display)) continue;
    const kids = [...el.children].filter(seen);
    const rounded = kids.filter((k) => parseFloat(cs(k).borderTopLeftRadius) >= 8);
    if (kids.length >= 3 && rounded.length === kids.length && Math.max(...kids.map((k) => k.getBoundingClientRect().width)) - Math.min(...kids.map((k) => k.getBoundingClientRect().width)) < 4) patterns.add("card");
  }

  // Every color drawn, on every side, for the handbook check.
  for (const el of all) {
    if (specimen(el)) continue;
    const s = cs(el), bg = color(s.backgroundColor);
    if (bg.a === 1) colors[hex(bg)] = 1;
    for (const side of ["Top", "Right", "Bottom", "Left"]) {
      if (parseFloat(s["border" + side + "Width"]) > 0 && s["border" + side + "Style"] !== "none") { const c = color(s["border" + side + "Color"]); if (c.a === 1) colors[hex(c)] = 1; }
    }
  }

  // Colors in drawings and gradients, which the color check above doesn't see. A logo keeps
  // its own colors.
  const drawnColors = {};
  const solidColor = (v) => { if (/^rgb\(/.test(v)) { const c = color(v); if (c.a === 1) drawnColors[hex(c)] = 1; } };
  for (const el of document.querySelectorAll("svg *")) {
    if (el.closest('[data-specimen], [data-placeholder], [class*="logo" i], [id*="logo" i], [aria-label*="logo" i]') || !(el.matches("stop") ? el.closest("svg") : el).checkVisibility({ checkVisibilityCSS: true })) continue;
    const s = cs(el);
    // Only what is painted: fill on shapes that have an inside, stroke where it has width,
    // stop colors on gradient stops. Groups and other containers report the default black.
    if (el.closest("clipPath, mask")) continue;
    if (el.matches("path, rect, circle, ellipse, polygon, polyline, text, tspan, textPath") && !/^url\(/.test(s.fill) && parseFloat(s.fillOpacity) > 0) solidColor(s.fill);
    if (el.matches("path, rect, circle, ellipse, line, polyline, polygon, text, tspan, textPath") && parseFloat(s.strokeWidth) > 0 && parseFloat(s.strokeOpacity) > 0) solidColor(s.stroke);
    if (el.matches("stop")) solidColor(s.stopColor);
  }
  for (const el of all) {
    if (specimen(el)) continue;
    for (const m of cs(el).backgroundImage.matchAll(/rgb\([^)]*\)/g)) solidColor(m[0]);
  }

  // All text in the page, hidden or not, with whether a reader can get to it.
  const blocks = {};
  const walker = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT);
  for (let n = walker.nextNode(); n; n = walker.nextNode()) {
    const p = n.parentElement;
    if (!n.textContent.trim() || p.closest("script, style, noscript, template, svg, [data-placeholder]")) continue;
    // A mobile menu's own toggle is part of the pattern, not new copy.
    const toggle = p.closest("button, [role=button]");
    if (toggle && (toggle.hasAttribute("aria-expanded") || toggle.hasAttribute("aria-controls") || /menu|navigation/i.test(toggle.getAttribute("aria-label") || ""))) continue;
    const text = n.textContent;
    const reachable = seen(p) || !!p.closest('nav, header, menu, details, dialog, [role="menu"], [role="dialog"], [role="navigation"], [popover], [class*="menu" i], [class*="drawer" i]');
    blocks[text] = (blocks[text] || false) || reachable;
  }
  return {
    sideways: document.documentElement.scrollWidth - innerWidth,
    contrast: [...contrast].map(([k, v]) => k + " is " + v), pixelTexts, solid, unmeasured, fonts: Object.keys(fonts), sizes: Object.keys(sizes).map(Number).sort((a, b) => a - b),
    longLines, small, tight: tight.length, cut, base: bases[0][0], onBase: bases[0][1], spacingCount: spacing.length,
    empties: [...new Set(empties)], broken, placeholders, patterns: [...patterns], colors: Object.keys(colors), drawnColors: Object.keys(drawnColors), spacing,
    picture: picture / Math.max(1, document.documentElement.scrollWidth * document.documentElement.scrollHeight),
    words: document.body.innerText.trim().split(/\s+/).length, blocks,
    drawn: document.querySelectorAll("svg, img").length,
    emoji: (document.body.textContent.match(/\p{Emoji_Presentation}|\p{Extended_Pictographic}️/gu) || []).length,
    ...(() => {
  const monoRe = /mono|courier|consolas|inconsolata|cousine|menlo|andale|jetbrains|space mono|plex mono|source code|roboto mono|ui-monospace/i;
  let monoNodes = 0;
  const pxList = [];
  for (const el of texted) {
    const s = cs(el);
    if (monoRe.test(s.fontFamily)) monoNodes++;
    pxList.push(parseFloat(s.fontSize) || 16);
  }
  pxList.sort((a, b) => a - b);
  const medianPx = pxList.length ? pxList[Math.floor(pxList.length / 2)] : 16;
  const paper = color(cs(document.body).backgroundColor);
  const warm = paper.a === 1 && paper.r >= 220 && paper.g >= 200 && paper.b >= 170 && paper.r >= paper.g && paper.g + 4 >= paper.b && paper.r - paper.b >= 14 && paper.r - paper.b < 90;
  let hair = 0;
  for (const el of all) {
    const s = cs(el);
    const sides = ["Top", "Right", "Bottom", "Left"].map((side) => parseFloat(s["border" + side + "Width"]) || 0);
    if (sides.some((w) => w > 0 && w <= 1.05)) hair++;
  }
  let imagery = 0;
  for (const el of document.querySelectorAll("img, svg, video, canvas, picture")) {
    if (!seen(el) || (el.parentElement && el.parentElement.closest("svg"))) continue;
    const r = el.getBoundingClientRect();
    if (r.width >= 80 && r.height >= 80) imagery++;
  }
  for (const el of all) {
    const img = cs(el).backgroundImage;
    if (/url\(/.test(img)) imagery++;
  }
  window.scrollTo({ top: 0, left: 0, behavior: "instant" });
  const vh = innerHeight, vw = innerWidth, area = Math.max(1, vw * vh);
  const boxShare = (r) => {
    const visH = Math.min(r.bottom, vh) - Math.max(r.top, 0);
    const visW = Math.min(r.right, vw) - Math.max(r.left, 0);
    if (visW < 8 || visH < 8) return 0;
    return (visW * visH) / area;
  };
  // The dominant element is what is big, not the box around it: a heading counts by the
  // bounds of its letters, a picture by its own box. A tall empty section counts for nothing.
  let hero = 0, heroKind = "none", heroWide = false, heroRect = null, heroEl = null;
  const consider = (r, kind, el) => { const s = boxShare(r); if (s > hero) { hero = s; heroKind = kind; heroWide = r.width >= vw * 0.9; heroRect = { left: r.left, top: r.top, right: r.right, bottom: r.bottom }; heroEl = el; } };
  for (const el of document.querySelectorAll("h1, h2")) {
    if (!seen(el)) continue;
    const words = document.createRange();
    words.selectNodeContents(el);
    consider(words.getBoundingClientRect(), "type", el);
  }
  const mediaSel = "img, svg, video, canvas, picture";
  for (const el of document.querySelectorAll(mediaSel)) {
    if (el.parentElement?.closest("svg, picture") || !seen(el)) continue;
    const r = el.getBoundingClientRect();
    if (r.width >= 80 && r.height >= 80) consider(r, "media", el);
  }
  for (const el of all) if (/url\(/.test(cs(el).backgroundImage)) consider(el.getBoundingClientRect(), "media", el);
  // A type hero's own contrast: the letters' color against the first solid ground behind them.
  let heroTypeRatio = null;
  if (heroKind === "type" && heroEl) {
    const glyphs = [heroEl, ...heroEl.querySelectorAll("*")].filter((e) => [...e.childNodes].some((n) => n.nodeType === 3 && n.textContent.trim()));
    const ground = (e) => { for (let a = e; a; a = a.parentElement) { const c = color(cs(a).backgroundColor); if (c.a === 1) return c; } return { r: 255, g: 255, b: 255, a: 1 }; };
    const ratios = glyphs.map((g) => { const f = lum(color(cs(g).color)), b = lum(ground(g)); return (Math.max(f, b) + 0.05) / (Math.min(f, b) + 0.05); });
    if (ratios.length) heroTypeRatio = Math.max(...ratios);
  }
  // Top-level blocks, to compare their height at 1440 and 375.
  const mainEl = document.querySelector("main");
  const sections = [...document.body.children, ...(mainEl ? mainEl.children : [])]
    .filter((el) => el !== mainEl && !el.matches("script, style, template") && seen(el))
    .map((el) => ({ key: name(el) + ":" + [...el.parentElement.children].indexOf(el), h: Math.round(el.getBoundingClientRect().height) }));
  const tables = [...document.querySelectorAll("table")].filter(seen).map((t) => ({
    name: name(t), display: cs(t).display,
    cols: Math.max(0, ...[...t.rows].map((row) => [...row.cells].filter(seen).length)),
    wide: t.getBoundingClientRect().width > innerWidth + 1,
  }));
  const rasters = [...document.querySelectorAll("img")].filter(seen).map((i) => i.currentSrc || i.src).filter((s) => /\.(jpe?g|png|webp|avif|gif)(\?|#|$)/i.test(s));
  for (const el of all) for (const m of cs(el).backgroundImage.matchAll(/url\("?([^")]+)"?\)/g)) if (/\.(jpe?g|png|webp|avif|gif)(\?|#|$)/i.test(m[1])) rasters.push(m[1]);

  // A split hero: the first screen is two side-by-side columns, one holding the headline.
  let split = false;
  for (const el of all) {
    if (!/flex|grid/.test(cs(el).display)) continue;
    const box = el.getBoundingClientRect();
    if (box.top > vh * 0.5 || !el.querySelector("h1")) continue;
    const cols = [...el.children].filter((k) => seen(k) && k.getBoundingClientRect().width >= vw * 0.3);
    if (cols.length !== 2) continue;
    const [a, b] = cols.map((k) => k.getBoundingClientRect());
    if (a.top < b.bottom && b.top < a.bottom && (a.right <= b.left + 4 || b.right <= a.left + 4)) { split = true; break; }
  }

  // Below the hero: does anything show the product, a proof or a detail, or is it only
  // headings and paragraphs? The hero is the top-level block that holds the h1.
  let block = document.querySelector("h1");
  while (block && block.parentElement && !block.parentElement.matches("body, main")) block = block.parentElement;
  const fold = block ? Math.min(vh, block.getBoundingClientRect().bottom) : vh;
  const below = (el) => el.getBoundingClientRect().top >= fold - 1;
  const belowText = texted.filter(below).length;
  let showing = 0;
  for (const el of document.querySelectorAll(mediaSel)) {
    if (el.parentElement?.closest("svg, picture") || !seen(el) || !below(el)) continue;
    const r = el.getBoundingClientRect();
    if (r.width >= 80 && r.height >= 80) showing++;
  }
  for (const el of document.querySelectorAll("table, form, iframe, dl")) if (seen(el) && below(el)) showing++;
  for (const el of all) if (below(el) && /url\(/.test(cs(el).backgroundImage)) showing++;
  return {
    landing: document.body.hasAttribute("data-landing") || document.documentElement.hasAttribute("data-landing"),
    hero, heroKind, heroWide, heroRect, heroTypeRatio, split, belowText, showing,
    sections, tables, rasters, pageHeight: document.documentElement.scrollHeight,
    warm, hair, imagery, medianPx,
    monoShare: monoNodes / Math.max(1, texted.length),
  };
  })(),
  };
};

// Look checks, at rest at the top of the page: text cut off, sticking out of its box or
// shape, or run over by another drawing or line of text; the tic counter; and one sample
// element per font family, for the rendering check.
const look = (hates) => {
  window.scrollTo({ top: 0, left: 0, behavior: "instant" });
  const cs = (el) => getComputedStyle(el);
  const name = (el) => el.tagName.toLowerCase() + (el.id ? "#" + el.id : "") + [...(el.classList || [])].slice(0, 2).map((c) => "." + c).join("");
  const seen = (el) => el.checkVisibility({ checkOpacity: false, checkVisibilityCSS: true }) && el.getBoundingClientRect().width > 0;
  const color = (c) => { const p = (c.match(/[\d.]+/g) || [0, 0, 0, 0]).map(Number); return { r: p[0], g: p[1], b: p[2], a: p.length > 3 ? p[3] : 1 }; };
  const at = (r) => ({ x: Math.max(0, r.left + scrollX - 12), y: Math.max(0, r.top + scrollY - 12), w: (r.right - r.left) + 24, h: (r.bottom - r.top) + 24 });
  const snip = (t) => '"' + t.trim().replace(/\s+/g, " ").slice(0, 40) + '"';
  const meets = (a, b) => a.left < b.right && b.left < a.right && a.top < b.bottom && b.top < a.bottom;
  const union = (rs) => rs.reduce((u, r) => ({ left: Math.min(u.left, r.left), right: Math.max(u.right, r.right), top: Math.min(u.top, r.top), bottom: Math.max(u.bottom, r.bottom) }), { left: Infinity, right: -Infinity, top: Infinity, bottom: -Infinity });
  const issues = [], tics = [];
  const all = [...document.querySelectorAll("body, body *")].filter((el) => !el.closest("svg, script, style, noscript, template") && seen(el));
  const texted = all.filter((el) => [...el.childNodes].some((n) => n.nodeType === 3 && n.textContent.trim()));
  const ownText = (el) => [...el.childNodes].filter((n) => n.nodeType === 3).map((n) => n.textContent).join(" ");
  // Each line of an element's own text, trimmed to the height of its letters.
  const inkOf = (el) => {
    const px = parseFloat(cs(el).fontSize), out = [];
    for (const n of el.childNodes) {
      if (n.nodeType !== 3 || !n.textContent.trim()) continue;
      const r = document.createRange(); r.selectNodeContents(n);
      for (const b of r.getClientRects()) {
        if (b.width < 2) continue;
        const mid = b.top + b.height / 2;
        out.push({ left: b.left + 1, right: b.right - 1, top: mid - px * 0.35, bottom: mid + px * 0.35 });
      }
    }
    return out;
  };

  // Text hidden on purpose for screen readers (a 1px clipped box) isn't cut off.
  const forReaders = (el) => {
    for (let a = el; a && a !== document.body; a = a.parentElement) {
      const s = cs(a), r = a.getBoundingClientRect();
      if ((r.width <= 2 || r.height <= 2) && /hidden|clip/.test(s.overflowX + s.overflowY)) return true;
      if (s.clip && s.clip !== "auto") return true;
      if (/inset\((50|100)%/.test(s.clipPath)) return true;
    }
    return false;
  };
  const inks = [];
  for (const el of texted) {
    if (forReaders(el)) continue;
    const s = cs(el), ink = inkOf(el);
    if (!ink.length) continue;
    inks.push({ el, ink });
    const box = union(ink);
    const drawn = color(s.backgroundColor).a > 0 || parseFloat(s.borderTopWidth) > 0 || parseFloat(s.borderLeftWidth) > 0;
    const clips = /hidden|clip/.test(s.overflowX + s.overflowY) || s.textOverflow === "ellipsis";
    const over = !/inline$/.test(s.display) && (el.scrollWidth > el.clientWidth + 1 || (clips && el.scrollHeight > el.clientHeight + 2));
    if (over && clips) { issues.push({ rule: "text-clipped", text: name(el) + " " + snip(ownText(el)) + " is cut off by its own box", rect: at(el.getBoundingClientRect()) }); continue; }
    if (over && drawn && el !== document.body) { issues.push({ rule: "text-overflow", text: name(el) + " " + snip(ownText(el)) + " sticks out of its box", rect: at(union([el.getBoundingClientRect(), box])) }); continue; }
    for (let a = el.parentElement; a && a !== document.body && a !== document.documentElement; a = a.parentElement) {
      const as = cs(a);
      if (!/hidden|clip/.test(as.overflowX + as.overflowY)) continue;
      const b = a.getBoundingClientRect();
      if (box.right > b.right + 1 || box.left < b.left - 1 || box.bottom > b.bottom + 1 || box.top < b.top - 1) issues.push({ rule: "text-clipped", text: name(el) + " " + snip(ownText(el)) + " is cut off inside " + name(a), rect: at(b) });
      break;
    }
  }
  for (let i = 0; i < inks.length; i++) for (let j = i + 1; j < inks.length; j++) {
    const a = inks[i], b = inks[j];
    if (a.el.contains(b.el) || b.el.contains(a.el)) continue;
    if (a.ink.some((r) => b.ink.some((q) => meets(r, q)))) issues.push({ rule: "text-overlap", text: name(a.el) + " " + snip(ownText(a.el)) + " and " + name(b.el) + " " + snip(ownText(b.el)) + " run over each other", rect: at(union([...a.ink, ...b.ink])) });
  }

  // SVG text against the shape it sits on, the edge of its drawing, and whatever crosses it.
  const toUser = (el, x, y) => {
    const m = el.getScreenCTM(), svg = el.ownerSVGElement;
    if (!m || !svg) return null;
    const p = svg.createSVGPoint(); p.x = x; p.y = y;
    return p.matrixTransform(m.inverse());
  };
  const inFill = (sh, x, y) => { const p = toUser(sh, x, y); return !!p && sh.isPointInFill(p); };
  const inStroke = (sh, x, y) => { const p = toUser(sh, x, y); return !!p && sh.isPointInStroke(p); };
  const before = (a, b) => !!(a.compareDocumentPosition(b) & Node.DOCUMENT_POSITION_FOLLOWING);
  for (const svg of document.querySelectorAll("svg")) {
    if (svg.parentElement?.closest("svg") || !seen(svg)) continue;
    const vb = svg.getBoundingClientRect();
    const shapes = [...svg.querySelectorAll("rect, circle, ellipse, polygon, polyline, path, line")].filter((e) => !e.closest("defs, clipPath, mask, pattern, symbol, marker"));
    const texts = [...svg.querySelectorAll("text")].filter((t) => !t.closest("defs, symbol, clipPath, mask") && t.getBoundingClientRect().width > 0);
    for (const t of texts) {
      const r = t.getBoundingClientRect(), label = "svg text " + snip(t.textContent);
      if (r.left < vb.left - 1 || r.right > vb.right + 1 || r.top < vb.top - 1 || r.bottom > vb.bottom + 1) { issues.push({ rule: "text-clipped", text: label + " runs past the edge of its drawing", rect: at(r) }); continue; }
      const cx = (r.left + r.right) / 2, cy = r.top + r.height * 0.55;
      let host = null, hostArea = Infinity;
      for (const sh of shapes) {
        if (!before(sh, t) || sh.matches("line, polyline")) continue;
        const ss = cs(sh);
        if (ss.fill === "none" || parseFloat(ss.fillOpacity) === 0) continue;
        const b = sh.getBoundingClientRect(), area = b.width * b.height;
        if (area >= vb.width * vb.height * 0.9 || area >= hostArea) continue;
        if (inFill(sh, cx, cy)) { host = sh; hostArea = area; }
      }
      if (host) {
        const edge = [[r.left + 2, cy], [r.right - 2, cy], [cx, r.top + r.height * 0.3], [cx, r.bottom - r.height * 0.3]];
        if (edge.some(([x, y]) => !inFill(host, x, y))) issues.push({ rule: "text-overflow", text: label + " sticks out of the " + host.tagName + " it sits on", rect: at(union([r, host.getBoundingClientRect()])) });
      }
      const pts = [];
      for (let y = r.top + r.height * 0.25; y <= r.bottom - r.height * 0.3; y += 3) for (let x = r.left + 1; x <= r.right - 1; x += 3) pts.push([x, y]);
      for (const sh of shapes) {
        if (sh === host || !meets(sh.getBoundingClientRect(), r)) continue;
        const ss = cs(sh);
        const stroked = ss.stroke !== "none" && parseFloat(ss.strokeWidth) > 0 && parseFloat(ss.strokeOpacity) > 0;
        const covers = !before(sh, t) && !sh.matches("line, polyline") && ss.fill !== "none" && parseFloat(ss.fillOpacity) > 0;
        if (!stroked && !covers) continue;
        if (pts.some(([x, y]) => (stroked && inStroke(sh, x, y)) || (covers && inFill(sh, x, y)))) {
          issues.push({ rule: "text-overlap", text: label + " is crossed by a " + sh.tagName, rect: at(union([r, sh.getBoundingClientRect()])) });
          break;
        }
      }
      for (const u of texts) {
        if (u === t || !before(t, u)) continue;
        const q = u.getBoundingClientRect();
        const inset = (b) => ({ left: b.left + 1, right: b.right - 1, top: b.top + b.height * 0.25, bottom: b.bottom - b.height * 0.3 });
        if (meets(inset(r), inset(q))) issues.push({ rule: "text-overlap", text: label + " and svg text " + snip(u.textContent) + " run over each other", rect: at(union([r, q])) });
      }
    }
  }

  // Tics: habits a model adds on its own. Not banned; each needs a why or a fix.
  const bodyPx = parseFloat(cs(document.body).fontSize) || 16;
  const tic = (kind, el, text) => tics.push({ kind, text: name(el) + (text ? " " + snip(text) : "") });
  const numbered = [];
  for (const el of texted) {
    const s = cs(el), px = parseFloat(s.fontSize), t = el.textContent.trim(), words = t.split(/\s+/).length;
    const small = px <= Math.max(14, bodyPx * 0.85);
    const caps = s.textTransform === "uppercase" || (t === t.toUpperCase() && /[A-Z]{3}/.test(t));
    const spaced = parseFloat(s.letterSpacing) >= px * 0.05;
    const next = el.nextElementSibling;
    if (small && (caps || spaced) && words <= 6 && next && /^H[1-3]$/.test(next.tagName)) tic("eyebrow", el, t);
    if (/^(0\d|\d{1,2})[.)]?$|^\d{1,2}\s*\/\s*\d{1,2}$/.test(t)) numbered.push(el);
    const r = el.getBoundingClientRect();
    if (/inline/.test(s.display) && words <= 3 && small && (color(s.backgroundColor).a > 0 || parseFloat(s.borderTopWidth) > 0) && parseFloat(s.borderTopLeftRadius) >= Math.min(8, r.height / 2)) tic("badge", el, t);
  }
  // Decorative numbering counts 1, 2, 3 (or 01, 02, 03) along same-styled elements;
  // a column of measurements doesn't.
  const runs = new Map();
  for (const el of numbered) {
    const k = el.tagName + "." + el.className;
    if (!runs.has(k)) runs.set(k, []);
    runs.get(k).push(el);
  }
  for (const els of runs.values()) {
    const ns = els.map((el) => parseInt(el.textContent.trim(), 10));
    if (els.length >= 2 && ns[0] <= 1 && ns.every((n, i) => !i || n === ns[i - 1] + 1)) for (const el of els) tic("numbering", el, el.textContent);
  }
  const STOP = new Set("the and for with your you our are this that from into over have has not".split(" "));
  const wordsOf = (t) => new Set((t.toLowerCase().match(/[a-z0-9']{3,}/g) || []).filter((w) => !STOP.has(w)));
  const overlap = (a, b) => { const x = wordsOf(a), y = wordsOf(b); return x.size ? [...x].filter((w) => y.has(w)).length / x.size : 0; };
  for (const h of document.querySelectorAll("h1, h2, h3")) {
    const n = h.nextElementSibling;
    if (!seen(h) || !n || !seen(n) || !/^(P|H[2-6]|DIV|SPAN)$/.test(n.tagName)) continue;
    const hw = wordsOf(h.textContent), nw = wordsOf(n.textContent);
    if (hw.size >= 2 && nw.size <= hw.size * 4 && [...hw].filter((w) => nw.has(w)).length / hw.size >= 0.6) tic("redundant subtitle", n, n.textContent);
  }
  for (const cap of document.querySelectorAll("figcaption")) {
    const pic = cap.closest("figure")?.querySelector("img[alt], svg[aria-label]");
    const said = pic && (pic.getAttribute("alt") || pic.getAttribute("aria-label"));
    if (said && seen(cap) && overlap(cap.textContent, said) >= 0.6) tic("caption", cap, cap.textContent);
  }
  for (const el of all) {
    const s = cs(el), r = el.getBoundingClientRect();
    if (r.width >= 4 && r.width <= 14 && Math.abs(r.width - r.height) < 2 && parseFloat(s.borderTopLeftRadius) >= r.width * 0.4 && color(s.backgroundColor).a > 0 && !el.textContent.trim()) tic("status dot", el, "");
    const blur = Math.max(0, ...[...s.boxShadow.matchAll(/(-?[\d.]+)px\s+(-?[\d.]+)px\s+([\d.]+)px/g)].map((m) => +m[3]));
    if ((s.boxShadow !== "none" && blur >= 12) || /drop-shadow|blur\(/.test(s.filter) || (s.textShadow !== "none" && /-?[\d.]+px\s+-?[\d.]+px\s+([1-9][\d.]*)px/.test(s.textShadow))) tic("glow", el, ownText(el));
  }
  const hay = [document.body.innerText, ...[...document.querySelectorAll("[class], [id], [alt], [aria-label]")].map((e) => [e.getAttribute("class"), e.id, e.getAttribute("alt"), e.getAttribute("aria-label")].filter(Boolean).join(" "))].join("\n");
  for (const h of hates) {
    let re; try { re = new RegExp(h.re, "i"); } catch (e) { continue; }
    const m = hay.match(re);
    if (m) tics.push({ kind: "owner hates " + h.id, text: h.label + ': found "' + m[0].slice(0, 40) + '"', hate: h });
  }

  // One sample element per first font family, and whether a web font backs it.
  const fams = new Map();
  for (const el of texted) {
    const f = cs(el).fontFamily.split(",")[0].replace(/["']/g, "").trim();
    if (fams.has(f)) continue;
    el.setAttribute("data-vf", String(fams.size));
    fams.set(f, { family: f, index: fams.size, sample: name(el) + " " + snip(ownText(el)) });
  }
  const faces = {};
  for (const ff of document.fonts) { const f = ff.family.replace(/["']/g, "").trim().toLowerCase(); faces[f] = faces[f] === "loaded" ? "loaded" : ff.status; }
  // The copy that makes claims: not drawings, not a product mock marked data-sample, not
  // the copyright line.
  const copy = document.body.cloneNode(true);
  copy.querySelectorAll("svg, script, style, noscript, template, [data-sample], [aria-hidden='true']").forEach((e) => e.remove());
  copy.querySelectorAll("p, li, h1, h2, h3, h4, h5, h6, td, th, dt, dd, div, a, button, figcaption, span").forEach((e) => e.append(" \n"));
  const claimText = copy.textContent.replace(/©\s*\d{4}(\s*[-–]\s*\d{4})?/g, "");
  return { issues, tics, claimText, fonts: [...fams.values()].map((x) => ({ ...x, face: faces[x.family.toLowerCase()] || "none" })) };
};

const open = async (browser, target, width) => {
  const page = await browser.newPage({ viewport: { width, height: 900 } });
  page.setDefaultTimeout(60000);
  await page.goto(target, { waitUntil: "load", timeout: 45000 });
  await page.evaluate(() => document.fonts.ready);
  await page.evaluate(async () => {
    for (let y = 0; y < document.body.scrollHeight; y += 600) { window.scrollTo(0, y); await new Promise((r) => setTimeout(r, 100)); }
    window.scrollTo(0, 0);
  });
  await page.waitForTimeout(600);
  return page;
};

const focusGaps = async (page) => {
  const missing = [];
  for (let i = 0; i < 15; i++) {
    await page.keyboard.press("Tab");
    const r = await page.evaluate(() => {
      const el = document.activeElement;
      if (!el || el === document.body) return null;
      const s = getComputedStyle(el);
      return { name: el.tagName.toLowerCase() + (el.id ? "#" + el.id : ""), shown: (s.outlineStyle !== "none" && parseFloat(s.outlineWidth) > 0) || s.boxShadow !== "none" };
    });
    if (!r) break;
    if (!r.shown) missing.push(r.name);
  }
  return [...new Set(missing)];
};

const stripEmoji = (t) => t.replace(/\p{Emoji_Presentation}|\p{Extended_Pictographic}️?|️|‍/gu, "");
const norm = (t) => stripEmoji(t).toLowerCase().replace(/\s+/g, " ").trim();

const px = (v) => { const m = v.trim().match(/^([\d.]+)(px|rem)$/); return m ? +m[1] * (m[2] === "rem" ? 16 : 1) : null; };
const normValue = (v) => v.toLowerCase().replace(/["']/g, "").replace(/\s*,\s*/g, ",").replace(/\s+/g, " ").trim().replace(/#([0-9a-f])([0-9a-f])([0-9a-f])\b/g, "#$1$1$2$2$3$3");

const tokensOf = () => {
  const raw = fs.readFileSync(stylePath, "utf8");
  const lines = raw.split("\n");
  const start = lines.findIndex((l) => /^## tokens/i.test(l));
  const body = start < 0 ? "" : lines.slice(start + 1).join("\n");
  const colors = [...body.matchAll(/#[0-9a-f]{3,8}\b/gi)].map((m) => {
    let v = m[0].slice(1).toLowerCase();
    if (v.length <= 4) v = [...v].map((c) => c + c).join("");
    return [0, 2, 4].map((i) => parseInt(v.slice(i, i + 2), 16));
  });
  const fonts = new Set();
  for (const m of body.matchAll(/--font[\w-]*\s*:\s*([^;\n]+)/gi)) m[1].split(",").forEach((f) => fonts.add(f.trim().replace(/["']/g, "").toLowerCase()));
  const vars = new Map();
  for (const m of body.matchAll(/(--[\w-]+)\s*:\s*([^;]+);/g)) {
    if (!vars.has(m[1])) vars.set(m[1], new Set());
    vars.get(m[1]).add(m[2].trim());
  }
  const named = (re) => [...vars].filter(([n]) => re.test(n)).flatMap(([, vs]) => [...vs]);
  const scale = (re) => { const vs = named(re); return { fluid: vs.some((v) => /clamp|calc|vw|var\(/.test(v)), values: vs.map(px).filter((v) => v !== null) }; };
  // What a decision says it does: its title, Decision and Why, without what it rejects.
  const decisions = [...raw.matchAll(/^(### .*|- \*\*(?:Decision|Why):\*\*.*)$/gm)].map((m) => m[1]).join("\n");
  const said = decisions.split(/[.;\n]/).map((s) => s.toLowerCase()).filter((s) => !/\b(no|not|never|without|avoid\w*|ban\w*|don't|instead of|rather than)\b/.test(s));
  return {
    colors, fonts, vars, said,
    sizes: scale(/^--(font-size|fs|text|size|type)\b/), spacing: scale(/^--(space|spacing|gap|sp|pad|padding|margin)\b/),
    print: crypto.createHash("sha256").update(decisions.split("\n").filter((l) => /Decision:/.test(l)).join("\n") + body).digest("hex"),
  };
};

// The page, its own stylesheets and its style tags, as loaded.
const buildOf = async (page, target) => {
  const read = async (u) => {
    if (u.startsWith("file:")) { const file = fileURLToPath(u); return { file, text: fs.readFileSync(file, "utf8") }; }
    const r = await page.request.get(u);
    return { file: null, text: await r.text() };
  };
  const clean = target.split(/[#?]/)[0];
  const hrefs = await page.evaluate(() => ({ links: [...document.querySelectorAll('link[rel~="stylesheet"]')].map((l) => l.href), styles: [...document.querySelectorAll("style")].map((s) => s.textContent).join("\n") }));
  const origin = new URL(clean).origin;
  const parts = [], files = [];
  for (const u of [clean, ...hrefs.links.filter((h) => h.startsWith("file:") || new URL(h).origin === origin)]) {
    try { const got = await read(u.split(/[#?]/)[0]); parts.push(got.text); if (got.file) files.push(got.file); } catch (e) { /* a missing stylesheet is its own problem */ }
  }
  parts.push(hrefs.styles);
  return { print: crypto.createHash("sha256").update(parts.join("\n")).digest("hex"), files };
};

(async () => {
  const browser = await chromium.launch();
  const lines = [];
  const fail = (rule, text, inherited) => lines.push("FAIL " + rule + ": " + text + (inherited ? " (also in the source)" : ""));

  const wide = await measure_(browser, url, 1440);
  const phone = await measure_(browser, url, 375);
  if (wide.split) wide.patterns.push("split");
  let source = null, sourcePhone = null;
  if (sourceUrl) { source = await measure_(browser, sourceUrl, 1440); sourcePhone = await measure_(browser, sourceUrl, 375); }
  const was = (rule) => source && rule(source, sourcePhone);

  if (process.env.PRE.trim()) lines.push(process.env.PRE.trim());
  for (const [w, m, s] of [[1440, wide, source], [375, phone, sourcePhone]]) {
    if (m.sideways > 0) fail("sideways-scroll", m.sideways + "px at " + w, s && s.sideways > 0);
  }
  const contrast = [...new Map(wide.contrast.concat(phone.contrast).map((c) => [c.split(" is ")[0], c])).values()];
  const pair = (c) => c.split(" is ")[0];
  for (const c of contrast) fail("contrast", c, source && source.contrast.concat(sourcePhone.contrast).map(pair).includes(pair(c)));
  if (wide.fonts.length > 3) fail("typefaces", wide.fonts.length + " (" + wide.fonts.join(", ") + ")", was((s) => s.fonts.length > 3));
  const near = wide.sizes.filter((v, i) => i && v / wide.sizes[i - 1] < 1.08);
  if (near.length >= 3 || wide.sizes.length > 10) fail("type-scale", wide.sizes.length + " sizes: " + wide.sizes.join(", "), was((s) => s.sizes.length > 10));
  for (const l of [...new Set(wide.longLines)].slice(0, 5)) fail("line-length", l);
  for (const l of [...new Set(phone.small)].slice(0, 8)) fail("touch-target", l + " at 375", was((s, p) => p.small.includes(l)));
  for (const [w, m, s] of [[1440, wide, source], [375, phone, sourcePhone]])
    for (const l of [...new Set(m.cut)].slice(0, 8)) fail("control-cut-off", l + " at " + w + ": a control must be whole and in view without scrolling sideways", s && s.cut.includes(l));
  for (const e of wide.empties.concat(phone.empties).filter((v, i, a) => a.indexOf(v) === i)) fail("empty-box", e + " has nothing in it");
  for (const b of wide.broken) fail("broken-image", b);
  const focusPage = await open(browser, url, 1440);
  const handbook = stylePath ? tokensOf() : null;
  if (handbook) {
    // A token the page gives another value: it wasn't built from this handbook.
    const names = [...handbook.vars.keys()];
    const declared = await focusPage.evaluate((names) => names.map((n) => getComputedStyle(document.documentElement).getPropertyValue(n).trim()), names);
    let found = 0;
    names.forEach((n, i) => {
      if (!declared[i]) return;
      found++;
      const wanted = [...handbook.vars.get(n)];
      if (wanted.some((v) => /var\(|calc\(/.test(v))) return;
      if (!wanted.map(normValue).includes(normValue(declared[i]))) fail("token-drift", n + " is " + declared[i] + " in the page, " + wanted.join(" or ") + " in the handbook");
    });
    if (names.length && !found) lines.push("WARN tokens: the page declares none of the handbook's tokens, so only its colors and sizes can be compared");

    const label = path.basename(stylePath);
    const build = await buildOf(focusPage, url);
    const recordPath = path.join(out, "build-record.json");
    let record = null;
    try { record = JSON.parse(fs.readFileSync(recordPath, "utf8")); } catch (e) { /* first run */ }
    let late = false;
    if (record) {
      late = record.handbook !== handbook.print && record.build === build.print;
      if (late) fail("style-after-build", "the decisions or tokens in " + label + " changed and the page and its stylesheets didn't; rebuild from it");
    } else if (build.files.length) {
      const newest = Math.max(...build.files.map((f) => fs.statSync(f).mtimeMs));
      late = fs.statSync(stylePath).mtimeMs > newest;
      if (late) fail("style-after-build", label + " is newer than the page and its stylesheets; build from it");
    }
    if (!late) fs.writeFileSync(recordPath, JSON.stringify({ handbook: handbook.print, build: build.print }, null, 2) + "\n");
  }
  const gaps = await focusGaps(focusPage);
  if (gaps.length) fail("focus", "no visible ring on " + gaps.join(", "));

  if (source) {
    const here = {}, there = {};
    for (const [k, v] of Object.entries(wide.blocks)) if (norm(k)) here[norm(k)] = v || phone.blocks[k] || false;
    for (const [k, v] of Object.entries(phone.blocks)) if (norm(k)) here[norm(k)] = here[norm(k)] || v;
    for (const [k, v] of Object.entries(source.blocks)) if (norm(k)) there[norm(k)] = v;
    const joinedHere = Object.keys(here).join(" | "), joinedThere = Object.keys(there).join(" | ");
    for (const t of Object.keys(there).filter((t) => there[t] && !joinedHere.includes(t)).slice(0, 8)) fail("text-removed", '"' + t.slice(0, 80) + '"');
    for (const t of Object.keys(here).filter((t) => !joinedThere.includes(t)).slice(0, 8)) fail("text-added", '"' + t.slice(0, 80) + '"');
    for (const t of Object.keys(there).filter((t) => there[t] && here[t] === false).slice(0, 8)) fail("text-hidden", '"' + t.slice(0, 80) + '" can\'t be reached at either width');
    if (source.emoji > wide.emoji) lines.push("INFO better: " + (source.emoji - wide.emoji) + " emoji " + (wide.drawn > source.drawn ? "replaced by drawn icons" : "removed") + "; no text changed by this");
  }

  if (stylePath) {
    const t = handbook;
    const near_ = (hexv) => { const v = [1, 3, 5].map((i) => parseInt(hexv.slice(i, i + 2), 16)); return t.colors.some((c) => Math.hypot(v[0] - c[0], v[1] - c[1], v[2] - c[2]) < 6); };
    for (const c of [...new Set(wide.colors.concat(phone.colors))].filter((c) => !near_(c)).slice(0, 8)) fail("off-token", "color " + c + " isn't in ## Tokens");
    const generic = new Set(["serif", "sans-serif", "monospace", "system-ui", "-apple-system", "ui-sans-serif", "ui-monospace", "ui-serif", "cursive", "fantasy"]);
    if (t.fonts.size) for (const f of wide.fonts) if (!t.fonts.has(f.toLowerCase()) && !generic.has(f.toLowerCase())) fail("off-token", 'font "' + f + "\" isn't in ## Tokens");
    for (const c of [...new Set(wide.drawnColors.concat(phone.drawnColors))].filter((c) => !near_(c)).slice(0, 8)) fail("off-token", "color " + c + " in a drawing or gradient isn't in ## Tokens");
    if (t.sizes.values.length >= 3 && !t.sizes.fluid) {
      const onScale = (v, scale) => scale.some((s) => Math.abs(s - v) <= 0.5);
      for (const v of [...new Set(wide.sizes.concat(phone.sizes))].filter((v) => !onScale(v, t.sizes.values)).slice(0, 8)) fail("off-token", "text size " + v + "px isn't in ## Tokens");
    } else lines.push("INFO tokens: text sizes not compared, ## Tokens has no fixed size scale");
    if (t.spacing.values.length >= 3 && !t.spacing.fluid) {
      const used = wide.spacing, on = used.filter((v) => t.spacing.values.some((s) => Math.abs(s - v) <= 0.5)).length;
      const share = on / (used.length || 1);
      if (used.length >= 20 && share < 0.7) lines.push("WARN spacing: only " + Math.round(share * 100) + "% of spacing values are on the scale in ## Tokens");
    } else lines.push("INFO tokens: spacing not compared, ## Tokens has no fixed spacing scale");
    const words = { gradient: /gradient|ombr[eé]/, emoji: /emoji/, step: /numbered|sequence|\bstep (number|label)/, card: /\bcards?\b|\bpanels?\b|\btiles?\b/, split: /\bsplit\b|two[- ]columns?|side by side/ };
    for (const p of wide.patterns) if (!t.said.some((s) => words[p].test(s))) fail("unreasoned", "the page uses a " + p + " pattern, and no decision says it does and why");
  }

  // Warm paper, mono-led type, hairline rules, small text, no imagery. Four of the five is
  // the same look with one trait swapped. Not banned: an owner answer that asks for it
  // clears the flag. "You decide" does not.
  const traits = (m) => [m.warm, m.monoShare >= 0.2, m.hair >= 5, m.medianPx <= 15, m.imagery === 0];
  const cluster = (m) => traits(m).filter(Boolean).length >= 4;
  const ownerClearsDefault = (raw) => {
    const qBody = (raw.split(/^## /m).find((s) => s.startsWith("Questions asked")) || "");
    const real = new Set();
    for (const m of qBody.matchAll(/^- \*\*Q(\d+):\*\*.*$/gm)) {
      const ans = (m[0].split(/Answer:/i)[1] || "");
      if (/Answer:/i.test(m[0]) && !/\b(i don'?t know|you decide|delegat)/i.test(ans)) real.add(m[1]);
    }
    if (!real.size) return false;
    const look = /\b(paper|beige|cream|vellum|mono(?:space)?|typewriter|hairline|1px|rules?|no (?:photos?|images?|illustrations?|imagery)|type only|small (?:type|text|body))\b/i;
    for (const entry of raw.split(/^### /m).slice(1)) {
      const source = ((entry.match(/^- \*\*Source:\*\*\s*(.*)$/m) || [])[1] || "");
      const cited = [...source.matchAll(/Q(\d+)/g)].map((x) => x[1]);
      if (cited.some((n) => real.has(n)) && look.test(entry)) return true;
    }
    return false;
  };
  if ((cluster(wide) || cluster(phone)) && !(stylePath && ownerClearsDefault(fs.readFileSync(stylePath, "utf8")))) {
    const names = ["warm off-white paper", "monospace-led type", "hairline rules", "small text", "no imagery"];
    const hit = traits(cluster(wide) ? wide : phone).map((t, i) => (t ? names[i] : null)).filter(Boolean);
    fail("document-default", hit.join(", ") + ": " + hit.length + " of the shared default's five traits; this look needs an owner why, not an assumption");
  }
  const prelude = stylePath ? (fs.readFileSync(stylePath, "utf8").split(/^## Decisions/m)[0] || "") : "";
  const landing = wide.landing || phone.landing || /\blanding\b/i.test(prelude);
  if (landing) {
    for (const [w, m] of [[1440, wide], [375, phone]]) {
      if (m.hero < 0.2) fail("hero-scale", "at " + w + " the largest type, image, product or illustration in the first viewport covers " + Math.round(m.hero * 100) + "% of it; a landing needs one dominant element, at least a fifth of that viewport");
    }
    if (wide.belowText && !wide.showing) fail("prose-body", "below the hero the landing is only headings and paragraphs; one section must show the product, a proof or a detail (a picture, a drawing, a table, a spec list or a form)");
  }
  const layout = (m) => (m.split ? "split hero" : m.heroKind === "type" ? "type-led hero" : m.heroWide ? "full-bleed picture hero" : m.heroKind === "media" ? "picture-led hero" : "no hero");
  lines.push("INFO layout: " + layout(wide) + " at 1440, " + layout(phone) + " at 375; " + wide.showing + " things shown below the hero");

  const raw = stylePath ? fs.readFileSync(stylePath, "utf8") : "";
  const said = stylePath ? handbook.said : [];
  const saysIt = (re) => said.some((s) => re.test(s));
  // An owner answer (not "you decide") or a taste-file entry cited by a decision whose
  // Decision or Why has a sentence matching `look` (and `about`, when given).
  const ownerBacked = (look, about) => {
    const real = new Set();
    const qBody = raw.split(/^## /m).find((s) => s.startsWith("Questions asked")) || "";
    for (const m of qBody.matchAll(/^- \*\*Q(\d+):\*\*.*$/gm)) {
      const ans = m[0].split(/Answer:/i)[1] || "";
      if (/Answer:/i.test(m[0]) && !/\b(i don'?t know|you decide|delegat)/i.test(ans)) real.add("Q" + m[1]);
    }
    for (const m of (raw.split(/^## /m).find((s) => s.startsWith("Owner taste")) || "").matchAll(/^- \*\*([HW]\d+):\*\*/gm)) real.add(m[1]);
    return raw.split(/^### /m).slice(1).some((entry) => {
      const source = (entry.match(/^- \*\*Source:\*\*\s*(.*)$/m) || [])[1] || "";
      const cited = [...source.matchAll(/\b(Q\d+|[HW]\d+)\b/g)].map((x) => x[1]);
      const said_ = [...entry.matchAll(/^- \*\*(?:Decision|Why):\*\*(.*)$/gm)].map((x) => x[1]).join(" ").split(/[.;]/);
      return cited.some((c) => real.has(c)) && said_.some((s) => look.test(s) && (!about || about.test(s)));
    });
  };

  // Fonts: what rendered, at both widths. A system font or a fallback is not the page
  // that was designed, on someone else's machine.
  const fontFails = new Map();
  for (const [w, m] of [[1440, wide], [375, phone]]) for (const f of m.look.fonts) {
    const generic = /^(serif|sans-serif|monospace|cursive|fantasy|system-ui|ui-[a-z-]+|-apple-system|blinkmacsystemfont)$/i.test(f.family);
    let why = null;
    if (generic) why = "the page names no font, only the generic " + f.family;
    else if (f.face !== "loaded") why = "no web font backs it (" + (f.face === "none" ? "no @font-face" : "its @font-face is " + f.face) + ")" + (f.rendered ? ", so it rendered in " + f.rendered : "") + "; on another system it falls back";
    else if (f.custom === false) why = "its web font loaded but the text rendered in " + (f.rendered || "a fallback");
    if (why && !fontFails.has(f.family)) fontFails.set(f.family, '"' + f.family + '" at ' + w + " (" + f.sample + "): " + why);
  }
  for (const v of fontFails.values()) fail("font-fallback", v);

  // Text that is cut off, sticks out of its box or shape, or is run over.
  const seenIssue = new Set();
  for (const [w, m] of [[1440, wide], [375, phone]]) for (const i of m.look.issues) {
    if (seenIssue.has(i.rule + i.text)) continue;
    seenIssue.add(i.rule + i.text);
    if (seenIssue.size > 16) break;
    fail(i.rule, i.text + " at " + w + (i.crop ? " (crop: " + i.crop + ")" : ""));
  }

  // The hero against its ground. A washed-out hero needs an owner why.
  const ratioOf = (m) => (m.heroRatio == null ? "not measured" : m.heroRatio.toFixed(2) + ":1");
  if (wide.heroKind) lines.push("INFO hero: " + ratioOf(wide) + " against its ground at 1440, " + ratioOf(phone) + " at 375");
  if (landing) {
    const washed = [[1440, wide], [375, phone]].filter(([, m]) => m.heroRatio != null && m.heroRatio < (m.heroKind === "type" ? 3 : 1.6));
    if (washed.length && !ownerBacked(/\b(quiet|pale|soft|tonal|low[- ]contrast|grey on grey|gray on gray|washed|muted|faded|misty)\b/i, /\b(hero|first screen|first viewport|dominant)\b/i)) {
      const [w, m] = washed[0];
      fail("hero-washed", "at " + w + " the hero's " + (m.heroKind === "type" ? "letters" : "main tone") + " and its ground are " + m.heroRatio.toFixed(2) + ":1 apart; a dominant element needs to stand off its background, or an owner why for a quiet hero");
    }
  }

  // Phones: wide tables become cards or a reduced table, and no block grows out of
  // proportion to its desktop height.
  for (const t of phone.tables) {
    if (t.display === "table" && (t.cols >= 4 || t.wide) && !said.some((s) => /table/.test(s) && /(phone|mobile|375|small screen)/.test(s))) fail("table-mobile", t.name + " is a " + t.cols + "-column table at 375; make each row a card or reduce the columns, or say why in a decision");
  }
  const desk = new Map(wide.sections.map((s) => [s.key, s.h]));
  for (const s of phone.sections) {
    const d = desk.get(s.key);
    if (d && d >= 40 && s.h > 900 && s.h / d > 3) fail("section-growth", s.key.replace(/:\d+$/, "") + " is " + s.h + "px at 375, " + (s.h / d).toFixed(1) + "x its " + d + "px at 1440; reflow it so it doesn't become a scroll");
  }
  lines.push("INFO length: " + wide.pageHeight + "px at 1440, " + phone.pageHeight + "px at 375 (" + (phone.pageHeight / Math.max(1, wide.pageHeight)).toFixed(1) + "x)");

  // Tics: listed, never removed. Each needs a decision that names it, or a fix.
  const ticWords = { eyebrow: /eyebrow|kicker|overline/, numbering: /number(ed|ing)/, "redundant subtitle": /subtitle|subhead|standfirst/, caption: /caption/, badge: /badge|pill|chip/, "status dot": /status dot|\bdots?\b/, glow: /glow|shadow/ };
  const ticSeen = new Set();
  let ticCount = 0, ticOk = 0;
  for (const t of wide.look.tics.concat(phone.look.tics)) {
    if (ticSeen.has(t.kind + t.text)) continue;
    ticSeen.add(t.kind + t.text);
    ticCount++;
    const re = t.hate ? new RegExp(t.hate.re + "|\\b" + t.hate.id + "\\b", "i") : ticWords[t.kind];
    if (stylePath && saysIt(re)) { ticOk++; continue; }
    if (stylePath) fail("tic", t.kind + ": " + t.text + "; give it a why in a decision, or take it out");
    else lines.push("WARN tic: " + t.kind + ": " + t.text);
  }
  if (ticCount) lines.push("INFO tics: " + ticCount + " found, " + ticOk + " with a why");

  // Copy claims only what the brief or the handbook supports: numbers, speeds,
  // integrations, superlatives.
  const briefPath = stylePath ? path.join(path.dirname(stylePath), "style", "brief.md") : "";
  if (briefPath && fs.existsSync(briefPath)) {
    const support = (fs.readFileSync(briefPath, "utf8") + "\n" + raw).toLowerCase();
    const bare = support.replace(/,/g, "");
    const copy = wide.look.claimText;
    const claims = new Set();
    for (const m of copy.matchAll(/\d[\d,.:]*\d/g)) { const n = m[0].replace(/[.,:]$/, ""); if (!support.includes(n.toLowerCase()) && !bare.includes(n.replace(/,/g, ""))) claims.add(n); }
    for (const m of copy.matchAll(/\b(?:[Ii]ntegrates? with|[Ww]orks with|[Cc]onnects? (?:to|with)|[Ss]yncs? with|[Pp]lugs? into)\s+([A-Z][\w&-]*(?:\.[\w&-]+)*)/g)) if (!support.includes(m[1].toLowerCase())) claims.add(m[0]);
    for (const m of copy.matchAll(/\b(fastest|best[- ]in[- ]class|industry[- ]leading|world[- ]class|#1|number one|guaranteed|award[- ]winning|trusted by|\d+x faster)\b/gi)) if (!support.includes(m[0].toLowerCase())) claims.add(m[0]);
    for (const c of [...claims].slice(0, 10)) fail("unsupported-claim", '"' + c + '" is on the page but not in the brief or ' + path.basename(stylePath) + "; copy may only claim what they support");
  }

  // Photography: every raster picture is credited with its source; a handbook that
  // chose photos gets real ones, not placeholders.
  if (stylePath) {
    const credits = (raw.split(/^## /m).find((s) => s.startsWith("Photo credits")) || "").split("\n");
    for (const src of [...new Set(wide.rasters.concat(phone.rasters))]) {
      let file = src;
      try { file = decodeURIComponent(path.basename(new URL(src, url).pathname)); } catch (e) { /* keep */ }
      if (!credits.some((l) => l.includes(file) && /https?:\/\//.test(l))) fail("photo-credit", file + " has no line in ## Photo credits with its source URL");
    }
    // Chosen means a Decision line says photographs, not a Why that mentions one.
    const chosen = [...raw.matchAll(/^- \*\*Decision:\*\*(.*)$/gm)].flatMap((m) => m[1].toLowerCase().split(/[.;]/))
      .some((s) => /\bphoto(graph)?s?\b/.test(s) && !/\b(no|not|never|without|instead of|rather than)\b/.test(s));
    if (chosen && !wide.rasters.length) fail("photo-missing", "the handbook chooses photographs and the page has none; use real, license-free photos, credited in ## Photo credits");
    if (chosen && wide.placeholders.length) fail("photo-missing", "the handbook chooses photographs and the page still has placeholders");
  }

  for (const w of process.env.WARNINGS.split("\n").filter((l) => l.trim())) lines.push(w);
  if (phone.tight) lines.push("WARN touch-target: " + phone.tight + " controls are between 24 and 44px at 375");
  if (wide.spacingCount >= 20 && wide.onBase < 0.6) lines.push("WARN spacing: only " + Math.round(wide.onBase * 100) + "% of spacing values sit on a " + wide.base + "px base");
  lines.push("INFO contrast: " + (wide.solid + wide.overPixels) + " text elements measured at 1440, " + wide.overPixels + " of them from pixels" + (wide.unmeasured ? "; " + wide.unmeasured + " not measured (gradient-filled, blended or covered text): check those by eye" : ""));
  lines.push("INFO spacing: " + Math.round(wide.onBase * 100) + "% of " + wide.spacingCount + " values on a " + wide.base + "px base");
  lines.push("INFO type: " + wide.fonts.length + " typefaces (" + wide.fonts.join(", ") + "), sizes " + wide.sizes.join(", "));
  lines.push("INFO image and text: pictures cover " + Math.round(wide.picture * 100) + "% of the page, " + wide.words + " words");
  for (const p of [...new Set(wide.placeholders)]) lines.push('INFO placeholder: "' + p + '" must be in the asset list');
  if (wide.patterns.length) lines.push("INFO patterns: " + wide.patterns.join(", "));

  const fails = lines.join("\n").split("\n").filter((l) => l.startsWith("FAIL")).length;
  lines.push("Result: " + (fails ? "FAIL (" + fails + ")" : "PASS"));
  fs.writeFileSync(path.join(out, "report.md"), lines.join("\n") + "\n");
  console.log(lines.join("\n"));
  await browser.close();
  process.exit(fails ? 1 : 0);
})().catch((e) => { console.error(e.message); process.exit(2); });

// Text over a picture: hide the glyphs (only their fill, so currentColor keeps working),
// capture, then measure each line of text against the worst tenth of the pixels behind it.
async function sampleContrast(browser, page, texts) {
  await page.addStyleTag({ content: "*,*::before,*::after{-webkit-text-fill-color:transparent!important;-webkit-text-stroke:0!important;text-shadow:none!important;text-decoration-color:transparent!important;transition:none!important;animation:none!important;caret-color:transparent!important}" });
  await page.waitForTimeout(100);
  const data = (await page.screenshot({ fullPage: true, timeout: 60000 })).toString("base64");
  const blank = await browser.newPage();
  blank.setDefaultTimeout(60000);
  const found = await blank.evaluate(async ({ data, texts }) => {
    const img = new Image();
    img.src = "data:image/png;base64," + data;
    await img.decode();
    const lin = (v) => { v /= 255; return v <= 0.03928 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4; };
    const lum = (r, g, b) => 0.2126 * lin(r) + 0.7152 * lin(g) + 0.0722 * lin(b);
    const worst = new Map();
    for (const t of texts) {
      const ratios = [];
      for (const r of t.rects) {
        // Inset, so the sample stays behind the glyphs and off the edges of the line box.
        const y = Math.round(r.y + r.h * 0.15), x = Math.round(r.x), w = Math.round(r.w), h = Math.round(r.h * 0.7);
        if (w < 1 || h < 1 || x >= img.width || y >= img.height) continue;
        const c = document.createElement("canvas");
        c.width = w; c.height = h;
        const g = c.getContext("2d", { willReadFrequently: true });
        g.drawImage(img, -x, -y);
        const d = g.getImageData(0, 0, w, h).data;
        const stride = Math.max(1, Math.floor(Math.sqrt((w * h) / 1500)));
        for (let py = 0; py < h; py += stride) for (let px = 0; px < w; px += stride) {
          const i = (py * w + px) * 4;
          const mix = (fg, bg) => fg * t.alpha + bg * (1 - t.alpha);
          const b = lum(d[i], d[i + 1], d[i + 2]), f = lum(mix(t.fg.r, d[i]), mix(t.fg.g, d[i + 1]), mix(t.fg.b, d[i + 2]));
          ratios.push((Math.max(f, b) + 0.05) / (Math.min(f, b) + 0.05));
        }
      }
      if (!ratios.length) continue;
      ratios.sort((a, b) => a - b);
      const ratio = ratios[Math.floor(ratios.length * 0.1)];
      const large = t.px >= 24 || (t.px >= 18.66 && t.weight >= 700);
      const key = t.name + " " + t.hex;
      if (ratio < (large ? 3 : 4.5) && (!worst.has(key) || worst.get(key).ratio > ratio)) worst.set(key, { ratio, px: t.px });
    }
    return [...worst].map(([k, v]) => k + " over a gradient or image is " + v.ratio.toFixed(2) + ":1 at " + v.px + "px, in the worst tenth of the pixels behind it");
  }, { data, texts: texts.map((t) => ({ fg: t.fg, alpha: t.alpha, hex: t.hex, name: t.name, px: t.px, weight: t.weight, rects: t.rects })) });
  await blank.close();
  return found;
}

async function measure_(browser, target, width) {
  const page = await open(browser, target, width);
  const result = await page.evaluate(measure);
  result.overPixels = result.pixelTexts.length;
  if (result.overPixels) result.contrast.push(...await sampleContrast(browser, page, result.pixelTexts));
  result.look = await page.evaluate(look, hates);

  // What really rendered each family: a web font, a local font, or a fallback.
  const cdp = await page.context().newCDPSession(page);
  try {
    await cdp.send("DOM.enable"); await cdp.send("CSS.enable");
    const { root } = await cdp.send("DOM.getDocument", { depth: -1 });
    for (const f of result.look.fonts) {
      const { nodeId } = await cdp.send("DOM.querySelector", { nodeId: root.nodeId, selector: '[data-vf="' + f.index + '"]' });
      if (!nodeId) continue;
      const { fonts } = await cdp.send("CSS.getPlatformFontsForNode", { nodeId });
      f.rendered = fonts.map((x) => x.familyName + (x.isCustomFont ? " (web)" : " (local)")).join(", ");
      f.custom = fonts.some((x) => x.isCustomFont && x.glyphCount > 0);
    }
  } catch (e) { /* older Chromium: the FontFace status still applies */ }
  await cdp.detach().catch(() => {});

  // A crop of each text problem, so it can be seen without hunting.
  fs.mkdirSync(path.join(out, "crops"), { recursive: true });
  const size = await page.evaluate(() => ({ w: document.documentElement.scrollWidth, h: document.documentElement.scrollHeight }));
  let n = 0;
  for (const issue of result.look.issues.slice(0, 12)) {
    const r = issue.rect, x = Math.max(0, r.x), y = Math.max(0, r.y);
    const clip = { x, y, width: Math.max(8, Math.min(r.w, size.w - x)), height: Math.max(8, Math.min(r.h, size.h - y)) };
    const file = path.join("crops", issue.rule + "-" + width + "-" + n++ + ".png");
    try { await page.screenshot({ path: path.join(out, file), clip, fullPage: true }); issue.crop = file; } catch (e) { /* off the page */ }
  }

  // The hero against its ground, in pixels: the middle tone inside its box against the
  // middle tone of a band around it.
  if (result.heroKind === "media" && result.heroRect) {
    try {
      await page.evaluate(() => window.scrollTo(0, 0));
      const data = (await page.screenshot({ timeout: 60000 })).toString("base64");
      const blank = await browser.newPage();
      blank.setDefaultTimeout(60000);
      result.heroRatio = await blank.evaluate(async ({ data, r, ground }) => {
        const img = new Image(); img.src = "data:image/png;base64," + data; await img.decode();
        const c = document.createElement("canvas"); c.width = img.width; c.height = img.height;
        const g = c.getContext("2d", { willReadFrequently: true }); g.drawImage(img, 0, 0);
        const d = g.getImageData(0, 0, c.width, c.height).data;
        const lin = (v) => { v /= 255; return v <= 0.03928 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4; };
        const lumAt = (x, y) => { const i = (y * c.width + x) * 4; return 0.2126 * lin(d[i]) + 0.7152 * lin(d[i + 1]) + 0.0722 * lin(d[i + 2]); };
        const L = Math.max(0, Math.round(r.left)), T = Math.max(0, Math.round(r.top)), R = Math.min(c.width - 1, Math.round(r.right)), B = Math.min(c.height - 1, Math.round(r.bottom));
        const inside = [], ring = [], band = 32;
        for (let y = Math.max(0, T - band); y <= Math.min(c.height - 1, B + band); y += 3) for (let x = Math.max(0, L - band); x <= Math.min(c.width - 1, R + band); x += 3) {
          (x >= L && x <= R && y >= T && y <= B ? inside : ring).push(lumAt(x, y));
        }
        const median = (a) => { a.sort((p, q) => p - q); return a[Math.floor(a.length / 2)]; };
        if (!inside.length) return null;
        const a = median(inside), b = ring.length > 20 ? median(ring) : ground;
        return (Math.max(a, b) + 0.05) / (Math.min(a, b) + 0.05);
      }, { data, r: result.heroRect, ground: 1 });
      await blank.close();
    } catch (e) { /* a timed-out capture leaves heroRatio null; the INFO line says so */ }
  } else if (result.heroKind === "type") result.heroRatio = result.heroTypeRatio;

  await page.close();
  return result;
}
JS
