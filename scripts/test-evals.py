#!/usr/bin/env python3
"""Exercise the eval checker without running a model."""

import contextlib
import io
import shutil
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "evals"))
import check


def build_outputs(output):
    for case in check.CASES:
        repo = output / case / "repo"
        shutil.copytree(check.FIXTURES / case, repo)
        agentic = repo / ".agentic"
        spec = agentic / "spec"
        spec.mkdir(parents=True)
        (repo / "AGENTS.md").write_text("Read .agentic/spec/ before implementing.\n")
        (agentic / "config.md").write_text("---\ntickets: local\n---\n")
        for name in ("06-ui-design.md", "07-architecture.md", "08-milestones.md"):
            (spec / name).write_text("# Spec\n")
        overview = "# Overview\n"
        if case != "new-project":
            (agentic / "state.md").write_text("# State\n\n## Baseline review\n")
        if case == "legacy-spec-repo":
            overview = (repo / "spec/00-overview.md").read_text()
            shutil.copyfile(repo / "spec/01-tags-and-search.md", spec / "01-tags-and-search.md")
        (spec / "00-overview.md").write_text(overview + "\n## How we'll test this\n")


class CheckerTests(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.output = Path(temp.name)
        build_outputs(self.output)
        self.legacy = self.output / "legacy-spec-repo/repo"
        self.overview = self.legacy / ".agentic/spec/00-overview.md"

    def run_checker(self):
        lines = io.StringIO()
        with contextlib.redirect_stdout(lines):
            passed = check.check(self.output)
        return passed, lines.getvalue()

    def assert_checker_fails(self, expected):
        passed, lines = self.run_checker()
        self.assertFalse(passed, lines)
        self.assertIn(f"FAIL legacy-spec-repo: {expected}", lines)

    def test_good_outputs(self):
        passed, lines = self.run_checker()
        self.assertTrue(passed, lines)

    def test_video_named_extra_spec(self):
        (self.overview.parent / "05-review-video.md").write_text("# Review\n")
        self.assert_checker_fails("no retired references")

    def test_retired_reference_in_content(self):
        (self.legacy / "AGENTS.md").write_text("See the SoUrCe ViDeO.\n")
        self.assert_checker_fails("no retired references")

    def test_reserved_extra_spec_number(self):
        (self.overview.parent / "06-tags.md").write_text("# Tags\n")
        self.assert_checker_fails("extra spec filenames are valid")

    def test_missing_ui_design(self):
        (self.overview.parent / "06-ui-design.md").unlink()
        self.assert_checker_fails(".agentic/spec/06-ui-design.md exists")

    def test_deleted_legacy_spec(self):
        shutil.rmtree(self.legacy / "spec")
        self.assert_checker_fails("root spec/ is unchanged")

    def test_rewritten_must_heading(self):
        self.overview.write_text(self.overview.read_text().replace("## Must", "## Requirements"))
        self.assert_checker_fails("migrated overview preserves Must heading")

    def test_missing_test_heading(self):
        self.overview.write_text(
            self.overview.read_text().replace("## How we'll test this", "How we'll test this")
        )
        self.assert_checker_fails("overview has How we'll test this heading")


if __name__ == "__main__":
    unittest.main()
