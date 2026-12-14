#!/usr/bin/env python3
"""Validate the agentic-engineering package. Used locally and in CI.

Checks:
  * every skills/*/SKILL.md: frontmatter parses, name == folder, name rules, description <= 1024
  * every assets/... path a SKILL.md mentions exists inside that skill's own folder
  * shipped spec templates use the allowed names and skill text omits retired examples
  * specs and skills document interview rounds and observable test points
  * bundled skill assets are in sync with ./assets (scripts/sync-skill-assets.sh --check)
  * all JSON manifests parse; root plugin.json validates against the vendored Agent Plugins schema
  * Claude marketplace.json and Codex marketplace.json have their required fields
  * package.json declares the Pi package (pi.skills, pi-package keyword)
  * every manifest carries the same version as CHANGELOG.md's newest release
Exit code 1 on any failure.
"""
import json, re, subprocess, sys
from pathlib import Path

import yaml
from jsonschema import Draft202012Validator

ROOT = Path(__file__).resolve().parent.parent
errors: list[str] = []
def err(msg): errors.append(msg); print("FAIL:", msg)
def ok(msg): print("ok:  ", msg)

def load_json_object(path, label=None):
    """Parse JSON at path. Returns a dict, or {} after recording a clean FAIL."""
    name = label or str(path)
    try:
        data = json.loads(Path(path).read_text())
    except Exception as e:
        err(f"{name}: {e}")
        return {}
    if not isinstance(data, dict):
        err(f"{name}: expected a JSON object, got {type(data).__name__}")
        return {}
    return data

def as_obj(value, label):
    """Return value if it is a dict; otherwise record a clean FAIL and return {}."""
    if isinstance(value, dict):
        return value
    err(f"{label}: expected a JSON/YAML object, got {type(value).__name__}")
    return {}

MISSING = object()
def as_list(value, label):
    """Return value if it is a list; MISSING (key absent) is [] with no error.

    Anything else (including null) records one clean FAIL and returns [], so a
    caller never iterates a non-list or the characters of a string.
    """
    if value is MISSING:
        return []
    if isinstance(value, list):
        return value
    err(f"{label}: expected a JSON/YAML list, got {type(value).__name__}")
    return []

def load(p):
    return load_json_object(ROOT / p, p)


KEEP_FILENAME_RE = re.compile(
    r"keep (this |the )?filename unless|this filename is kept|"
    r"Filenames follow the source video(?:'s spec tree)?",
    re.I,
)
ALWAYS_PRESENT = (
    ".agentic/spec/00-overview.md",
    ".agentic/spec/06-ui-design.md",
    ".agentic/spec/07-architecture.md",
    ".agentic/spec/08-milestones.md",
)
SPEC_TEMPLATE_NAMES = {Path(path).name for path in ALWAYS_PRESENT} | {"extra.md"}
RETIRED_SPEC_SLUGS = (
    "01-data-and-sync",
    "02-agent-and-tools",
    "03-memory-and-context",
    "04-commands-and-skills",
    "05-review-video",
)
SOURCE_VIDEO_RE = re.compile(r"source[ -]video", re.I)
REVIEW_FIX_RE = re.compile(r"\b(?:reviewer(?:\*\*)?\s+may\s+fix|may\s+fix\s+(?:\*\*)?clear)\b", re.I)
TEST_POINTS = "How we'll test this"


def check_test_headings(root=ROOT):
    for name in ("00-overview.md", "extra.md"):
        path = root / "assets/spec" / name
        if not path.is_file() or not re.search(rf"^## {TEST_POINTS}[ \t]*$", path.read_text(), re.M):
            err(f"assets/spec/{name}: missing '## {TEST_POINTS}' heading")


