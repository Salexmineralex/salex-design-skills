#!/usr/bin/env python3
"""Read and extend the owner's taste file: what they always hate and always want.

Usage:
  taste.py path                      print the file in use
  taste.py show                      print it (nothing if there is none yet)
  taste.py add hate|want "<item>" --why "<why>" --project "<project>" [--match "a|b"]

The file is $SALEX_TASTE, or ~/.salex-taste/taste.md. Each entry carries its why, the
date and the project it came from:

  - **H1:** Eyebrow labels over headings. Why: they announce instead of saying. Match: `eyebrow|kicker` (2026-11-20, v4 review)

Match is optional: a regular expression validate.sh looks for in the page's text, class
names and alt text. Only add an entry the owner agreed to; never silently.
"""
import datetime
import os
import re
import sys

HEADER = "# Owner taste\n\nWhat this owner always hates and always wants, across projects. A project's own answers in STYLE.md win over this file.\n\n## Always hate\n\n## Always want\n"
ENTRY = re.compile(r"^- \*\*([HW])(\d+):\*\*", re.M)


def path():
    return os.path.expanduser(os.environ.get("SALEX_TASTE") or "~/.salex-taste/taste.md")


def read():
    p = path()
    return open(p, encoding="utf-8").read() if os.path.exists(p) else ""


def add(kind, item, why, project, match):
    text = read() or HEADER
    letter = "H" if kind == "hate" else "W"
    n = max([int(m.group(2)) for m in ENTRY.finditer(text) if m.group(1) == letter] or [0]) + 1
    item = item.strip().rstrip(".")
    why = why.strip().rstrip(".")
    line = f"- **{letter}{n}:** {item}. Why: {why}."
    if match:
        line += f" Match: `{match}`"
    line += f" ({datetime.date.today().isoformat()}, {project})"
    heading = "## Always hate" if kind == "hate" else "## Always want"
    if heading not in text:
        text = text.rstrip("\n") + f"\n\n{heading}\n"
    head, _, rest = text.partition(heading)
    nxt = rest.find("\n## ")
    section, tail = (rest, "") if nxt < 0 else (rest[:nxt], rest[nxt:])
    section = section.rstrip("\n") + "\n" + line + "\n"
    text = head + heading + section + tail
    os.makedirs(os.path.dirname(path()) or ".", exist_ok=True)
    with open(path(), "w", encoding="utf-8") as f:
        f.write(text)
    print(line)


def main(argv):
    if not argv or argv[0] not in ("path", "show", "add"):
        print(__doc__)
        return 2
    if argv[0] == "path":
        print(path())
    elif argv[0] == "show":
        sys.stdout.write(read())
    else:
        if len(argv) < 3 or argv[1] not in ("hate", "want"):
            print(__doc__)
            return 2
        opts = {"--why": "", "--project": "", "--match": ""}
        rest = argv[3:]
        while rest:
            if rest[0] in opts and len(rest) > 1:
                opts[rest[0]] = rest[1]
                rest = rest[2:]
            else:
                print(f"unknown option: {rest[0]}", file=sys.stderr)
                return 2
        if not opts["--why"] or not opts["--project"]:
            print("an entry needs --why and --project", file=sys.stderr)
            return 2
        add(argv[1], argv[2], opts["--why"], opts["--project"], opts["--match"])
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
