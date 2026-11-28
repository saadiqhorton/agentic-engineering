# Phases (`development-tracker/`)

How this package lays out multi-pass work. Matches the source video's post-launch fix run: after the first build, observed bugs were fixed by running the same workflow again in a **new numbered folder**, leaving the earlier phase's files untouched.

## Layout

| Location | Role |
| --- | --- |
| Repo root `spec/`, `state.md` | Initial phase (project creation / adoption). Keep using this for greenfield `spec-grill` / `create-plan` and for `adopt-project`. |
| `development-tracker/NN - Short name/` | Later phases (post-launch fixes, major follow-ups). Each folder has its own `spec/` (scoped delta), `state.md` (this phase's tickets), and optional `implementation-plan.md`. |

- `NN` is a zero-padded number (`01`, `02`, …). Sort by that number.
- Short name is a few words (for example `Post-launch fixes`).
- **Never edit or overwrite an earlier phase's files** when starting a new phase. Point implementers at the new folder instead.
- Root `state.md` keeps a **Phases** index and an **Active phase** path so `implement` and `review-code` know which ledger to read.

## Resolving the active ledger

1. Read root `state.md` (create it only if a skill needs it and it is missing).
2. If **Active phase** is set to a path under `development-tracker/`, use that folder's `state.md` and `spec/`.
3. If **Active phase** is `.` or unset, use the root `state.md` and `spec/`.
4. Paths in tickets (specs to read) are relative to the **phase folder** for phase work, or to the repo root for the initial phase.

## Starting a new phase

Prefer `/fix-issues` for bug/regression passes. It picks the next `NN`, creates the folder, writes a scoped spec delta and tickets, sets **Active phase**, and leaves the previous phase alone. Then run `/implement` and `/review-code` in fresh sessions against that phase's `state.md`.
