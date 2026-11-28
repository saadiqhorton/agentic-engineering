# AGENTS.md

Starter project guidance for coding agents. This is a template, not a transcription: the source video showed a root `AGENTS.md` in the spec tree but did not show the file body.

## Read first

- If `state.md` exists, it is the ledger/tracker for agents working in different chat sessions. A new agent that is about to implement should read `state.md` first.
- Product requirements live in `spec/`. Read the spec files named on the current ticket before writing code. Mistakes in the specs get passed down the line, so do not silently "fix" them — ask.
- Do not invent requirements. If something is ambiguous, ask the user.

## Implementation rules

- One ticket at a time. Honor blockers listed in `state.md`.
- Every ticket is a vertical slice, not a horizontal slice. Do not put frontend and backend in the same ticket.
- When implementing frontend, use the reference images and the design spec (`spec/06-ui-design.md`).
- Leave a handoff in `state.md` for the next agent: what landed, what remains, and whether review still needs to run.

## Review

After a ticket is implemented, a fresh, unbiased agent should add challenging tests, check acceptance criteria and design principles, and run the full test suite.

## Ticket backend

Read `.agentic/config.md` if it exists (`tickets: local | linear | github`). Details are in `ticket-backends.md`, bundled in the `assets/` folder of each agentic-engineering skill. When tickets are local, `state.md` is the source of truth. When they live in Linear or GitHub, `state.md` is only an index.

On an existing project, `/adopt-project` may append a marked `agentic-engineering` block to this file. Replace only the text between those markers when refreshing.
