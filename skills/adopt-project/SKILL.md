---
name: adopt-project
description: Adopt an already-started (brownfield) repo into this workflow without overwriting existing files. Inventory the codebase, reverse-engineer short observed-vs-intended specs under .agentic/, merge conventions into AGENTS.md or CLAUDE.md, write a .agentic/state.md baseline, offer migration from legacy layouts, interview only on gaps, and commit the docs on a branch. Use when the project already has code, docs, or conventions and does not yet use this system, or when .agentic/state.md is missing in an existing repo.
---

# Adopt an existing project

Bring a repo that was not started with this workflow onto the research → implement → test loop. Do not pretend the project is greenfield. Do not overwrite work the user already has.

Plugin state lives under **`.agentic/`** (commit it). Root **`AGENTS.md`** stays at the repo root. See `assets/layout.md`.

## Guardrails

- Never overwrite an existing file. Create a file only when it is absent. If a file already exists, merge by appending or replacing a single clearly marked block (see Idempotency). If a merge would drop user content, stop and ask.
- Do not replace the repo's style, commands, or layout with the bundled templates. The repo wins. Templates in this skill's bundled `assets/` are a fallback when a file does not exist yet.
- Do not invent requirements. Label every claim **Observed** (from the repo) or **Intended (ask user)**.
- Always write `.agentic/spec/00-overview.md`, `06-ui-design.md`, `07-architecture.md`, and `08-milestones.md` when they are missing (`06` may be a placeholder). Extra specs only when that work exists, as `NN-kebab-slug.md` named from the work. Do not copy source-video extra filenames.
- Do not start implementation tickets in this skill. After the docs are in place, recommend a baseline test run (`review-code`) before any new `implement` work. Observed bugs after adoption belong in `/fix-issues` (`.agentic/phases/NN-slug/`), not in a fake greenfield rewrite.
- If `.agentic/state.md` and an adopted `.agentic/spec/` already look complete, say so, refresh only stale observed facts, and exit. It is safe to rerun this skill.
- If `.agentic/config.md` already exists, keep it. Only change the ticket backend when the user asks (or send them to `/ticket-sync`).

## Idempotency

Use this exact pair of markers for any block this skill owns:

```html
<!-- agentic-engineering:start -->
<!-- agentic-engineering:end -->
```

- If the markers are already present, replace only the text between them. Leave everything outside the markers untouched.
- If the file exists but has no markers, append the marked block at the end. Do not rewrite the user's earlier sections.
- If you already added the block on a previous run, do not append a second copy.
- Inside the block, start with a heading such as `## Agentic engineering (adopted)` so the section stays visible in previewers that hide comments.

A ready-made block lives in this skill's bundled `assets/adopt-section.md`.

## Procedure

### 1. Branch

If this is a git repo:

1. Check `git status`. If the working tree is dirty, do not discard or stash the user's changes silently. Either commit only your new doc files later, or ask before touching other files.
2. Create and switch to a branch named `docs/adopt-agentic-engineering` from the current branch, unless you are already on that branch.
3. If this is not a git repo, continue with the file work and say that there is no branch to commit.

### 2. Inventory (detect what already exists)

Record a short inventory in your notes, then in `.agentic/state.md`. Look for, at least:

- Docs: `README*`, `docs/`, ADRs (`docs/adr`, `adr/`, `decisions/`, files matching `*ADR*`)
- Agent guidance: `AGENTS.md`, `AGENTS.override.md`, `CLAUDE.md`, `.cursor/rules/`, `.cursorrules`, `.cursor/rules/*`, `.github/copilot-instructions.md`, `COPILOT.md`, `.github/instructions/`
- Tracking: `TODO.md`, `ROADMAP.md`, `ISSUES.md`, issue trackers if a `gh`/`glab` command already works (skip if it would need a new login)
- Package manifests and lockfiles: `package.json`, `pnpm-lock.yaml`, `yarn.lock`, `bun.lock`, `package-lock.json`, `pyproject.toml`, `requirements.txt`, `Pipfile`, `Cargo.toml`, `go.mod`, `Gemfile`, `composer.json`, `pom.xml`, `build.gradle*`, `mix.exs`, `deno.json`, and similar
- Tests: `test/`, `tests/`, `__tests__/`, `spec/` (test trees — not plugin specs), `*_test.*`, `*.test.*`, `*.spec.*`, and config such as `jest.config.*`, `vitest.config.*`, `pytest.ini`, `phpunit.xml`
- CI: `.github/workflows/`, `.gitlab-ci.yml`, `.circleci/`, `Jenkinsfile`, `azure-pipelines.yml`, `Makefile`
- Scripts and commands in manifests (test, lint, format, build, start, dev)
- Git: current branch, default branch, recent commits, other local branches
- Open `TODO` / `FIXME` / `XXX` / `HACK` / `BUG` comments in source (search; do not "fix" them here)
- **Legacy plugin layout:** repo-root `spec/` (numbered `00-`… files), repo-root `state.md`, `development-tracker/` or `development tracker/`

