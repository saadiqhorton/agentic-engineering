---
name: implement
description: Read .agentic/state.md, implement the next unblocked ticket using sub-agents and git worktrees where needed, and update the ledger for the next session. Use only when the user explicitly invokes this skill or explicitly asks you to implement the next ticket. Do not invoke unless the user explicitly specifies.
---

# Implement

Do not start this skill unless the user explicitly asked for it.

Layout: `.agentic/` (`assets/layout.md`). Commit `.agentic/`.

## Existing projects, phases, and ticket backends

- If `.agentic/state.md` is missing and the repo already has code, suggest `/adopt-project` before starting a multi-ticket implementation. For a one-off "just implement this" change, do that change and say the ledger workflow is meant for larger work.
- If you detect legacy root `spec/` / `state.md` or `development-tracker/`, offer the non-destructive migration in `layout.md`.
- Read `.agentic/state.md` first and resolve **Active phase** (`assets/phases.md`). If it is a `phases/…` path, use `.agentic/<that path>/state.md` and `spec/` for this run. Do not edit earlier phases' files.
- If the primary ledger is partial, honor **Done (existing)** and **Baseline review**. Prefer not to start new primary tickets until a baseline test result is recorded, unless the user overrides that. Phase folders from `/fix-issues` are allowed after a ship even when the baseline section exists.
- Follow the repo's existing code style, test command, and lint. Do not impose the bundled templates on the project.
- Read `.agentic/config.md` and this skill's bundled `assets/ticket-backends.md`.
  - `local`: pick the next unblocked ticket from the **active** `state.md` and update that ledger when you stop.
  - `linear` or `github`: pick the next unblocked issue from the tracker (use the active `state.md` index as a hint; believe the tracker if they disagree). Set it to in progress, and link the branch or PR on the issue. If the MCP or `gh` is unavailable, degrade to `local` for this run and say so.


## Prompt

Use this on-screen prompt from the source video, limited here to the implementation work. The review half of the same prompt belongs to the `review-code` skill; do not skip review, and do not pretend it already happened.

> read @./state.md use sub agents & git worktrees wherever needed.

(In this package the ledger path is `.agentic/state.md`, or the active phase ledger under `.agentic/phases/…`.)

The full on-screen prompt, which the source video then pasted into `state.md`, continues:

> after implementation, spawn fresh, unbiased sub agents to create comprehensive test cases to challenge the development, test whether the acceptance criteria is met, check if design principles are followed correctly, and run the full test suite.

After you finish a ticket, tell the user to run `review-code` (or run it only if they explicitly asked you to review in the same turn).

## Procedure

1. Read `.agentic/state.md` first, then the **Active phase** ledger if it is not `.`.
2. Read the spec files listed on the chosen ticket (under `.agentic/spec/` or the phase `spec/`), plus root `AGENTS.md`. If you are implementing frontend, also use the reference images and `.agentic/spec/06-ui-design.md` unless the ticket names another file. Read these fully before writing code.
3. Pick the next ticket that is not blocked. Do not start a ticket whose blockers are unfinished. Do not expand the ticket into a horizontal slice or combine frontend and backend.
4. If requirements are ambiguous, ask the user. Never invent requirements. For bug tickets, honor Observed / Expected / Evidence; do not invent error text.
5. Use sub-agents and git worktrees wherever they help isolate the ticket's work. If you do not need them for a small, clearly scoped change, say so and proceed.
   - If the project is **not a git repo**, or worktrees are unavailable, run sub-agents **one at a time in the main working tree** instead of in parallel. Tell the user you are doing that, and record it in the active ledger (for example under the handoff). You may suggest `git init` so worktrees become possible later; **never** run `git init` unless the user asks.
6. Implement only that ticket, against its acceptance criteria.
7. Update the **active** `state.md` before you stop: ticket status, what landed, what remains, and a handoff the next agent can use in a new session.

If the user asked to "just implement this" for a small bug or small feature, and there is no `.agentic/state.md`, do the small change they asked for and say that the ledger workflow is meant for larger work.
