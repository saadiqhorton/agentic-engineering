# state.md

Ledger/tracker for agents working in different chat sessions. A new implementing agent should read this file first.

This is a template. Fill it during `create-plan` and update it after every `implement` and `review-code` pass.

## Project

- Brief:
- Specs: `spec/`
- Design spec: `spec/06-ui-design.md`
- Reference images:

## How to use this ledger

1. Read this file first.
2. Read the spec files listed on the ticket you are about to implement.
3. Implement only the next unblocked ticket.
4. Update status and the handoff section before you stop.

Review instruction from the source video (pasted into `state.md` there). After implementation, run it with a fresh agent (`review-code`):

> read @./state.md use sub agents & git worktrees wherever needed. after implementation, spawn fresh, unbiased sub agents to create comprehensive test cases to challenge the development, test whether the acceptance criteria is met, check if design principles are followed correctly, and run the full test suite.


## Ticket backend

`local` unless `.agentic/config.md` says otherwise. When the backend is `linear` or `github`, keep this file as a thin index of tracker IDs and believe the tracker if the two disagree.

## Done (existing)

For brownfield repos (filled by `adopt-project`). What already works today. Do not turn this into `todo` tickets.

-

## Known bugs and debt

-

## Baseline review

- Test command:
- Result: not run
- Last run:
- Notes:

## Tickets

Copy `assets/ticket.md` for each ticket, or keep the table and the per-ticket sections below in sync.

| ID | Title | Status | Blockers | Specs to read | Layer (frontend or backend, not both) |
| --- | --- | --- | --- | --- | --- |
| T00 | Scaffolding and project structure | todo | — | spec/00-overview.md, spec/07-architecture.md | — |

### T00 — Scaffolding and project structure

- Status: todo
- Blockers: none (first ticket; planning rule: start with scaffolding and a clean project structure)
- Specs to read:
- Layer:
- Acceptance criteria:
  - [ ]
- Notes:

## Handoff

Last agent:

Date:

What landed:

What remains:

Review status:
