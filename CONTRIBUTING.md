# Contributing

## Checks

```bash
pip install -r requirements-ci.txt
python scripts/test-evals.py
python scripts/test-validate.py
python scripts/validate.py
scripts/agentskills-validate.sh
scripts/sync-skill-assets.sh --check
scripts/test-install.sh
# While a branch is not on main yet:
AE_TEST_REF=<your-branch> scripts/test-install.sh
claude plugin validate .   # needs Claude Code; also covered in CI
# Optional locally (not run in CI):
# shellcheck -S warning install.sh scripts/*.sh
```

After editing anything under `assets/`, run `scripts/sync-skill-assets.sh` so each skill's bundled `assets/` stays in sync (CI fails on drift).

## Behavior eval

`evals/run.sh` runs `spec-grill` and `adopt-project` against three fixtures and
checks the generated specs, adoption baseline, and preservation of existing
files during legacy migration. Expect several minutes and usage for three
parallel Codex sessions. API cost depends on the model and token usage.

Run from the checkout with Codex CLI installed and `OLLAMA_API_KEY` exported
with your Ollama cloud API key. The runner points Codex at Ollama's
OpenAI-compatible API (`https://ollama.com/v1`) and runs the
`deepseek-v4.1-flash` model by default, so no Codex login is needed. Then run
`evals/run.sh`. Pass fixture names to run individual cases. Use `AE_EVAL_CODEX`,
`AE_EVAL_MODEL`, or `AE_EVAL_BASE_URL` to override the binary, model, or base
URL. The runner prints the output directory, which contains the session logs
and repos.
Set `AE_EVAL_OUT` to keep them at a specific location.
Codex runs with `--sandbox workspace-write` by default, which blocks writes to
`.git`, so adoption cannot create its branch or commit. Set
`AE_EVAL_SANDBOX=danger-full-access` (as CI does) to let it.

GitHub Actions runs the live eval on demand via **Actions > eval > Run
workflow**, when a `v*` release tag is pushed (not nightly), and on pull
requests that change `skills/**`, `assets/**`, `evals/**`, `install.sh`,
`scripts/sync-skill-assets.sh`, or `.github/workflows/eval.yml`. Docs-only
pull requests do not trigger it. Pull requests from forks or without the
`OLLAMA_API_KEY` secret skip the job instead of failing, and a newer run
cancels a stale run on the same pull request. Set the repository secret
`OLLAMA_API_KEY` to enable it.

## Version bumps

Bump `version` in `plugin.json`, `.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json` (`metadata.version`), `.cursor-plugin/plugin.json`, `gemini-extension.json`, and `package.json`, add a `## [x.y.z]` entry to `CHANGELOG.md`, and run `scripts/validate.py` (CI checks they all match). Installs always track `main`.

## Install / discovery notes

Harness install paths belong in the README. Which agents were verified (and which are blocked or documented-only) lives in [VERIFICATION.md](VERIFICATION.md) — keep that table honest when install or discovery status changes. The validation workflow covers installer paths, manifests, skill packaging, and the behavior checker's unit tests.
