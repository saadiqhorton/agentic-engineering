#!/usr/bin/env python3
"""Check the files left by the headless eval sessions."""

import argparse
import re
from pathlib import Path

FIXTURES = Path(__file__).resolve().parent / "fixtures"
CASES = ("new-project", "existing-repo", "legacy-spec-repo")
REQUIRED_SPECS = (
    "00-overview.md",
    "06-ui-design.md",
    "07-architecture.md",
    "08-milestones.md",
)
RESERVED_NUMBERS = {name[:2] for name in REQUIRED_SPECS}
EXTRA_SPEC = re.compile(r"[0-9]{2}-[a-z0-9]+(?:-[a-z0-9]+)*\.md")
RETIRED_REFERENCES = re.compile(
    r"01-data-and-sync|02-agent-and-tools|03-memory-and-context|"
    r"04-commands-and-skills|05-review-video|source[ -]video",
    re.IGNORECASE,
)


def read_text(path):
    return path.read_text(encoding="utf-8", errors="replace") if path.is_file() else ""


def has_heading(path, heading):
    pattern = rf"^ {{0,3}}#{{1,6}}[ \t]+{re.escape(heading)}(?:[ \t]+#+)?[ \t]*$"
    return re.search(pattern, read_text(path), re.MULTILINE) is not None


def matches_fixture(original, actual):
    return actual.is_file() and original.read_bytes() == actual.read_bytes()


def assertions(repo, fixture, case):
    agentic = repo / ".agentic"
    spec = agentic / "spec"
    overview = spec / "00-overview.md"
    config = agentic / "config.md"
    guidance = repo / "AGENTS.md"
    for name in REQUIRED_SPECS:
        yield f".agentic/spec/{name} exists", (spec / name).is_file()
    yield ".agentic/config.md exists", config.is_file()
    yield "ticket backend is local", bool(
        re.search(r"^tickets:[ \t]+local[ \t]*$", read_text(config), re.MULTILINE)
    )
    yield "root agent guidance exists", guidance.is_file() or (
        (fixture / "CLAUDE.md").is_file() and (repo / "CLAUDE.md").is_file()
    )

    invalid_specs = [
        path.relative_to(spec).as_posix()
        for path in sorted(spec.rglob("*"))
        if not path.is_dir()
        and path.relative_to(spec).as_posix() not in REQUIRED_SPECS
        and (
            path.parent != spec
            or not EXTRA_SPEC.fullmatch(path.name)
            or path.name[:2] in RESERVED_NUMBERS
        )
    ]
    yield "extra spec filenames are valid" + problems(invalid_specs), not invalid_specs

    retired = [
        path.relative_to(repo).as_posix()
        for path in [*sorted(agentic.rglob("*")), guidance]
        if RETIRED_REFERENCES.search(path.relative_to(repo).as_posix())
        or RETIRED_REFERENCES.search(read_text(path))
    ]
    yield "no retired references in .agentic/ or AGENTS.md" + problems(retired), not retired
    yield "overview has How we'll test this heading", has_heading(overview, "How we'll test this")

    if case != "new-project":
        state = agentic / "state.md"
        yield ".agentic/state.md exists", state.is_file()
        yield "state has Baseline review heading", has_heading(state, "Baseline review")
        changed = [
            path.relative_to(fixture).as_posix()
            for path in sorted(fixture.rglob("*"))
            if path.is_file() and not matches_fixture(path, repo / path.relative_to(fixture))
        ]
        yield "original fixture files are byte-identical" + problems(changed), not changed

    if case == "legacy-spec-repo":
        legacy_spec = repo / "spec"
        original_spec = fixture / "spec"
        yield "root spec/ is unchanged", legacy_spec.is_dir() and {
            path.relative_to(legacy_spec) for path in legacy_spec.rglob("*")
        } == {
            path.relative_to(original_spec) for path in original_spec.rglob("*")
        } and all(
            matches_fixture(path, legacy_spec / path.relative_to(original_spec))
            for path in original_spec.rglob("*")
            if path.is_file()
        )
        yield "root state.md is unchanged", matches_fixture(fixture / "state.md", repo / "state.md")
        yield "tags and search spec was migrated", (spec / "01-tags-and-search.md").is_file()
        for heading in ("Must", "Decided", "Proposed"):
            yield f"migrated overview preserves {heading} heading", has_heading(overview, heading)


def problems(paths):
    return f" ({', '.join(paths)})" if paths else ""


def check(output, cases=CASES):
    """Print one line per assertion and return True if all pass."""
    passed = True
    for case in cases:
        for label, result in assertions(output / case / "repo", FIXTURES / case, case):
            print(f"{'PASS' if result else 'FAIL'} {case}: {label}")
            passed = passed and result
    return passed


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    parser.add_argument("cases", nargs="*", metavar="CASE")
    args = parser.parse_args()
    for case in args.cases:
        if case not in CASES:
            parser.error(f"unknown case: {case}")
    return 0 if check(args.output, args.cases or CASES) else 1


if __name__ == "__main__":
    raise SystemExit(main())
