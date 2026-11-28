---
name: ticket-sync
description: "Migrate tickets between the local .agentic/state.md ledger and Linear or GitHub Issues, or switch the ticket backend in .agentic/config.md. Use when the user wants to move existing tickets into Linear or GitHub, pull tracker issues back into the ledger, or change the backend among local, linear, and github."
---

# Ticket sync

Move tickets between backends, or change which backend this repo uses. Read this skill's bundled `assets/ticket-backends.md` and `assets/layout.md` first, then `.agentic/config.md` if it exists.

Do not create a second live copy of the same work and leave both as source of truth. After a migration, one backend is authoritative; the active `.agentic/` `state.md` is either the ledger (`local`) or a thin index (`linear` / `github`).

If you detect a legacy root `state.md` (or only a phase ledger under `development-tracker/`), offer the non-destructive migration into `.agentic/` from `layout.md` before syncing.

## Procedure

1. Read `.agentic/config.md` (or treat the current backend as `local` if the file is missing). Inventory tickets already in `.agentic/state.md` (and the **Active phase** ledger if it is a `phases/…` path) and, if reachable, in Linear or GitHub.
2. Ask once where tickets should live after this run: `local`, `linear`, or `github`. Recommend an answer (keep the current backend if they only wanted a sync; otherwise the backend they named). Confirm Linear team/project/labels/status names, or the GitHub repo, before writing.
3. Show a short plan: how many tickets will be created, updated, or skipped (already linked). Wait for approval.
4. Migrate, then update `.agentic/config.md` and the active `state.md`. Do not overwrite unrelated config keys or wipe **Done (existing)** / **Baseline review** / **Phases**.

### local → linear

If the Linear MCP is not connected, stop and say so. Do not invent issue IDs.

Create one Linear issue per active-ledger ticket that does not already have a tracker ID, in blocker-first order, with description, acceptance criteria, blockers as relations (or a "Blocked by" section), spec files to read, and configured labels and team. Write the Linear IDs into the `state.md` index. Set `tickets: linear`. Leave the local ticket bodies only until the index is complete; afterwards treat Linear as the source of truth for the body, and keep the local body only as a stale copy if the user wants a backup (mark it clearly as a backup, or drop it).

Skip tickets that already list a Linear ID unless the user asked to update them.

### linear → local

Read each indexed Linear issue (and any the user named). Merge title, status, blockers, acceptance criteria, and specs to read into full `state.md` ticket sections under `.agentic/`. Set `tickets: local`. Do not delete the Linear issues unless the user explicitly asks.

### local ↔ github

Same shape, using `gh`. `local → github` requires `gh` auth. `github → local` uses `gh issue view`. Do not delete GitHub issues unless the user asks.

### linear ↔ github

Only if the user asked for this path. Copy through a local index (create the destination issues, write both IDs into `state.md` during the move, then drop the source as authority). Do not try to keep Linear and GitHub both authoritative.

## Idempotency

If a ticket already has a destination ID, do not create a duplicate. Refresh the index status from the tracker instead. Safe to rerun.

## Afterward

Tell the user the new backend, how many tickets were created or updated, any that failed (and that you degraded or stopped), that `.agentic/` should stay committed, and that later `create-plan` / `implement` / `review-code` runs will follow `.agentic/config.md`.
