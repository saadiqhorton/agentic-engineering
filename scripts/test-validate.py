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

    print("all validate.py helper tests passed")


if __name__ == "__main__":
    main()
