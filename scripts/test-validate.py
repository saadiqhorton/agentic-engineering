#!/usr/bin/env python3
"""Cheap unit tests for scripts/validate.py helpers and nested-object crash paths."""
import json
import subprocess
import sys
import tempfile
from pathlib import Path

# Import without running main().
sys.path.insert(0, str(Path(__file__).resolve().parent))
import validate


def check(name, ok):
    if not ok:
        print(f"FAIL: {name}")
        sys.exit(1)
    print(f"ok:   {name}")


def run_validate():
    return subprocess.run(
        [sys.executable, str(validate.ROOT / "scripts/validate.py")],
        capture_output=True,
        text=True,
    )


def assert_clean_fail(name, combined):
    check(f"{name}: exit is FAIL not crash", "FAIL:" in combined)
    check(f"{name}: no Traceback", "Traceback" not in combined)


def main():
    # load_json_object calls err(), which prints; keep this test's output to assertions only.
    def silent_err(msg):
        validate.errors.append(msg)
    validate.err = silent_err

    with tempfile.TemporaryDirectory() as td:
        td = Path(td)
        obj = td / "object.json"
        arr = td / "array.json"
        num = td / "number.json"
        bad = td / "bad.json"
        obj.write_text('{"name": "ok"}')
        arr.write_text('["not", "an", "object"]')
        num.write_text("42")
        bad.write_text("{not json")

        validate.errors.clear()
        d = validate.load_json_object(obj, "object.json")
        check("object returns dict", d == {"name": "ok"} and not validate.errors)

        validate.errors.clear()
        d = validate.load_json_object(arr, "array.json")
        check("array returns empty dict", d == {})
        check(
            "array is a clean FAIL, not a traceback",
            len(validate.errors) == 1 and "expected a JSON object, got list" in validate.errors[0],
        )

        validate.errors.clear()
        d = validate.load_json_object(num, "number.json")
        check(
            "number is a clean FAIL",
            d == {} and any("expected a JSON object, got int" in e for e in validate.errors),
        )

        validate.errors.clear()
        d = validate.load_json_object(bad, "bad.json")
        check(
            "invalid JSON is a clean FAIL",
            d == {} and any(e.startswith("bad.json:") for e in validate.errors),
        )

        # A non-object must not raise when a later .get() would have crashed.
        validate.errors.clear()
        d = validate.load_json_object(arr, "package.json")
        try:
            _ = d.get("pi", {}).get("skills")
        except AttributeError:
            print("FAIL: non-object still leads to AttributeError")
            sys.exit(1)
        check("non-object is safe for .get() chains", True)

        validate.errors.clear()
        nested = validate.as_obj([], "package.json pi")
        check("as_obj list returns {}", nested == {})
        check(
            "as_obj list is a clean FAIL",
            len(validate.errors) == 1 and "expected a JSON/YAML object, got list" in validate.errors[0],
        )
        validate.errors.clear()
        check("as_obj dict passes through", validate.as_obj({"a": 1}, "x") == {"a": 1} and not validate.errors)

        validate.errors.clear()
        check("as_list list passes through", validate.as_list([{"a": 1}], "x") == [{"a": 1}] and not validate.errors)
        validate.errors.clear()
        check("as_list MISSING is [] with no error", validate.as_list(validate.MISSING, "x") == [] and not validate.errors)
        validate.errors.clear()
        lst = validate.as_list("oops", "marketplace plugins")
        check(
            "as_list str is one clean FAIL, not per character",
            lst == [] and len(validate.errors) == 1 and "expected a JSON/YAML list, got str" in validate.errors[0],
        )
        validate.errors.clear()
        check(
            "as_list int is a clean FAIL",
            validate.as_list(5, "marketplace plugins") == []
            and len(validate.errors) == 1
            and "expected a JSON/YAML list, got int" in validate.errors[0],
        )

    # Subprocess fixtures: nested non-objects must exit 1 with FAIL:, never Traceback.
    pkg = validate.ROOT / "package.json"
    pkg_orig = pkg.read_text()
    try:
        data = json.loads(pkg_orig)
        data["pi"] = []
        pkg.write_text(json.dumps(data, indent=2) + "\n")
        r = run_validate()
        combined = (r.stdout or "") + (r.stderr or "")
        check("pi=[] subprocess exits 1", r.returncode == 1)
        assert_clean_fail("pi=[]", combined)
        check("pi=[] mentions package.json pi", "package.json pi" in combined)
    finally:
        pkg.write_text(pkg_orig)

    skill = validate.ROOT / "skills/spec-grill/SKILL.md"
    skill_orig = skill.read_text()
    try:
        # Frontmatter that parses to a YAML sequence instead of a mapping.
        skill.write_text("---\n- not: a mapping\n---\n\n# broken\n")
        r = run_validate()
        combined = (r.stdout or "") + (r.stderr or "")
        check("frontmatter sequence subprocess exits 1", r.returncode == 1)
        assert_clean_fail("frontmatter sequence", combined)
        check("frontmatter sequence mentions frontmatter", "frontmatter" in combined)
    finally:
        skill.write_text(skill_orig)

    # Empty-dict frontmatter is a mapping with no name/description: it must FAIL,
    # never be skipped as if the file were clean (regression: `if not fm: continue`).
    impl = validate.ROOT / "skills/implement/SKILL.md"
    impl_orig = impl.read_text()
    try:
        impl.write_text("---\n{}\n---\n\n# broken\n")
        r = run_validate()
        combined = (r.stdout or "") + (r.stderr or "")
        check("empty frontmatter subprocess exits 1", r.returncode == 1)
        check("empty frontmatter: no Traceback", "Traceback" not in combined)
        check("empty frontmatter FAILs the name mismatch", "!= folder" in combined)
        check("empty frontmatter FAILs the missing description", "description missing" in combined)
        check("empty frontmatter is not reported as ok", "ok:   skills/implement/SKILL.md" not in combined)
    finally:
        impl.write_text(impl_orig)

    # A non-list marketplace `plugins` must FAIL once, never crash or iterate chars.
    mkt = validate.ROOT / ".claude-plugin/marketplace.json"
    mkt_orig = mkt.read_text()
    for bad, name in [(5, "plugins=5"), ("oops", 'plugins="oops"')]:
        try:
            data = json.loads(mkt_orig)
            data["plugins"] = bad
            mkt.write_text(json.dumps(data, indent=2) + "\n")
            r = run_validate()
            combined = (r.stdout or "") + (r.stderr or "")
            check(f"claude marketplace {name} subprocess exits 1", r.returncode == 1)
            assert_clean_fail(f"claude marketplace {name}", combined)
            check(f"claude marketplace {name} names the field", "marketplace.json plugins" in combined)
            check(
                f"claude marketplace {name} emits exactly one list FAIL",
                sum("expected a JSON/YAML list" in line for line in combined.splitlines()) == 1,
            )
        finally:
            mkt.write_text(mkt_orig)

    check(
        "KEEP_FILENAME_RE matches keep this filename unless",
        bool(validate.KEEP_FILENAME_RE.search(
            "For other projects, keep this filename unless the user asks to rename it"
        )),
    )
    check(
        "KEEP_FILENAME_RE matches keep the filename unless",
        bool(validate.KEEP_FILENAME_RE.search(
            "keep the filename unless the user asks to rename it"
        )),
    )
    check(
        "KEEP_FILENAME_RE matches this filename is kept",
        bool(validate.KEEP_FILENAME_RE.search("This filename is kept. It is this project's work loop.")),
    )
    check(
        "KEEP_FILENAME_RE matches Filenames follow the source video's spec tree",
        bool(validate.KEEP_FILENAME_RE.search(
            "Filenames follow the source video's spec tree; fill them for the current project."
        )),
    )
    check(
        "KEEP_FILENAME_RE does not match rename-guardrail wording",
        not validate.KEEP_FILENAME_RE.search(
            "If a spec's filename or H1 does not describe its body, rename it. "
            "Do not add a sentence that the old filename is kept."
        ),
    )

    skill = validate.ROOT / "skills/spec-grill/SKILL.md"
    skill_orig = skill.read_text()
    try:
        skill.write_text(
            skill_orig
            + "\nFor other apps, keep the filename unless the user asks to rename it.\n"
        )
        r = run_validate()
        combined = (r.stdout or "") + (r.stderr or "")
        check("keep-filename instruction subprocess exits 1", r.returncode == 1)
        assert_clean_fail("keep-filename instruction", combined)
        check(
            "keep-filename instruction names spec-grill",
            "spec-grill/SKILL.md" in combined and "keep a leftover filename" in combined,
        )
    finally:
        skill.write_text(skill_orig)

    review = validate.ROOT / "skills/review-code/SKILL.md"
    review_orig = review.read_text()
    for label, path, contents, expected in [
        (
            "spec-grill missing rounds", skill,
            skill_orig.replace("round", "batch"),
            "skills/spec-grill/SKILL.md: must describe interview rounds",
        ),
        (
            "spec-grill missing fact lookup", skill,
            skill_orig.replace("Look up facts before asking", "Look up facts after asking"),
            "skills/spec-grill/SKILL.md: must tell agents to look up facts before asking",
        ),
        (
            "review missing test points", review,
            review_orig.replace("How we'll test this", "Checks"),
            "skills/review-code/SKILL.md: must name 'How we'll test this'",
        ),
        (
            "implement missing handoff status", impl,
            impl_orig.replace("implemented, awaiting review", "implemented"),
            "skills/implement/SKILL.md: must include 'implemented, awaiting review'",
        ),
        (
            "review missing handoff status", review,
            review_orig.replace("implemented, awaiting review", "implemented"),
            "skills/review-code/SKILL.md: must include 'implemented, awaiting review'",
        ),
        *[
            (
                f"review missing {section} heading", review,
                review_orig.replace(f"### {section}\n", f"{section}\n"),
                f"skills/review-code/SKILL.md: missing {section} section",
            )
            for section in ("Standards", "Spec")
        ],
        (
            "review missing unverified status", review,
            review_orig.replace("unverified", "unchecked"),
            "skills/review-code/SKILL.md: must include 'unverified'",
        ),
        *[
            (
                f"review allows fixes: {wording}", review,
                review_orig + f"\n{wording}\n",
                "skills/review-code/SKILL.md: must not allow the reviewer to fix bugs",
            )
            for wording in ("The Reviewer may fix bugs.", "Agents may fix **clear, small bugs**.")
        ],
        (
            "retired spec slug in a skill", skill, skill_orig + "\nSee 05-review-video.\n",
            "skills/spec-grill/SKILL.md: must not mention retired spec slug 05-review-video",
        ),
        (
            "mixed-case source video in a skill", skill, skill_orig + "\nSoUrCe ViDeO\n",
            "skills/spec-grill/SKILL.md: must not mention the source video",
        ),
        (
            "non-boolean invocation flag", impl,
            impl_orig.replace("disable-model-invocation: true", 'disable-model-invocation: "true"'),
            "skills/implement/SKILL.md: disable-model-invocation must be a boolean",
        ),
        (
            "unexpected frontmatter field", impl,
            impl_orig.replace("disable-model-invocation: true", "unknown-field: true"),
            "non-standard frontmatter fields ['unknown-field']",
        ),
    ]:
        original = path.read_text()
        try:
            path.write_text(contents)
            r = run_validate()
            combined = r.stdout + r.stderr
            check(f"{label} exits 1", r.returncode == 1)
            assert_clean_fail(label, combined)
            check(f"{label} reports the expected error", expected in combined)
        finally:
            path.write_text(original)

    with tempfile.TemporaryDirectory() as directory:
        root = Path(directory)
        for relative in ("assets/spec", "skills/implement/assets/spec"):
            spec = root / relative / "01-foo.md"
            spec.parent.mkdir(parents=True)
            spec.write_text("# Stray spec\n")
        asset = root / "assets/spec/extra.md"
        asset.write_text("Source Video notes. See 02-agent-and-tools.\n")
        validate.errors.clear()
        validate.check_spec_naming(root)
        for relative in ("assets/spec", "skills/implement/assets/spec"):
            check(
                f"unexpected spec template in {relative} fails",
                f"{relative}/01-foo.md: unexpected shipped spec template" in validate.errors,
            )
        check(
            "source video in a canonical asset fails",
            "assets/spec/extra.md: must not mention the source video" in validate.errors,
        )
        check(
            "retired slug in a canonical asset fails",
            "assets/spec/extra.md: must not mention retired spec slug 02-agent-and-tools"
            in validate.errors,
        )

    with tempfile.TemporaryDirectory() as directory:
        root = Path(directory)
        spec = root / "assets/spec"
        spec.mkdir(parents=True)
        for name in ("00-overview.md", "extra.md"):
            (spec / name).write_text("## How we'll test this\n")
        validate.errors.clear()
        validate.check_test_headings(root)
        check("both test headings pass", not validate.errors)
        for name in ("00-overview.md", "extra.md"):
            path = spec / name
            path.write_text("### How we'll test this\n")
            validate.errors.clear()
            validate.check_test_headings(root)
            check(
                f"wrong heading level fails in {name}",
                validate.errors == [f"assets/spec/{name}: missing '## How we'll test this' heading"],
            )
            path.write_text("## How we'll test this\n")

    print("all validate.py helper tests passed")


if __name__ == "__main__":
    main()