Also note the apparent stack, app entrypoints, and whether there is a UI (CSS, design tokens, components, templates).

### 2b. Migrate legacy layout (offer; never silent delete)

If inventory found root `spec/` / `state.md` / `implementation-plan.md` or `development-tracker/` (or `development tracker/`), **ask** to migrate into `.agentic/` using the rules in `assets/layout.md`:

1. Create `.agentic/` if missing.
2. Merge at **file** granularity (not whole directories). For each file under root `spec/` → `.agentic/spec/`, and for root `state.md` / `implementation-plan.md` → the matching `.agentic/` paths: **copy** when the same relative path is absent; if it exists with the same content, list it as skipped; if it exists with different content, **report both paths and ask** which copy wins before overwriting either. Do not leave remaining root `spec/` files behind just because `.agentic/spec/` (or some files in it) already exist.
3. For each legacy phase folder, map into `.agentic/phases/NN-kebab-slug/` (spaces → hyphens; lowercase slug) and merge files the same way — absent → copy; same content → skipped; different content → report both paths and ask which wins. Do not skip an entire phase because the destination directory exists. If the destination still has no `state.md`, create one from `assets/phase-state.md` (fill Name / Folder).
4. Refresh **Phases** in `.agentic/state.md` to the new relative paths. Set **Active phase** only to a folder that has `state.md` (usually `.` after migrating the primary ledger; never point Active at a phase that still lacks one).
5. Leave the old paths in place until the user confirms removal. Never silently delete. Report copied paths, skipped paths, created phase ledgers, and open conflicts.

If they decline migration, continue writing new files under `.agentic/` and note that both layouts may coexist until they migrate.

### 3. Interview only on gaps and intent

Reuse the spec-grill style, but only for what you cannot observe:

- Numbered questions.
- Recommend an answer to each question (best guess from the repo, clearly marked as a recommendation).
- Wait for the user before treating a recommendation as approved.

Typical gaps: what they want next, whether inferred test/lint/build/run commands are right, intended architecture that is not in the code yet, known bugs not visible in comments, platforms that matter, and anything in the README that contradicts the code.

Do not re-ask things the repo already answers.

### 3b. Choose the ticket backend (once)

Ask once, with a recommended answer, where tickets should live: `local` (recommended unless they already use Linear or GitHub Issues for this repo), `linear`, or `github`. If they pick `linear`, collect team, optional project, labels, and status names (`Todo`, `In Progress`, `Done` unless their workspace uses others). If they pick `github`, confirm the `owner/repo`.

Write `.agentic/config.md` from this skill's bundled `assets/config.md` only if the file does not already exist, or if the user asked to change it. Read `assets/ticket-backends.md`. If they want Linear but the MCP is not connected, say so, write the Linear details they gave, and use `local` for this run's ticket writing unless they want to stop.


### 4. Write a short `.agentic/spec/` tree from the code

Create `.agentic/spec/` if it is missing. Write the always-present four when they are absent (see `assets/layout.md`):

- `.agentic/spec/00-overview.md` — what the system is (observed), plus intended goals the user approved
- `.agentic/spec/06-ui-design.md` — design language, or a short placeholder if there is no UI yet
- `.agentic/spec/07-architecture.md` — stack, modules, boundaries, how to test/lint/build/run
- `.agentic/spec/08-milestones.md` — what already shipped vs what is next

