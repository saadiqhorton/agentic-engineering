# Changelog

All notable changes to this project are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project uses
[Semantic Versioning](https://semver.org/).

## [0.7.2] - 2026-12-14

### Changed

- The live behavior eval also runs on pull requests that touch `skills/**`, `assets/**`, `evals/**`, `install.sh`, `scripts/sync-skill-assets.sh`, or `.github/workflows/eval.yml`. Docs-only pull requests do not trigger it, fork pull requests or pull requests without the `OLLAMA_API_KEY` secret skip the job instead of failing, and newer runs cancel stale runs on the same pull request.

## [0.7.1] - 2026-12-14

### Added

- Added a headless behavior eval for greenfield specs, existing-repo adoption, and non-destructive legacy migration. It checks the generated files in an on-demand workflow that also runs when a `v*` release tag is pushed.

## [0.7.0] - 2026-12-14

### Changed

- Spec and adoption interviews look up facts before asking short rounds of questions in dependency order.

### Added

- Specs record observable checks agreed with the user. Plans cite them in ticket acceptance criteria, and reviews report their results with evidence.
- Validation checks the test headings and interview and review instructions.

## [0.6.0] - 2026-12-14

### Changed

- Implementation runs and records repo checks before handoff. Review starts with tickets awaiting review and checks UI changes by hand before automated tests.
- Review reports standards and spec results, records a verdict, and routes product fixes through implementation.

### Added

- Added review status mappings for Linear and GitHub and validation checks for the implement and review instructions.

## [0.5.0] - 2026-12-14

### Removed

- Removed four app-specific spec outlines and references to the original examples from skills and templates. The plugin grew out of a YouTube-coach app whose spec tree included `01-data-and-sync`, `02-agent-and-tools`, `03-memory-and-context`, `04-commands-and-skills`, and `05-review-video`. Those names are not templates.

### Changed

- Centralized existing-project setup, phase selection, legacy migration, and ticket-backend rules. Both onboarding skills use one procedure to choose the backend, and `ticket-sync` handles later changes.
- Kept the four required specs and the generic extra-spec template. CI now rejects stray spec templates, retired slugs, and references to the original video in skills and canonical assets.

### Added

- Added explicit-only invocation settings for `create-plan` and `implement`, including Codex policies. Documented harness support and added a compatibility wrapper for the pinned Agent Skills reference validator.

## [0.4.1] - 2026-11-29

### Fixed
- Consumer specs no longer copy the source-video tree. Every project
  always gets `.agentic/spec/00-overview.md`, `06-ui-design.md`,
  `07-architecture.md`, and `08-milestones.md`. Extra specs are
  generated only when that work exists, as `NN-kebab-slug.md` named
  from the work (`assets/spec/extra.md`). `spec-grill` no longer
  creates `01-data-and-sync` through `05-review-video` (or a forced
  `05-*` slot) under those names.
- The source-video tree (including `05-review-video.md` for a
  YouTube-coach `/review-video` command) stays documented in
  `assets/layout.md` as origin, not as filenames to copy. The old
  template said to keep `05-review-video.md` unless the user asked to
  rename it; consumer repos then kept that slug for unrelated work.
- If a copied or adopted spec name does not match its content, rename
  it (ledger, plan, `AGENTS.md`, cross-links) using `assets/layout.md`.
  Do not paper over a misleading name. The destination must be absent,
  or the user chooses which copy wins.
- `scripts/validate.py` rejects "keep this filename" language and
  listing source-video extra paths (including
  `.agentic/spec/05-review-video.md` and `01-data-and-sync.md`) as
  consumer spec files. Origin notes in `layout.md` are required.

## [0.4.0] - 2026-11-28

### Added
- `fix-issues`: post-launch / regression phase skill. Creates
  `.agentic/phases/NN-short-name/` with a scoped `spec/` delta, phase
  `state.md`, and `implementation-plan.md`, leaving earlier phases untouched.
  Tickets carry Observed / Expected / Evidence and require regression tests;
  then reuse `implement` + `review-code` (format, lint, full suite as final
  checks). Respects `local` / `linear` / `github` via `.agentic/config.md`.
- Project layout under `.agentic/` (`assets/layout.md`): specs, ledger,
  implementation plan, phases, and config. Root `AGENTS.md` points at it.
  **Commit `.agentic/`.**
- Non-destructive migration from legacy root `spec/` / `state.md` or
  `development-tracker/` into `.agentic/` (offered by `adopt-project` and
  noted in other skills).

### Changed
- All skills write and read plugin state under `.agentic/` (not repo-root
  `spec/` / `state.md`, and not `development-tracker/`).
- `create-plan`, `implement`, `review-code`, and `adopt-project` resolve the
  active phase ledger; review-code records format/lint/full-suite final checks.
- README lists eight skills, a short `.agentic/` tree, and post-launch usage.
- `implement`: if the project is not a git repo or worktrees are unavailable,
  run sub-agents sequentially in the main tree, say so, and record it in the
  ledger; suggest `git init` but never run it unasked.
- `review-code`: reviewer may fix clear, small in-scope bugs that its new tests
  expose (re-run the full suite; record each fix); larger or out-of-scope finds
  become new tickets/issues (or a `/fix-issues` phase), not silent fixes.
- Restored harness verification (verified / blocked / documented-only) as
  [VERIFICATION.md](VERIFICATION.md), linked from the README and CONTRIBUTING,
  so the install table no longer reads as if every agent were equally proven.
- `fix-issues` phase numbering: the first phase from this skill is always at
  least `02` (initial work owns `01`), so a config-only, empty, or still-being-
  created `.agentic/` cannot produce `phases/01-slug` and collide with the
  template's `01 (initial)` row.
- `assets/state.md` notes that the video's `@./state.md` path means
  `.agentic/state.md` (or the active phase ledger) in this package.

### Migration
- After upgrading from 0.3.0, root `spec/` and `state.md` are no longer read by
  any skill. Run `/adopt-project` (or the migration steps in `assets/layout.md`)
  to move root `spec/`, `state.md`, and any `development-tracker/` phases under
  `.agentic/`; nothing is deleted automatically. Migration merges at **file**
  granularity (copy when absent; list skips and ask which wins on conflict) so
  a pre-existing `.agentic/spec/` does not strand remaining root `spec/` files.
  Migrated phase folders missing `state.md` get one from `assets/phase-state.md`;
  **Active phase** is set only to a path that has a ledger.

## [0.3.0] - 2026-11-28

First public release.

### Added
- Skills: `spec-grill`, `design-principles`, `create-plan`, `implement`, `review-code`
  (the research → spec → plan → implement → review loop adapted from Manware's video).
- `adopt-project`: bring a repo that did not start with this workflow onto the loop
  without overwriting existing docs, tickets, style, or commands.
- Pluggable ticket backends (`local`, `linear`, `github`) chosen once in
  `.agentic/config.md`, plus the `ticket-sync` skill to move tickets between backends.
- Install support: Agent Plugins `plugin.json`, Claude Code plugin + marketplace,
  Cursor plugin, Gemini CLI extension, Codex marketplace entry, a Pi package
  manifest in `package.json` (`pi.skills`, `pi-package` keyword), and an
  `install.sh` that copies the skills into user-level or project skill folders
  of detected agents (targets: agents, claude, cursor, cline, kiro, opencode,
  pi, amp, copilot, gemini, windsurf). `install.sh` accepts `--dry-run`,
  `--force`, `--target` (including `all`), `--project [DIR]` (DIR defaults to
  the current working directory), `--scope user|project`, `--ref`, `--list`,
  and `--help`; it can also be piped from GitHub
  (`curl …/install.sh | bash -s -- <flags>`). The default remains user-scope
  when neither `--project` nor `--scope project` is passed. `--help` prints
  the same options, defaults, paths, and examples as the README. Project-scope
  paths follow each harness's official docs, including Copilot's
  `DIR/.github/skills`, Cursor's `DIR/.cursor/skills`, Gemini CLI's
  `DIR/.gemini/skills`, and Windsurf/Devin's `DIR/.devin/skills`.
- CI that validates every `SKILL.md`, the JSON manifests (including the Pi
  package.json), version consistency, and `install.sh` help, dry-run, and
  project-scope path tests (`scripts/test-install.sh`).

### Fixed
- `install.sh` tarball downloads use `curl --proto '=https' --proto-redir '=https'`
  (and `wget --max-redirect=0 -T 30` with GNU wget) so a redirect cannot
  downgrade to http. A non-GNU/BusyBox `wget` has neither option and gets the
  plain fetch. (`wget --https-only` only applies in recursive mode, so it is
  not used for this single-file fetch.)
- `scripts/validate.py` reports a clean FAIL when a manifest is valid JSON but
  not an object, and when nested fields such as `package.json` `pi`, marketplace
  `plugins`/`policy`/`metadata`, or SKILL.md frontmatter are not objects,
  instead of raising `AttributeError` — and when marketplace `plugins` is not a
  list (`"plugins": 5` / `"oops"`) instead of raising `TypeError` or failing once
  per character. Frontmatter that is an empty mapping no longer counts as valid:
  it FAILs for the missing `name` and `description`.
- `adopt-project` includes `.agentic/config.md` (created or updated in step 3b)
  in the adoption commit list so the chosen ticket backend is tracked.
- `install.sh` downloads a GitHub tarball with `curl` (or `wget`) and `tar` when
  piped or when `--ref` is set, instead of running `git clone`. `git` is not
  required. `AGENTIC_ENGINEERING_REPO` accepts a GitHub `https` URL or `owner/repo`.
  A missing ref returns a clear error (HTTP 404) and installs nothing.
- User-scope auto-detection no longer writes the shared `~/.agents/skills` when only
  Cursor, Gemini CLI, or Windsurf/Devin is detected (it duplicated skills and made
  Gemini report skill conflicts); those agents now get only their own folder. Detection
  also checks `cursor-agent` instead of the generic `agent` command name.
- Gemini CLI version note: git-URL `extensions install` failing was reproduced on 0.71.1;
  issue #30416 itself documents `extensions update` on 0.70.0.
- Roo Code note now gives the real dates (announced April 21, 2026; shut down May 15, 2026).
- Linear MCP hint: the maintainer comment in linear/linear#1049 only confirms the
  `update_issue` to `save_issue` rename; the create behavior is a community report.

### Changed
- Each skill bundles the templates it reads in its own `assets/` folder, so a skill
  keeps working when installed by itself (`npx skills add`, `~/.claude/skills`,
  `.agents/skills`, and similar). `scripts/sync-skill-assets.sh` keeps the copies in
  sync with the canonical `assets/` folder.
