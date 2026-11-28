# Contributing

## Checks

```bash
pip install -r requirements-ci.txt
python scripts/test-validate.py
python scripts/validate.py
for d in skills/*/; do agentskills validate "$d"; done
scripts/sync-skill-assets.sh --check
scripts/test-install.sh
# While a branch is not on main yet:
AE_TEST_REF=<your-branch> scripts/test-install.sh
claude plugin validate .   # needs Claude Code; also covered in CI
# Optional locally (not run in CI):
# shellcheck -S warning install.sh scripts/*.sh
```

After editing anything under `assets/`, run `scripts/sync-skill-assets.sh` so each skill's bundled `assets/` stays in sync (CI fails on drift).

## Version bumps

Bump `version` in `plugin.json`, `.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json` (`metadata.version`), `.cursor-plugin/plugin.json`, `gemini-extension.json`, and `package.json`, add a `## [x.y.z]` entry to `CHANGELOG.md`, and run `scripts/validate.py` (CI checks they all match). Installs always track `main`.

## Install / discovery notes

Harness install paths belong in the README. Which agents were verified (and which are blocked or documented-only) lives in [VERIFICATION.md](VERIFICATION.md) — keep that table honest when install or discovery status changes. End-to-end agent behavior is not asserted in CI; `scripts/test-install.sh` and `scripts/validate.py` cover installer paths, manifests, and skill packaging.
