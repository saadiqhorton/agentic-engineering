---
name: fix-issues
description: Start a post-launch or regression fix phase from a list of observed bugs. Creates a new numbered .agentic/phases/NN-short-name folder with its own scoped spec delta, tickets, and state.md, leaving earlier phases untouched. Use after a first build when bugs show up in use or review, or when the user asks to fix issues / post-launch problems with the same research-plan-implement-review loop.
---

# Fix issues (post-launch phase)

Run the **same** workflow again for observed bugs, in a **new phase folder** under `.agentic/phases/`. The source video (after the first build) showed bugs found while using the app, then a second folder with its own `spec/`, tickets, plan, and `state.md`. The exact fix prompt was not shown on camera — do not invent wording attributed to the video.

This skill only scaffolds the phase and tickets. Implementation and review stay on `/implement` and `/review-code`. Layout: this skill's bundled `assets/layout.md`.

## Guardrails

- Do not overwrite `.agentic/spec/`, `.agentic/state.md` ticket history, or any existing `.agentic/phases/NN-*/` contents. Create a **new** numbered folder.
- Do not invent bugs, error codes, or acceptance criteria. Use only issues the user listed, or ones clearly recorded in `.agentic/state.md` (**Known bugs and debt**) / review notes, with evidence they provided or that is already in the repo.
- Do not start implementing in this skill. After writing the phase, tell the user to run `/implement` then `/review-code` in fresh sessions.
- Follow `.agentic/config.md` and this skill's bundled `assets/ticket-backends.md` (`local` / `linear` / `github`). If the backend is unavailable, degrade to `local` for this run and say so.
- On brownfield repos without `.agentic/state.md`, suggest `/adopt-project` first unless the user only wants a one-off fix outside the ledger (then say so and stop, or do a single small fix without a phase if they insist).
- If you see a legacy root `spec/` / `state.md` or `development-tracker/`, offer the non-destructive migration in `layout.md` before creating a new phase.

## Procedure

### 1. Collect issues

Gather a concrete list. Prefer the user's pasted bugs. Also offer to pull from `.agentic/state.md` **Known bugs and debt** or recent review failures if present.

For each issue record:

- Short title
- **Observed** vs **Expected**
- **Evidence** (exact error text, status codes, UI behavior). Example shape from the source video's on-screen errors (illustrative only): API `400` / unknown identifier, `403` / insufficient scopes — use the project's real evidence, not these strings, unless the user supplied them.
- Layer hint (frontend or backend, not both) when obvious; otherwise ask

If the list is empty, ask for it. Do not invent items to fill a template.

### 2. Confirm phase name

Recommend a short name (default: `Post-launch fixes`). Allow the user to rename. Derive a kebab-case slug (`post-launch-fixes`). One phase can hold several related bugs; start a later phase only when they ask for a new pass.

### 3. Choose the next folder

Read `assets/layout.md` and `assets/phases.md`.

1. Ensure `.agentic/phases/` exists (create `.agentic/` if missing).
2. List existing entries matching `NN-*`.
3. Next number = max(existing `NN`, `01`) + 1. The first `fix-issues` phase is therefore always at least `02`: initial work owns `01` (the `01 (initial)` row in `assets/state.md`), even when `.agentic/` is empty, config-only, or still being created. Never create a `01-…` folder from this skill.
4. Create `.agentic/phases/NN-slug/` (no spaces) with:
   - `spec/00-issues.md` — scoped delta only
   - `state.md` — from `assets/phase-state.md`, filled for this phase
   - `implementation-plan.md` — short plan: ordered tickets, blockers, what "done" means for the phase

Leave every earlier phase and `.agentic/spec/` untouched.

### 4. Write the scoped spec delta

In the phase's `spec/00-issues.md`:

- Phase goal in one short paragraph
- One subsection per bug: Observed, Expected, Evidence, pointers to `.agentic/spec/…` that still apply (do not duplicate the whole tree)
- Out of scope: rewrite, unrelated features

### 5. Write tickets

Apply the same nine ticket rules as `create-plan`. Prefer **one ticket per bug** when each is independently fixable; split only when frontend and backend must stay separate or blockers require it.

Every bug ticket must include Observed / Expected / Evidence and an acceptance criterion that a **regression test** covers the failure.

- `local`: full ticket bodies in the phase `state.md`.
- `linear` / `github`: after the user approves the breakdown, publish blocker-first to the tracker, then keep the phase `state.md` as a thin index. Config: `.agentic/config.md`.

### 6. Point the primary ledger at this phase

If `.agentic/state.md` is missing, create a minimal one (from `assets/state.md`) with **Phases** and **Active phase** only — do not fabricate a greenfield ticket list.

Update `.agentic/state.md`:

- **Phases** table: add `phases/NN-slug`
- **Active phase:** `phases/NN-slug`
- Optionally note short titles under **Known bugs and debt** as references — do not delete prior notes

### 7. Afterward

Tell the user:

1. The new folder path and what was written; remind them to **commit `.agentic/`**.
2. That earlier phases were left untouched.
3. To run `/implement` in a **new** session (reads **Active phase**).
4. After each ticket, `/review-code` in a fresh session: unbiased sub-agents add regression tests, then run the repo's **format**, **lint**, and **full test** commands.
5. When the phase is done, they may set **Active phase** back to `.` for primary ledger work.