def check_spec_naming(root=ROOT):
    """Check the template allowlist and consumer spec naming instructions."""
    extra = root / "assets/spec/extra.md"
    if not extra.is_file():
        err("assets/spec/extra.md is missing (extra-spec template)")
    layout = root / "assets/layout.md"
    if layout.is_file():
        layout_text = layout.read_text()
        if "Rename a misleading spec" not in layout_text:
            err("assets/layout.md must document 'Rename a misleading spec'")
        if "**Always present**" not in layout_text:
            err("assets/layout.md must document the always-present spec set")
        for name in ("00-overview.md", "06-ui-design.md", "07-architecture.md", "08-milestones.md"):
            if name not in layout_text:
                err(f"assets/layout.md must list always-present spec {name}")
    else:
        err("assets/layout.md is missing")
    grill = root / "skills/spec-grill/SKILL.md"
    if grill.is_file():
        grill_text = grill.read_text()
        for path in ALWAYS_PRESENT:
            if path not in grill_text:
                err(f"skills/spec-grill/SKILL.md must list always-present {path}")
        if "NN-kebab-slug.md" not in grill_text:
            err("skills/spec-grill/SKILL.md must tell agents to write extras as NN-kebab-slug.md")
    else:
        err("skills/spec-grill/SKILL.md is missing")
    templates = sorted(root.glob("assets/spec/*")) + sorted(root.glob("skills/*/assets/spec/*"))
    for path in templates:
        if path.name not in SPEC_TEMPLATE_NAMES or not path.is_file():
            err(f"{path.relative_to(root)}: unexpected shipped spec template")

    # Bundled asset text is checked against the canonical copies by sync --check.
    skills = sorted(root.glob("skills/**/SKILL.md"))
    assets = sorted(path for path in (root / "assets").rglob("*") if path.is_file())
    for path in skills + assets:
        text = path.read_text(encoding="utf-8", errors="replace")
        rel = path.relative_to(root)
        if KEEP_FILENAME_RE.search(text):
            err(f"{rel}: must not instruct agents to keep a leftover filename")
        if SOURCE_VIDEO_RE.search(text):
            err(f"{rel}: must not mention the source video")
        for slug in RETIRED_SPEC_SLUGS:
            if slug in text.lower():
                err(f"{rel}: must not mention retired spec slug {slug}")


