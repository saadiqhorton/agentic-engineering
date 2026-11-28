# state.md

Ledger/tracker for agents working in different chat sessions. Lives at **`.agentic/state.md`**. A new implementing agent should read this file first, then follow **Active phase**.

This is a template. Fill it during `create-plan` and update it after every `implement` and `review-code` pass. Commit the whole `.agentic/` directory with the project.

## Project

- Brief:
- Specs: `.agentic/spec/`
- Design spec: `.agentic/spec/06-ui-design.md`
- Reference images:

## Phases

Initial work uses `.agentic/spec/` and this file. Later passes use `.agentic/phases/NN-short-name/` (no spaces in folder names). See `layout.md` / `phases.md` in skill assets. `/fix-issues` creates the next phase folder.

| Phase | Path (relative to `.agentic/`) | Role |
| --- | --- | --- |
| 01 (initial) | `.` | Project creation / adoption |

**Active phase:** `.`

When **Active phase** is a `phases/…` path, `implement` and `review-code` read `.agentic/<that path>/state.md` and `spec/`. Leave earlier phases untouched.

## How to use this ledger

1. Resolve **Active phase** (above). If it is not `.`, open that folder under `.agentic/` and work from its `state.md`.
2. Read this file first when the active phase is `.`.
3. Read the spec files listed on the ticket you are about to implement (under `.agentic/spec/` or the phase `spec/`).
4. Implement only the next unblocked ticket.
5. Update status and the handoff section before you stop.

Review instruction from the source video (pasted into `state.md` there). After implementation, run it with a fresh agent (`review-code`):

> read @./state.md use sub agents & git worktrees wherever needed. after implementation, spawn fresh, unbiased sub agents to create comprehensive test cases to challenge the development, test whether the acceptance criteria is met, check if design principles are followed correctly, and run the full test suite.

(In this package the ledger path is `.agentic/state.md`, or the active phase ledger under `.agentic/phases/…`.)


## Ticket backend

`local` unless `.agentic/config.md` says otherwise. When the backend is `linear` or `github`, keep this file as a thin index of tracker IDs and believe the tracker if the two disagree.

## Done (existing)

For brownfield repos (filled by `adopt-project`). What already works today. Do not turn this into `todo` tickets.

-

## Known bugs and debt

-

## Baseline review

- Test command:
- Lint / format commands:
- Result: not run
- Last run:
- Notes:

## Tickets

Copy the skill's bundled `assets/ticket.md` for each ticket, or keep the table and the per-ticket sections below in sync.

| ID | Title | Status | Blockers | Specs to read | Layer (frontend or backend, not both) |
| --- | --- | --- | --- | --- | --- |
| T00 | Scaffolding and project structure | todo | — | .agentic/spec/00-overview.md, .agentic/spec/07-architecture.md | — |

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
