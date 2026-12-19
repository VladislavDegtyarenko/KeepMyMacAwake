import os
import subprocess
import tempfile
import unittest
from pathlib import Path


SCRIPT = Path(__file__).resolve().parents[1] / ".github/sparkle_notes.py"


class SparkleNotesTests(unittest.TestCase):
    def render(self, titles, highlights=""):
        """Run the release step with GitHub's generated Markdown format."""
        with tempfile.TemporaryDirectory() as folder:
            notes = Path(folder) / "notes.md"
            body = "## What's Changed\n" + "".join(
                f"* {title} by @author in https://github.com/user/app/pull/42\n" for title in titles
            ) + "## New Contributors\n**Full Changelog**: https://github.com/user/app/compare/v1...v2"
            notes.write_text(body)
            env = dict(os.environ, VERSION="1.3", GITHUB_REPOSITORY="user/app", HIGHLIGHTS=highlights)
            html = subprocess.check_output(["python3", SCRIPT], cwd=folder, env=env, text=True)
            self.assertEqual(notes.read_text(), body)
            return html

    def test_automatic_summary(self):
        html = self.render(["Run macOS CI and publish releases on demand",
                            "Add opt-in Sparkle updates and sign manual GitHub releases",
                            "Fix **battery** & power settings", "Improve contrast"])
        for text in ["New features", "Add opt-in app updates", "Fixes", "battery &amp; power",
                     "Improvements", "https://github.com/user/app/releases/tag/v1.3"]:
            self.assertIn(text, html)
        for text in ["CI", "sign manual", "@author", "/pull/", "Contributors", "**", "##"]:
            self.assertNotIn(text, html)

    def test_editor_override(self):
        html = self.render(["Add old feature"], "New language picker | Fix <script>]]> | ")
        self.assertNotIn("old feature", html)
        self.assertIn("&lt;script&gt;]]&gt;", html)
        self.assertEqual(html.count("<li>"), 2)

    def test_maintenance_release(self):
        html = self.render(["ci: rebuild", "docs: update README", "Update workflows"])
        self.assertNotIn("<ul>", html)
        self.assertIn("View full changelog", html)


if __name__ == "__main__":
    unittest.main()
