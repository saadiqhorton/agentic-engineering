---
name: adopt-project
description: Adopt an already-started (brownfield) repo into this workflow without overwriting existing files. Inventory the codebase, reverse-engineer short observed-vs-intended specs under .agentic/, merge conventions into AGENTS.md or CLAUDE.md, write a .agentic/state.md baseline, offer migration from legacy layouts, interview only on gaps, and commit the docs on a branch. Use when the project already has code, docs, or conventions and does not yet use this system, or when .agentic/state.md is missing in an existing repo.
---

# Adopt an existing project

Before starting, follow the shared setup in `assets/layout.md` and the ticket backend in `.agentic/config.md` (`assets/ticket-backends.md`).

## Guardrails

- Never overwrite an existing file. Create a file only when it is absent. If a file already exists, merge by appending or replacing a single clearly marked block (see Idempotency). If a merge would drop user content, stop and ask.
- Do not invent requirements. Label every claim **Observed** (from the repo) or **Intended (ask user)**.
- Do not start implementation tickets in this skill. After the docs are in place, recommend a baseline test run (`review-code`) before any new `implement` work. Observed bugs after adoption belong in `/fix-issues` (`.agentic/phases/NN-slug/`), not in a fake greenfield rewrite.
- If the config, baseline, and adopted specs already look complete, report that, refresh only stale observed facts, and exit.

## Idempotency

Use these markers for a block owned by this skill.

```html
<!-- agentic-engineering:start -->
<!-- agentic-engineering:end -->
```

- If the markers are present, refresh only their contents. Preserve user additions and all existing requirement labels.
- If the file exists but has no markers, append the marked block at the end. Do not rewrite the user's earlier sections.
- Inside the block, start with a heading such as `## Agentic engineering (adopted)` so the section stays visible in previewers that hide comments.

A ready-made block lives in this skill's bundled `assets/adopt-section.md`.

## Procedure

### 1. Branch

In a git repo, check `git status` and switch to `docs/adopt-agentic-engineering`, creating it from the current branch if needed. Preserve dirty changes. Ask before touching other files if you cannot isolate your doc edits. Outside a git repo, write the files and report that there is no branch to commit.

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

Also note the stack, app entrypoints, UI evidence (CSS, tokens, components, templates), and any legacy paths listed in `assets/layout.md`. Follow its migration procedure when applicable.

### 3. Interview only on gaps and intent

Follow the `spec-grill` interview procedure for short rounds and fact lookup before asking. Ask only about gaps and intent.

If `.agentic/config.md` is missing, run **Choose the ticket backend** in `assets/ticket-backends.md` exactly once.

### 4. Write a short `.agentic/spec/` tree from the code

Create `.agentic/spec/` if it is missing. Write the always-present four when they are absent (see `assets/layout.md`):

- `.agentic/spec/00-overview.md` — what the system is (observed), plus intended goals the user approved. Under **How we'll test this**, record existing test commands or behavior as **Observed** and new checks as **Intended (ask user)**. Ask the user to confirm each new check in the last round.
- `.agentic/spec/06-ui-design.md` — design language, or a short placeholder if there is no UI yet
- `.agentic/spec/07-architecture.md` — stack, modules, boundaries, how to test/lint/build/run
- `.agentic/spec/08-milestones.md` — what already shipped vs what is next

Extra numbered files only when that work actually exists in the repo or the user confirmed it. Name them `NN-kebab-slug.md` from the work, with a matching H1. Start from `assets/spec/extra.md`. If a spec already on disk has a filename that does not describe its body, follow the rename steps in `assets/layout.md` (ask first; never overwrite a different file at the destination).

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

- **Phases** / **Active phase** — `.` for a new adoption baseline. Preserve an existing valid active phase. Later `/fix-issues` adds `phases/NN-slug` (see `assets/phases.md` / `layout.md`).
- **Done (existing)** — a baseline of what already works, in plain language. This is not a fake list of completed scaffolding tickets. Do not turn shipped code into `todo` work.
- **Known bugs and debt** — from `FIXME`/`TODO`, failing docs, and user-confirmed issues. Large fix passes should use `/fix-issues` rather than stuffing everything into this list alone.
- **Baseline review** — the inferred test / lint / format commands, and a place to record pass/fail, last run time, and notes. Leave the result as `not run` until the suite is actually executed.
- **Next tickets** — only the remaining work, as vertical slices, with blockers, spec files to read (under `.agentic/spec/`), acceptance criteria, and frontend vs backend (not both). Follow the `create-plan` ticket rules. Do not plan a ground-up rewrite unless the user asked for one.

If `tickets` is `linear` or `github` and the user already has remaining work to file, you may publish the approved next tickets now using the shared backend rules. Otherwise leave remaining work as local tickets; `/create-plan` or `/ticket-sync` can publish later.

### 7. Commit the docs separately

If this is a git repo, commit only the files this skill added or merged (the `.agentic/` tree, and any `AGENTS.md` / `CLAUDE.md` edits). **Recommend committing `.agentic/`** so the team shares it. Do not include unrelated user changes. Use a message such as `docs: adopt agentic-engineering workflow`. Do not push unless the user asks.

## Afterward

Tell the user:

1. What you found (short inventory), including any migration offered or performed.
2. Which files you created vs merged (all under `.agentic/` plus root `AGENTS.md`).
3. Which questions remain, if any.
4. To read the new or updated specs and `.agentic/state.md`.
5. To run `/review-code` and record **Baseline review** results before any new `/implement` ticket.
6. The branch name and commit, if any.
