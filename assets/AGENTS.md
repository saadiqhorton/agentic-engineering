# AGENTS.md

Starter project guidance for coding agents. This is a template, not a transcription: the source video showed a root `AGENTS.md` in the spec tree but did not show the file body.

Plugin-managed project state lives under **`.agentic/`** (commit it). See that folder's layout in the agentic-engineering skill assets (`layout.md`). This file stays at the **repo root** so harnesses find it.

## Read first

- Read `.agentic/state.md` first when it exists. Honor **Active phase**: if it is not `.`, open `.agentic/<active>/state.md` and that phase's `spec/`.
- Product requirements live in `.agentic/spec/` (initial phase) or the active phase's `spec/`. Read the spec files named on the current ticket before writing code. Mistakes in the specs get passed down the line, so do not silently "fix" them — ask.
- Ticket backend: `.agentic/config.md` (`local` | `linear` | `github`).
- Do not invent requirements. If something is ambiguous, ask the user.
- Post-launch / regression passes use `/fix-issues` → `.agentic/phases/NN-short-name/`, leaving earlier phases untouched.

## Implementation rules

- One ticket at a time. Honor blockers listed in the **active** phase's `state.md`.
- Every ticket is a vertical slice, not a horizontal slice. Do not put frontend and backend in the same ticket.
- When implementing frontend, use the reference images and the design spec (`.agentic/spec/06-ui-design.md` unless the ticket names another file).
- Leave a handoff in the active `state.md` for the next agent: what landed, what remains, and whether review still needs to run.

## Review

After a ticket is implemented, a fresh, unbiased agent should add challenging tests (including regression tests for bug tickets), check acceptance criteria and design principles, and run the full test suite — plus the repo's format and lint commands when they exist.

## Ticket backend

Details are in `ticket-backends.md`, bundled in the `assets/` folder of each agentic-engineering skill. When tickets are local, `.agentic/state.md` (or the active phase ledger) is the source of truth. When they live in Linear or GitHub, that ledger is only an index.

On an existing project, `/adopt-project` may append a marked `agentic-engineering` block to this file. Replace only the text between those markers when refreshing.