def main():
    # ---- skills -----------------------------------------------------------------
    NAME_RE = re.compile(r"^[a-z0-9]+(-[a-z0-9]+)*$")
    skills = sorted((ROOT / "skills").glob("*/SKILL.md"))
    if not skills: err("no skills found under skills/")
    for f in skills:
        errs_before = len(errors)
        folder = f.parent.name
        text = f.read_text()
        m = re.match(r"^---\n(.*?)\n---\n", text, re.S)
        if not m: err(f"{f}: missing YAML frontmatter"); continue
        try: fm_raw = yaml.safe_load(m.group(1))
        except yaml.YAMLError as e: err(f"{f}: YAML error: {e}"); continue
        fm = as_obj(fm_raw, f"{f}: frontmatter")
        # as_obj already recorded the FAIL for a non-dict; an empty dict is a valid
        # mapping and must fall through so the missing name/description FAIL below.
        if not isinstance(fm_raw, dict): continue
        name, desc = fm.get("name"), fm.get("description")
        if name != folder: err(f"{f}: name {name!r} != folder {folder!r}")
        if not isinstance(name, str) or not NAME_RE.match(name) or len(name) > 64: err(f"{f}: invalid name {name!r}")
        if not isinstance(desc, str) or not desc.strip(): err(f"{f}: description missing")
        elif len(desc) > 1024: err(f"{f}: description is {len(desc)} chars (max 1024)")
        comp = fm.get("compatibility")
        if comp is not None and len(str(comp)) > 500: err(f"{f}: compatibility > 500 chars")
        if "disable-model-invocation" in fm and not isinstance(fm["disable-model-invocation"], bool):
            err(f"{f}: disable-model-invocation must be a boolean")
        extra = set(fm) - {
            "name", "description", "license", "compatibility", "metadata", "allowed-tools",
            "disable-model-invocation",
        }
        if extra: err(f"{f}: non-standard frontmatter fields {sorted(extra)}")
        for ref in sorted(set(re.findall(r"`?(assets/[A-Za-z0-9_./-]+[A-Za-z0-9_/])", text))):
            if not (f.parent / ref.rstrip("/")).exists(): err(f"{f}: references {ref} which is not bundled in skills/{folder}/")
        body = text[m.end():]
        if folder in {"implement", "review-code"} and "implemented, awaiting review" not in body:
            err(f"{f}: must include 'implemented, awaiting review'")
        if folder == "spec-grill":
            if not re.search(r"\bround\b", body, re.I):
                err(f"{f}: must describe interview rounds")
            if not re.search(r"\blook up facts before asking\b", body, re.I):
                err(f"{f}: must tell agents to look up facts before asking")
        if folder == "review-code":
            if TEST_POINTS not in body:
                err(f"{f}: must name '{TEST_POINTS}'")
            for section in ("Standards", "Spec"):
                if not re.search(rf"^#{{2,6}}[ \t]+{section}[ \t]*$", body, re.M):
                    err(f"{f}: missing {section} section")
            if not re.search(r"\bunverified\b", body):
                err(f"{f}: must include 'unverified'")
            if REVIEW_FIX_RE.search(body):
                err(f"{f}: must not allow the reviewer to fix bugs")
        if len(errors) == errs_before:
            ok(f"skills/{folder}/SKILL.md ({len(desc or '')} char description)")

    naming_before = len(errors)
    check_spec_naming()
    if len(errors) == naming_before:
        ok("spec filenames are named for this project's work")

    check_test_headings()

    r = subprocess.run([str(ROOT / "scripts/sync-skill-assets.sh"), "--check"], capture_output=True, text=True)
    print(r.stdout.strip(), r.stderr.strip())
    if r.returncode: err("bundled skill assets out of sync")

    # ---- manifests --------------------------------------------------------------
    plugin = load("plugin.json")
    claude = load(".claude-plugin/plugin.json")
    cursor = load(".cursor-plugin/plugin.json")
    gemini = load("gemini-extension.json")
    cmkt   = load(".claude-plugin/marketplace.json")
    xmkt   = load(".agents/plugins/marketplace.json")

    schema = json.loads((ROOT / ".github/schemas/agent-plugins-1.0.0.plugin.schema.json").read_text())
    for e in sorted(Draft202012Validator(schema).iter_errors(plugin), key=str):
        err(f"plugin.json: {e.message}")
    ok("plugin.json checked against Agent Plugins 1.0.0 schema")

    for label, d in [("plugin.json",plugin),(".claude-plugin/plugin.json",claude),(".cursor-plugin/plugin.json",cursor),("gemini-extension.json",gemini)]:
        if d.get("name") != "agentic-engineering": err(f"{label}: name must be agentic-engineering")
        if not d.get("version"): err(f"{label}: version missing")
    for k in ("name","owner","plugins"):
        if k not in cmkt: err(f".claude-plugin/marketplace.json: missing {k}")
    owner = as_obj(cmkt.get("owner", {}), ".claude-plugin/marketplace.json owner")
    if "name" not in owner: err("claude marketplace: owner.name required")
    for i, p_raw in enumerate(as_list(cmkt.get("plugins", MISSING), ".claude-plugin/marketplace.json plugins")):
        p = as_obj(p_raw, f".claude-plugin/marketplace.json plugins[{i}]")
        if not p.get("name") or "source" not in p: err("claude marketplace entry needs name and source")
    for k in ("name","plugins"):
        if k not in xmkt: err(f".agents/plugins/marketplace.json: missing {k}")
    for i, p_raw in enumerate(as_list(xmkt.get("plugins", MISSING), ".agents/plugins/marketplace.json plugins")):
        p = as_obj(p_raw, f".agents/plugins/marketplace.json plugins[{i}]")
        for k in ("name","source","policy","category"):
            if k not in p: err(f"codex marketplace entry missing {k}")
        policy = as_obj(p.get("policy", {}), f".agents/plugins/marketplace.json plugins[{i}].policy")
        for k in ("installation","authentication"):
            if k not in policy: err(f"codex marketplace entry policy.{k} missing")
        source = as_obj(p.get("source", {}), f".agents/plugins/marketplace.json plugins[{i}].source")
        if not str(source.get("path", "")).startswith("./"): err("codex marketplace source.path must start with ./")

    # ---- versions ---------------------------------------------------------------
    cl = (ROOT / "CHANGELOG.md").read_text()
    m = re.search(r"^## \[(\d+\.\d+\.\d+)\]", cl, re.M)
    latest = m.group(1) if m else None
    if not latest: err("CHANGELOG.md has no '## [x.y.z]' heading")
    pkgjs = load("package.json")
    if pkgjs.get("name") != "agentic-engineering": err("package.json: name must be agentic-engineering")
    pi = as_obj(pkgjs.get("pi", {}), "package.json pi")
    if pi.get("skills") != ["./skills"]: err("package.json: pi.skills must be [\"./skills\"]")
    if "pi-package" not in pkgjs.get("keywords", []): err("package.json: keywords should include pi-package")
    ok("package.json pi manifest present")
    metadata = as_obj(cmkt.get("metadata", {}), ".claude-plugin/marketplace.json metadata")
    versions = {"plugin.json":plugin.get("version"),".claude-plugin/plugin.json":claude.get("version"),
                ".cursor-plugin/plugin.json":cursor.get("version"),"gemini-extension.json":gemini.get("version"),
                ".claude-plugin/marketplace.json metadata":metadata.get("version"),
                "package.json":pkgjs.get("version"),"CHANGELOG.md":latest}
    if len(set(versions.values())) != 1: err(f"version mismatch: {versions}")
    else: ok(f"all versions = {latest}")

    print(f"\n{len(errors)} problem(s)" if errors else "\nall checks passed")
    sys.exit(1 if errors else 0)


if __name__ == "__main__":
    main()
