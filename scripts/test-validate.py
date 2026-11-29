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

    layout = validate.ROOT / "assets/layout.md"
    layout_text = layout.read_text()
    check(
        "layout.md notes the source-video 05-review-video.md skeleton",
        "05-review-video.md" in layout_text
        and ("source video" in layout_text.lower() or "source-video" in layout_text.lower()),
    )
    check(
        "KEEP_FILENAME_RE does not match source-video provenance",
        not validate.KEEP_FILENAME_RE.search(layout_text),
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

    try:
        skill.write_text(skill_orig + "\n.agentic/spec/05-review-video.md\n")
        r = run_validate()
        combined = (r.stdout or "") + (r.stderr or "")
        check("consumer 05-review-video.md path subprocess exits 1", r.returncode == 1)
        assert_clean_fail("consumer 05-review-video.md path", combined)
        check(
            "consumer 05-review-video.md path names spec-grill",
            "spec-grill/SKILL.md" in combined and "consumer spec path" in combined,
        )
    finally:
        skill.write_text(skill_orig)

    try:
        skill.write_text(skill_orig + "\n.agentic/spec/01-data-and-sync.md\n")
        r = run_validate()
        combined = (r.stdout or "") + (r.stderr or "")
        check("consumer 01-data-and-sync.md path subprocess exits 1", r.returncode == 1)
        assert_clean_fail("consumer 01-data-and-sync.md path", combined)
        check(
            "consumer 01-data-and-sync.md path names spec-grill",
            "spec-grill/SKILL.md" in combined and "01-data-and-sync.md" in combined,
        )
    finally:
        skill.write_text(skill_orig)

    grill_text = skill_orig
    check(
        "spec-grill lists always-present 00, 06, 07, 08",
        all(p in grill_text for p in validate.ALWAYS_PRESENT),
    )
    check(
        "spec-grill does not list source-video extras as consumer paths",
        all(p not in grill_text for p in validate.SOURCE_VIDEO_EXTRA_PATHS),
    )
    check(
        "00-overview does not hard-link source-video extras",
        all(
            p not in (validate.ROOT / "assets/spec/00-overview.md").read_text()
            for p in validate.SOURCE_VIDEO_EXTRA_PATHS
        ),
    )

    print("all validate.py helper tests passed")


if __name__ == "__main__":
    main()
