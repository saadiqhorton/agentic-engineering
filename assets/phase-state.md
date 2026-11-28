# state.md

Ledger for **this phase only** (a folder under `.agentic/phases/`). Agents in new chat sessions read `.agentic/state.md` first, then this file when it is the **Active phase**. Do not rewrite earlier phases' files.

## Phase

- Name:
- Folder: `.agentic/phases/NN-short-name/`
- Parent / earlier phase: `.agentic/` (initial) or another phases path
- Brief: observed bugs and regressions to fix; not a greenfield rebuild

## How to use this ledger

1. Read this file first (after resolving Active phase from `.agentic/state.md`).
2. Read the spec files listed on the ticket (paths relative to this phase folder, or `.agentic/spec/…` for shared product specs).
3. Implement only the next unblocked ticket.
4. Update status and the handoff section before you stop.
5. After each ticket, run `review-code` with fresh sub-agents: regression tests for the bug, then the repo's format, lint, and full test suite.

## Ticket backend

`local` unless `.agentic/config.md` at the repo's `.agentic/` says otherwise. When the backend is `linear` or `github`, keep this file as a thin index of tracker IDs and believe the tracker if the two disagree.

## Tickets

Each ticket is one observed bug or a tightly related vertical-slice fix. Use Observed / Expected / Evidence. Copy the shape from `assets/ticket.md`.

| ID | Title | Status | Blockers | Specs to read | Layer (frontend or backend, not both) |
| --- | --- | --- | --- | --- | --- |
| T01 | | todo | — | spec/00-issues.md | |

### T01 —

- Status: todo
- Blockers:
- Specs to read:
- Layer:
- Observed:
- Expected:
- Evidence: (exact error text, screenshot note, log line — do not invent)
- Acceptance criteria:
  - [ ] Regression test covers the failure
  - [ ]
- Notes:

## Handoff

Last agent:

Date:

What landed:

What remains:

Review status:

Final checks (format / lint / full suite):
