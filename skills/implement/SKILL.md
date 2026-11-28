---
name: implement
description: Read state.md, implement the next unblocked ticket using sub-agents and git worktrees where needed, and update the ledger for the next session. Use only when the user explicitly invokes this skill or explicitly asks you to implement the next ticket. Do not invoke unless the user explicitly specifies.
---

# Implement

Do not start this skill unless the user explicitly asked for it.

## Existing projects and ticket backends

- If `state.md` is missing and the repo already has code, suggest `/adopt-project` before starting a multi-ticket implementation. For a one-off "just implement this" change, do that change and say the ledger workflow is meant for larger work.
- If `state.md` is partial, honor **Done (existing)** and **Baseline review**. Prefer not to start new tickets until a baseline test result is recorded, unless the user overrides that.
- Follow the repo's existing code style, test command, and lint. Do not impose the bundled templates on the project.
- Read `.agentic/config.md` and this skill's bundled `assets/ticket-backends.md`.
  - `local`: pick the next unblocked ticket from `state.md` and update the ledger when you stop.
  - `linear` or `github`: pick the next unblocked issue from the tracker (use the `state.md` index as a hint; believe the tracker if they disagree). Set it to in progress, and link the branch or PR on the issue. If the MCP or `gh` is unavailable, degrade to `local` for this run and say so.


## Prompt

Use this on-screen prompt from the source video, limited here to the implementation work. The review half of the same prompt belongs to the `review-code` skill; do not skip review, and do not pretend it already happened.

> read @./state.md use sub agents & git worktrees wherever needed.

The full on-screen prompt, which the source video then pasted into `state.md`, continues:

> after implementation, spawn fresh, unbiased sub agents to create comprehensive test cases to challenge the development, test whether the acceptance criteria is met, check if design principles are followed correctly, and run the full test suite.

After you finish a ticket, tell the user to run `review-code` (or run it only if they explicitly asked you to review in the same turn).

## Procedure

1. Read `state.md` first. It is the ledger for agents in different chat sessions and the first file a new implementing agent reads.
2. Read the spec files listed on the chosen ticket, plus any `AGENTS.md` guidance. If you are implementing frontend, also use the reference images and the design spec (`spec/06-ui-design.md`). Read these fully before writing code.
3. Pick the next ticket that is not blocked. Do not start a ticket whose blockers are unfinished. Do not expand the ticket into a horizontal slice or combine frontend and backend.
4. If requirements are ambiguous, ask the user. Never invent requirements.
5. Use sub-agents and git worktrees wherever they help isolate the ticket's work. If you do not need them for a small, clearly scoped change, say so and proceed.
6. Implement only that ticket, against its acceptance criteria.
7. Update `state.md` before you stop: ticket status, what landed, what remains, and a handoff the next agent can use in a new session.

If the user asked to "just implement this" for a small bug or small feature, and there is no `state.md`, do the small change they asked for and say that the ledger workflow is meant for larger work.
