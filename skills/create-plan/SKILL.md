---
name: create-plan
description: Create an implementation plan and a .agentic/state.md ledger/tracker for agents working in different chat sessions, using vertical-slice tickets with blockers, spec files to read, and acceptance criteria. Use only when the user explicitly invokes this skill or explicitly asks you to create the plan and state.md. Do not invoke unless the user explicitly specifies.
---

# Create plan

Do not start this skill unless the user explicitly asked for it.

Layout: ledgers and specs live under **`.agentic/`** (`assets/layout.md`). Commit `.agentic/`.

## Existing projects, phases, and ticket backends

- If this repo already has substantial code and no `.agentic/state.md`, suggest `/adopt-project` first (unless the user explicitly wants a greenfield plan anyway).
- If you detect legacy root `spec/` / `state.md` or `development-tracker/`, offer the non-destructive migration in `layout.md` before planning.
- If the user wants a **bug / post-launch** pass, prefer `/fix-issues` (new `.agentic/phases/NN-slug/`) instead of rewriting the primary plan. See `assets/phases.md`.
- If `.agentic/state.md` already exists, do not wipe **Done (existing)**, **Baseline review**, known debt, **Phases**, or a tracker index. Add or revise only upcoming tickets for the **Active phase**.
- Follow the repo's existing style and the test/lint/build/run commands in `AGENTS.md` or `.agentic/config.md` over the bundled templates.
- Before publishing tickets, read `.agentic/config.md` and this skill's bundled `assets/ticket-backends.md`.
  - `local` (default): write the full ledger into the active phase's `state.md`.
  - `linear` or `github`: after the user approves the breakdown, publish tickets to the tracker in blocker-first order, then write a thin `state.md` index of IDs. If the Linear MCP or `gh` is unavailable, degrade to `local` for this run and say so.


Read `.agentic/spec/` (or the active phase `spec/`) and root `AGENTS.md` fully before planning. Ask the user when requirements are ambiguous. Never invent requirements. If a spec's filename or H1 does not describe its body, follow the rename steps in `assets/layout.md` before citing that path on tickets, so the ledger does not lock in a leftover name.

## Prompt

Use this on-screen prompt from the source video:

> create an implementation plan for this project and a state.md file that acts as a ledger/tracker for agents working in different chat sessions. state.md will be the first file any new agent reads before implementation

Write the plan under `.agentic/` (optional `implementation-plan.md`) and create `.agentic/state.md` if it does not exist (include **Phases** / **Active phase** from `assets/state.md`). If it already exists, merge: keep **Done (existing)**, **Baseline review**, debt, **Phases**, and any tracker index, and update the upcoming ticket list for the active phase. When **Active phase** is a `phases/…` path, write tickets into `.agentic/<that path>/state.md` instead of replacing the primary ticket list. Start from `assets/state.md` and `assets/ticket.md` only when creating a new file.

The active `state.md` is the handoff ledger. Older agents must leave enough in it that a newer agent in a new chat session can pick up the remaining work.

## Rules for every ticket

These nine rules were shown on screen in the source video (rule 9 was partly cut off on screen; the spoken line completes it):

1. Every ticket must be a vertical slice, not a horizontal slice.
2. Every ticket can be implemented by a fresh new agent.
3. Build a few, but deep modules with small interfaces.
4. Don't have frontend & backend in the same ticket. Keep them in different tickets.
5. Always use the reference images & design spec whenever implementing frontend.
6. Include blockers that need to be completed before every ticket. Mention spec files an agent needs to read before implementing that ticket.
7. Start the project with scaffolding and defining project structure cleanly to enforce clean code practices.
8. Define acceptance criteria for each ticket.
9. Create as few tickets as possible given these constraints.

### Vertical vs horizontal slices

From the source video: a **vertical slice** implements one feature down the stack (for example an endpoint, then its business logic, then its data access) when you add that feature. A **horizontal slice** writes all schemas and tools first, then the entire controller layer, then the data layer. Do not plan horizontal slices. The video calls that a bad way of coding that agents otherwise lean toward.

Do not put frontend and backend in the same ticket. The source video's reason: it visibly reduces code quality.

Include blockers so an agent cannot start ticket 7 when ticket 5 is unfinished. List the spec files a ticket's agent must read (paths under `.agentic/spec/` or the phase `spec/`).

## Ticket shape

For each ticket record at least:

- A short title and a one-agent scope
- Status (for example `todo`, `blocked`, `in progress`, `done`)
- Blockers (other tickets that must be done first)
- Spec files to read before implementing
- Acceptance criteria
- Whether this is frontend or backend (not both)

Start with scaffolding and a clean project structure. End with whatever polishing and packaging the approved specs actually require. The source video's plan happened to produce 14 tickets from scaffolding through polishing and packaging; that number is not a target. Prefer fewer tickets, as long as the nine rules still hold.

## After writing

Tell the user to read the plan and `.agentic/state.md`, and to **commit `.agentic/`**. The next explicit step is `implement` for the first unblocked ticket, then `review-code`.
