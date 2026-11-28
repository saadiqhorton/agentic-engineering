# AGENTS.md

Starter project guidance for coding agents. This is a template, not a transcription: the source video showed a root `AGENTS.md` in the spec tree but did not show the file body.

## Read first

- If `state.md` exists, it is the ledger/tracker for agents working in different chat sessions. A new agent that is about to implement should read root `state.md` first, honor **Active phase**, and then open that phase's `state.md` when the active path is under `development-tracker/`.
- Product requirements live in `spec/` (root for the initial phase, or the active phase's `spec/` for later passes). Read the spec files named on the current ticket before writing code. Mistakes in the specs get passed down the line, so do not silently "fix" them — ask.
- Do not invent requirements. If something is ambiguous, ask the user.
- Post-launch / regression passes use `/fix-issues`, which adds `development-tracker/NN - …/` and leaves earlier phases untouched.

## Implementation rules

- One ticket at a time. Honor blockers listed in the **active** phase's `state.md`.
- Every ticket is a vertical slice, not a horizontal slice. Do not put frontend and backend in the same ticket.
- When implementing frontend, use the reference images and the design spec (`spec/06-ui-design.md` at root, unless the ticket names a phase-local design note).
- Leave a handoff in the active `state.md` for the next agent: what landed, what remains, and whether review still needs to run.

## Review

After a ticket is implemented, a fresh, unbiased agent should add challenging tests (including regression tests for bug tickets), check acceptance criteria and design principles, and run the full test suite — plus the repo's format and lint commands when they exist.

## Ticket backend

Read `.agentic/config.md` if it exists (`tickets: local | linear | github`). Details are in `ticket-backends.md`, bundled in the `assets/` folder of each agentic-engineering skill. When tickets are local, `state.md` is the source of truth. When they live in Linear or GitHub, `state.md` is only an index.

On an existing project, `/adopt-project` may append a marked `agentic-engineering` block to this file. Replace only the text between those markers when refreshing.
