---
name: fix-issues
description: Start a post-launch or regression fix phase from a list of observed bugs. Creates a new numbered .agentic/phases/NN-short-name folder with its own scoped spec delta, tickets, and state.md, leaving earlier phases untouched. Use after a first build when bugs show up in use or review, or when the user asks to fix issues / post-launch problems with the same research-plan-implement-review loop.
---

# Fix issues (post-launch phase)

Run the **same** workflow again for observed bugs, in a **new phase folder** under `.agentic/phases/`.

This skill only scaffolds the phase and tickets. Implementation and review stay on `/implement` and `/review-code`.

Before starting, follow the shared setup in `assets/layout.md` and the ticket backend in `.agentic/config.md` (`assets/ticket-backends.md`).

## Guardrails

- Do not overwrite `.agentic/spec/`, `.agentic/state.md` ticket history, or any existing `.agentic/phases/NN-*/` contents. Create a **new** numbered folder.
- Do not invent bugs, error codes, or acceptance criteria. Use only issues the user listed, or ones clearly recorded in `.agentic/state.md` (**Known bugs and debt**) / review notes, with evidence they provided or that is already in the repo.
- Do not start implementing in this skill. After writing the phase, tell the user to run `/implement` then `/review-code` in fresh sessions.
For a one-off fix outside the ledger, explain that this skill creates a phase. Stop or make a single small fix if the user insists.

## Procedure

### 1. Collect issues

Gather a concrete list. Prefer the user's pasted bugs. Also offer to pull from `.agentic/state.md` **Known bugs and debt** or recent review failures if present.

For each issue record:

- Short title
- **Observed** vs **Expected**
- **Evidence** (exact error text, status codes, UI behavior).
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

Write tickets through the configured backend. Use the new phase ledger for the full local tickets or tracker index.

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
4. When a ticket is `implemented, awaiting review`, run `/review-code` in a fresh session. Check UI changes by hand first. Fresh sub-agents add regression tests, then run format, lint, type checks, and the full test suite. Review reports failures. Route fixes through `/implement`.
5. When the phase is done, they may set **Active phase** back to `.` for primary ledger work.
