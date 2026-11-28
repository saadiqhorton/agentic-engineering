# Releasing

Versions in `plugin.json`, `.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json` (`metadata.version`), `.cursor-plugin/plugin.json`, `gemini-extension.json`, and `package.json` must match the newest `## [x.y.z]` heading in `CHANGELOG.md`. `scripts/validate.py` (and CI) check that.

## v0.3.0

Tag `v0.3.0` at the **merge commit on `main`**, not at a pre-merge branch head. The README and `install.sh` examples pin `--ref v0.3.0` / `@v0.3.0`, so the tag must exist for those commands to work.

After PR #1 is merged to `main`:

```bash
git fetch origin
git checkout main
git pull origin main
# confirm this is the merge commit of PR #1
git log -1 --oneline
git tag -a v0.3.0 -m "agentic-engineering 0.3.0"
git push origin v0.3.0
```

Do not create the tag on `publish-v0.3.0` (or any other pre-merge branch).

## Later releases

1. Bump `version` in the manifests listed above.
2. Add a `## [x.y.z]` entry to `CHANGELOG.md`.
3. Run `python scripts/validate.py`, `scripts/test-install.sh`, and `agentskills validate` on each skill.
4. Merge to `main`.
5. Tag the merge commit:

```bash
git tag -a vX.Y.Z -m "agentic-engineering X.Y.Z"
git push origin vX.Y.Z
```
