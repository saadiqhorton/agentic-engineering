---
name: fix-issues
description: Start a post-launch or regression fix phase from a list of observed bugs. Creates a new numbered development-tracker phase folder with its own scoped spec delta, tickets, and state.md, leaving earlier phases untouched. Use after a first build when bugs show up in use or review, or when the user asks to fix issues / post-launch problems with the same research-plan-implement-review loop.
---

# Fix issues (post-launch phase)

Run the **same** workflow again for observed bugs, in a **new phase folder**. The source video (after the first build) showed bugs found while using the app, then a second folder under a development tracker with its own `spec/`, tickets, plan, and `state.md`. The exact fix prompt was not shown on camera — do not invent wording attributed to the video.

This skill only scaffolds the phase and tickets. Implementation and review stay on `/implement` and `/review-code`.

## Guardrails

- Do not overwrite root `spec/`, root `state.md` ticket history, or any existing `development-tracker/NN - …/` folder contents. Create a **new** numbered folder.
- Do not invent bugs, error codes, or acceptance criteria. Use only issues the user listed, or ones clearly recorded in root `state.md` (**Known bugs and debt**) / review notes, with evidence they provided or that is already in the repo.
- Do not start implementing in this skill. After writing the phase, tell the user to run `/implement` then `/review-code` in fresh sessions.
- Follow `.agentic/config.md` and this skill's bundled `assets/ticket-backends.md` (`local` / `linear` / `github`). If the backend is unavailable, degrade to `local` for this run and say so.
- On brownfield repos without `state.md`, suggest `/adopt-project` first unless the user only wants a one-off fix outside the ledger (then say so and stop, or do a single small fix without a phase if they insist).

## Procedure

### 1. Collect issues

Gather a concrete list. Prefer the user's pasted bugs. Also offer to pull from root `state.md` **Known bugs and debt** or recent review failures if present.

For each issue record:

- Short title
- **Observed** vs **Expected**
- **Evidence** (exact error text, status codes, UI behavior). Example shape from the source video's on-screen errors (illustrative only): API `400` / unknown identifier, `403` / insufficient scopes — use the project's real evidence, not these strings, unless the user supplied them.
- Layer hint (frontend or backend, not both) when obvious; otherwise ask

If the list is empty, ask for it. Do not invent items to fill a template.

### 2. Confirm phase name

Recommend a short name (default: `Post-launch fixes`). Allow the user to rename. One phase can hold several related bugs; start a later phase only when they ask for a new pass.

### 3. Choose the next folder

Read this skill's bundled `assets/phases.md`.

1. Ensure `development-tracker/` exists (create it if missing).
2. List existing entries matching `NN - *`.
3. Next number = max existing `NN` + 1. If there are none and the repo already has root `state.md` or `spec/`, start at `02` (root counts as the first phase). If the repo has no root ledger/specs yet, start at `01`.
4. Create `development-tracker/NN - <Short name>/` with:
   - `spec/00-issues.md` — scoped delta only (see below)
   - `state.md` — from `assets/phase-state.md`, filled for this phase
   - `implementation-plan.md` — short plan: ordered tickets, blockers, what "done" means for the phase (not a copy of the whole product plan)

Leave every earlier phase and the root `spec/` tree untouched.

### 4. Write the scoped spec delta

In `spec/00-issues.md` (paths inside the phase folder):

- Phase goal in one short paragraph
- One subsection per bug: Observed, Expected, Evidence, pointers to root specs that still apply (link to `../../spec/...` or repo-root paths — do not duplicate the whole tree)
- Out of scope: rewrite, unrelated features

Keep it concise. This is a delta, not a second greenfield grill.

### 5. Write tickets

Apply the same nine ticket rules as `create-plan` (vertical slices, blockers, specs to read, acceptance criteria, frontend/backend split, as few tickets as possible). Prefer **one ticket per bug** when each is independently fixable; split only when frontend and backend must stay separate or blockers require it.

Every bug ticket must include Observed / Expected / Evidence and an acceptance criterion that a **regression test** covers the failure.

- `local`: full ticket bodies in the phase `state.md`.
- `linear` / `github`: after the user approves the breakdown, publish blocker-first to the tracker, then keep the phase `state.md` as a thin index. Config lives at the **repo root** `.agentic/config.md`.

### 6. Point the root ledger at this phase

If root `state.md` is missing, create a minimal one (from `assets/state.md`) with **Phases** and **Active phase** only, plus a pointer that detailed tickets live in the phase folder — do not fabricate a greenfield ticket list.

Update root `state.md`:

- **Phases** table: add the new folder; leave prior rows
- **Active phase**: set to the new folder path (repo-relative)
- Optionally move or copy short titles into **Known bugs and debt** as references to the phase tickets — do not delete prior notes

### 7. Afterward

Tell the user:

1. The new folder path and what was written.
2. That earlier phases were left untouched.
3. To run `/implement` in a **new** session (reads **Active phase** `state.md`).
4. After each ticket, `/review-code` in a fresh session: unbiased sub-agents add regression tests, then run the repo's **format**, **lint**, and **full test** commands (from `AGENTS.md` / `.agentic` / package scripts / CI). Do not claim those passed unless they were run.
5. When the phase is done, they may clear or retarget **Active phase** back to `.` for root work.
