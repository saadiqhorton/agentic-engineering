#!/usr/bin/env python3
"""Cheap unit tests for scripts/validate.py helpers."""
import json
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

    print("all validate.py helper tests passed")


if __name__ == "__main__":
    main()