Extra numbered files only when that work actually exists in the repo or the user confirmed it. Name them `NN-kebab-slug.md` from the work, with a matching H1. Do not copy `01-data-and-sync.md`, `02-agent-and-tools.md`, `03-memory-and-context.md`, `04-commands-and-skills.md`, or `05-review-video.md` unless that is this project's work. If a spec already on disk has a filename that does not describe its body, follow the rename steps in `assets/layout.md` (ask first; never overwrite a different file at the destination).

It is fine to have only the four always-present files.

In every spec file:

- Separate **Observed** from **Intended (ask user)** (or **Intended (approved)** after the interview).
- Keep it short. Link to existing docs (`README.md`, ADRs, `CLAUDE.md`) instead of copying them.
- If a given spec file already exists under `.agentic/spec/`, do not overwrite it. Append or refresh a marked `agentic-engineering` block with newly observed facts.

### 5. Merge conventions into agent guidance

Infer current conventions from the inventory: package manager, test command, lint, format, build, run/dev, branch habits, and pointers to existing rules.

- If `AGENTS.md` is missing and `CLAUDE.md` is missing, create root `AGENTS.md` from `assets/AGENTS.md`, then fill the marked block with observed conventions (and point at `.agentic/`). Do not also create a new `CLAUDE.md`.
- If `AGENTS.md` and/or `CLAUDE.md` already exist, append or refresh the marked block in each file that already exists. Do not create the other file just to mirror it. Point the block at `.agentic/` and the existing guidance; do not duplicate it.
- Leave `.cursor/rules`, `.cursorrules`, and copilot instruction files in place. Mention them in the marked block so later agents still read them.

The marked block should include, when known: test command, lint command, format command, build command, run/dev command, and "follow the existing repo style."

### 6. Write or merge `.agentic/state.md`

If `.agentic/state.md` is missing, create it (you may start from `assets/state.md`). If it exists, merge: keep existing tickets and notes; refresh the baseline sections inside a marked block or clearly named headings without deleting user-added tickets.

`.agentic/state.md` must include:

- **Phases** / **Active phase** — `.` for the adoption baseline; later `/fix-issues` adds `phases/NN-slug` (see `assets/phases.md` / `layout.md`).
- **Done (existing)** — a baseline of what already works, in plain language. This is not a fake list of completed scaffolding tickets. Do not turn shipped code into `todo` work.
- **Known bugs and debt** — from `FIXME`/`TODO`, failing docs, and user-confirmed issues. Large fix passes should use `/fix-issues` rather than stuffing everything into this list alone.
- **Baseline review** — the inferred test / lint / format commands, and a place to record pass/fail, last run time, and notes. Leave the result as `not run` until the suite is actually executed.
- **Next tickets** — only the remaining work, as vertical slices, with blockers, spec files to read (under `.agentic/spec/`), acceptance criteria, and frontend vs backend (not both). Follow the `create-plan` ticket rules. Do not plan a ground-up rewrite unless the user asked for one.

Recommend this next step explicitly: run the existing test suite and record the result in **Baseline review** before any new `implement` ticket. Prefer `/review-code` for that baseline run. For a batch of post-ship bugs, recommend `/fix-issues`.

If `tickets` is `linear` or `github` and the user already has remaining work to file, you may publish those next tickets now (blocker-first) and keep `.agentic/state.md` as a thin index. Otherwise leave remaining work as local tickets; `/create-plan` or `/ticket-sync` can publish later.


### 7. Commit the docs separately

If this is a git repo, commit only the files this skill added or merged (the `.agentic/` tree, and any `AGENTS.md` / `CLAUDE.md` edits). **Recommend committing `.agentic/`** so the team shares it. Do not include unrelated user changes. Use a message such as `docs: adopt agentic-engineering workflow`. Do not push unless the user asks.

## Afterward

Tell the user:

1. What you found (short inventory), including any migration offered or performed.
2. Which files you created vs merged (all under `.agentic/` plus root `AGENTS.md`).
3. Which questions remain, if any.
4. To read the new or updated specs and `.agentic/state.md`.
5. To run `/review-code` (baseline) before `/implement`.
6. The branch name and commit, if any.

On later runs, skip work that is already up to date and only refresh observed facts that changed.
