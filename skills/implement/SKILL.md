---
name: implement
description: Read .agentic/state.md, implement the next unblocked ticket using sub-agents and git worktrees where needed, and update the ledger for the next session. Use only when the user explicitly invokes this skill or explicitly asks you to implement the next ticket. Do not invoke unless the user explicitly specifies.
disable-model-invocation: true
---

# Implement

Do not start this skill unless the user explicitly asked for it.

Before starting, follow the shared setup in `assets/layout.md` and the ticket backend in `.agentic/config.md` (`assets/ticket-backends.md`).

If the primary ledger is partial, honor **Done (existing)** and **Baseline review**. Prefer not to start new primary tickets until a baseline test result is recorded, unless the user overrides that. Phase folders from `/fix-issues` are allowed after a ship even when the baseline section exists.

After you finish a ticket, tell the user to run `review-code` (or run it only if they explicitly asked you to review in the same turn).

## Procedure

1. Pick the next unblocked ticket in the active phase through the configured backend. Keep it a vertical slice with frontend and backend in separate tickets.
2. Read the spec files listed on the chosen ticket (under `.agentic/spec/` or the phase `spec/`), plus root `AGENTS.md`. If you are implementing frontend, also use the reference images and `.agentic/spec/06-ui-design.md` unless the ticket names another file. Read these fully before writing code.
3. If requirements are ambiguous, ask the user. Never invent requirements. For bug tickets, honor Observed / Expected / Evidence; do not invent error text.
4. Use sub-agents and git worktrees wherever they help isolate the ticket's work. If you do not need them for a small, clearly scoped change, say so and proceed.
   - If the project is **not a git repo**, or worktrees are unavailable, run sub-agents **one at a time in the main working tree** instead of in parallel. Tell the user you are doing that, and record it in the active ledger (for example under the handoff). You may suggest `git init` so worktrees become possible later; **never** run `git init` unless the user asks.
5. Implement only that ticket, against its acceptance criteria.
6. Update the **active** `state.md` before you stop: ticket status, what landed, what remains, and a handoff the next agent can use in a new session.

If the user asked to "just implement this" for a small bug or small feature, and there is no `.agentic/state.md`, do the small change they asked for and say that the ledger workflow is meant for larger work.
