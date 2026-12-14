# Ticket template

Use one ticket per vertical slice. A fresh agent should be able to implement this ticket from `state.md` plus the spec files listed here.

## ID and title

- ID:
- Title:

## Status

`todo` | `blocked` | `in progress` | `implemented, awaiting review` | `changes requested` | `unverified` | `done`

## Blockers

Tickets that must be completed before this one can start:

-

## Spec files to read before implementing

-

## Layer

Frontend or backend, not both. If this is frontend, the agent must use the reference images and `.agentic/spec/06-ui-design.md` (unless the ticket names another design file).

-

## Scope

One vertical slice (one feature down the stack, not an entire horizontal layer). Small interface, deep enough to be complete.

-

## Bug / regression fields (when this ticket fixes an observed issue)

- Observed:
- Expected:
- Evidence: (exact error text, status code, UI behavior — do not invent)

## Acceptance criteria

- [ ]
- [ ]
- [ ] Regression test covers the failure (required for bug tickets)

## Handoff notes

Fill this when the implementing agent stops, so the next session can continue or review.
