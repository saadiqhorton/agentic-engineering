---
name: implement
description: Read .agentic/state.md, implement the next unblocked ticket using sub-agents and git worktrees where needed, and update the ledger for the next session. Use only when the user explicitly invokes this skill or explicitly asks you to implement the next ticket. Do not invoke unless the user explicitly specifies.
disable-model-invocation: true
---

# Implement

Do not start this skill unless the user explicitly asked for it.

Before starting, follow the shared setup in `assets/layout.md` and the ticket backend in `.agentic/config.md` (`assets/ticket-backends.md`).

If the primary ledger is partial, honor **Done (existing)** and **Baseline review**. Prefer not to start new primary tickets until a baseline test result is recorded, unless the user overrides that. Phase folders from `/fix-issues` are allowed after a ship even when the baseline section exists.

## Procedure

1. Pick the next unblocked ticket in the active phase through the configured backend. Prioritize an unblocked fix ticket created by review. Set the chosen ticket to `in progress`. Keep it a vertical slice with frontend and backend in separate tickets.
2. Read the spec files listed on the chosen ticket (under `.agentic/spec/` or the phase `spec/`), plus root `AGENTS.md`. If you are implementing frontend, also use the reference images and `.agentic/spec/06-ui-design.md` unless the ticket names another file. Read these fully before writing code.
3. If requirements are ambiguous, ask the user. Never invent requirements. For bug tickets, honor Observed / Expected / Evidence; do not invent error text.
4. Use sub-agents and git worktrees wherever they help isolate the ticket's work. If you do not need them for a small, clearly scoped change, say so and proceed.
   - If the project is **not a git repo**, or worktrees are unavailable, run sub-agents **one at a time in the main working tree** instead of in parallel. Tell the user you are doing that, and record it in the active ledger (for example under the handoff). You may suggest `git init` so worktrees become possible later; **never** run `git init` unless the user asks.
5. Implement only that ticket, against its acceptance criteria.
6. Find the repo's type check, lint, and tests that cover the ticket. Check `AGENTS.md`, `.agentic/spec/07-architecture.md`, manifests such as `package.json`, `pyproject.toml`, or `Makefile`, and CI. Run each check. Skip a check only when the repo has none, and record the gap.
7. Record each exact command and result in the active ledger, along with what landed and what remains. Fix failures within scope and rerun the affected checks. If a check still fails or cannot run, leave the ticket `in progress` and include the command and an output summary in the handoff.
8. When every available check passes, set the ticket to `implemented, awaiting review`. Only review can set it to `done`. When you finish the last open fix ticket linked from a `changes requested` ticket, also set that original ticket back to `implemented, awaiting review` so review checks it again. Tell the user to run `/review-code` in a fresh session. Run review in the same turn only at the user's explicit request.

If the user asked to "just implement this" for a small bug or small feature, and there is no `.agentic/state.md`, do the small change they asked for and say that the ledger workflow is meant for larger work.
