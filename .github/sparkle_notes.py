"""Render the signed Sparkle description separately from GitHub's release notes."""

import os
import re
from html import escape
from pathlib import Path


def changes(markdown, highlights):
    """Use optional editor highlights or the PR titles in GitHub's change list."""
    custom = [item.strip() for item in highlights.split("|") if item.strip()]
    if custom:
        return custom

    titles = []
    for line in markdown.splitlines():
        # GitHub appends the author and PR URL to each change.
        match = re.fullmatch(r"[*-] (.+) by @\S+ in https://github\.com/\S+/pull/\d+", line.strip())
        if not match:
            continue

        title = match[1].replace("**", "").replace("`", "").strip()
        # Separate conventional commit types from the text shown in the app.
        prefix = re.match(r"^(\w+)(?:\([^)]+\))?!?:\s+", title)
        if prefix:
            kind = prefix[1].lower()
            if kind in {"ci", "build", "chore", "test", "docs", "refactor", "style"}:
                continue
            if kind in {"feat", "fix", "perf"}:
                verb = {"feat": "New", "fix": "Fixed", "perf": "Improved"}[kind]
                title = f"{verb}: {title[prefix.end():]}"

        # Keep user changes when a title also describes release infrastructure.
        title = re.split(r" and (?:sign|publish|package|deploy) ", title, flags=re.I)[0].strip()
        if not title or re.search(r"\b(CI|workflows?|GitHub Actions|appcast|pull request)\b|https?://", title, re.I):
            continue

        titles.append(title.replace("Sparkle updates", "app updates"))
    return titles


def render(version, repository, titles):
    """Keep the HTML self-contained and escape all release text."""
    sections = {"New features": [], "Improvements": [], "Fixes": []}
    for title in titles:
        verb = title.split()[0].lower().rstrip(":")
        heading = "Improvements"
        if verb in {"add", "new", "introduce", "enable"}:
            heading = "New features"
        elif verb in {"fix", "fixed", "prevent", "resolve"}:
            heading = "Fixes"
        sections[heading].append(f"<li>{escape(title)}</li>")

    content = "".join(
        f"<h2>{heading}</h2><ul>{''.join(items)}</ul>"
        for heading, items in sections.items() if items
    )
    if not content:
        content = "<p>See the full changelog for details about this release.</p>"

    url = escape(f"https://github.com/{repository}/releases/tag/v{version}")
    return f"""<!doctype html>
<html lang="en"><head><meta charset="utf-8">
<style>
:root {{ color-scheme: light dark; }}
body {{ font: 13px/1.45 -apple-system, sans-serif; margin: 14px 18px; }}
h1 {{ font-size: 18px; margin: 0 0 12px; }}
h2 {{ font-size: 13px; margin: 12px 0 4px; }}
ul {{ margin: 0; padding-left: 19px; }}
li {{ margin: 3px 0; overflow-wrap: anywhere; }}
li::marker {{ color: #7771dc; }}
a {{ color: #315dc7; text-decoration: none; }}
@media (prefers-color-scheme: dark) {{ a {{ color: #91baff; }} }}
</style></head><body>
<h1>👻 What’s new in {escape(version)}</h1>
{content}
<p><a href="{url}">View full changelog on GitHub ↗</a></p>
</body></html>"""


if __name__ == "__main__":
    notes = Path("notes.md").read_text(encoding="utf-8")
    print(render(os.environ["VERSION"], os.environ["GITHUB_REPOSITORY"],
                 changes(notes, os.getenv("HIGHLIGHTS", ""))))
