# Ticket backends

Read `.agentic/config.md` before ticket work. Use `local` when the file is missing. The same config applies to all phases.

## Choose the ticket backend

1. If `.agentic/config.md` already exists, use it. Direct later backend changes to `/ticket-sync`. Ask before overwriting an existing config.
2. Ask once where tickets should live. Offer `local`, `linear`, and `github`. Recommend `local` unless the project already uses Linear or GitHub Issues, in which case recommend its existing tracker.
3. For Linear, collect the team, optional project and labels, and status names (default to Todo, In Progress, In Review, and Done). For GitHub, confirm the `owner/repo`. Wait for the user's choice before writing.
4. If the config is still absent, create `.agentic/config.md` from `assets/config.md` with the chosen backend and details. If the chosen tracker is unavailable, explain the fallback below and keep the user's choice in the config.

## Publish and update tickets

Wait for approval of a plan or phase breakdown before publishing. For a single fix ticket from review, use the configured backend and link the fix from the reviewed ticket. Publish in blocker-first order and use the tracker as the source of truth for ticket bodies and status. Keep a thin index of tracker IDs in the active ledger. For local work, keep full ticket bodies, status, and review outcomes in the active ledger.

If the configured tracker is unavailable, unauthorized, or a write fails, report the failure and record unpublished work or review outcomes in the local ledger for this run. Keep the configured backend so the next run can retry. Preserve tracker IDs for successful writes to avoid duplicates. For a backend migration, stop if the tracker needed for the move is unavailable.

## What we borrow from Matt Pocock's skills

Source: [mattpocock/skills](https://github.com/mattpocock/skills), especially `setup-matt-pocock-skills` and `to-tickets` (the successor to `to-issues` / `prd-to-issues`). Docs: [setup](https://github.com/mattpocock/skills/blob/main/docs/engineering/setup-matt-pocock-skills.md), [to-tickets](https://github.com/mattpocock/skills/blob/main/docs/engineering/to-tickets.md).

Borrowed:

- Local markdown is a first-class option, not a failure mode.
- The tickets are the same artifact on every backend. The backend only changes how blocking edges are stored (text in the ledger vs native blocker relations).
- Work the **frontier**: the next ticket whose blockers are done.
- Pick one backend. Do not also keep a second live tracker in sync unless the user is deliberately migrating with `ticket-sync`.

Keep frontend and backend work in separate tickets.

## `local`

Keep Manware's ledger flow under `.agentic/`. Ticket bodies, blockers, specs to read, and acceptance criteria live in the **active** phase's `state.md` (`.agentic/state.md` when Active phase is `.`). Status changes happen only there.

## `linear`

Use the Linear MCP (official server: `https://mcp.linear.app/mcp`, docs: [linear.app/docs/mcp](https://linear.app/docs/mcp)). Official docs describe tools for finding, creating, and updating issues and comments, but they do not publish a stable tool-name list.

**Do not hardcode a single tool name as the only valid one.** At the start of a Linear action, list the tools the connected Linear MCP actually exposes, and use those. As a hint only: in [linear/linear#1049](https://github.com/linear/linear/issues/1049) a Linear maintainer confirmed (Feb 2026) that `update_issue` was renamed to `save_issue`, and a community commenter reports that `save_issue` now also covers creating (omit `id` to create, pass `id` to update). If `save_issue` is present, use it; if the session still exposes separate create/update tools, use those. For comments, use the MCP's comment tool. For reads, use the MCP's list/get issue tools.

Required fields when creating an issue: title, description (including acceptance criteria and spec files to read), blockers as relations when the tool supports `blockedBy` / blocked-by relations (otherwise write a "Blocked by" section in the description), labels from `.agentic/config.md`, and the configured team (and project if set). Map status through `linear.status` in the config (`todo`, `in_progress`, optional `in_review`, and `done`). If `linear.status.in_review` is absent, use `In Review`. If the team has no matching status, report the mapping failure and use the local fallback above.

- **create-plan:** after the user approves the breakdown, create one Linear issue per ticket in blocker-first order. Write a thin `state.md` index (local ID, Linear ID such as `ENG-123`, title, status, blockers). The Linear issue is the source of truth for the body.
- **implement:** read the index and the Linear issue. Take the next unblocked issue, set its status to `linear.status.in_progress`, and attach the branch or PR as a link on the issue when the tool allows it.
- **Handoff and review:** use the table below. Comment with the exact workflow status on each transition and include the review result when available. Read the latest workflow status comment to distinguish outcomes that share a Linear status. If the current Linear status has changed and no longer matches that comment, use the tracker status.

| Workflow status | Linear status |
| --- | --- |
| `implemented, awaiting review` | `linear.status.in_review` |
| `changes requested` | `linear.status.in_progress` |
| `unverified` | `linear.status.in_review` |
| `done` | `linear.status.done` |

## `github`

Use the official GitHub CLI (`gh`), same as Pocock's GitHub template. Confirm `gh auth status` and the repo (`github.repo` or `origin`).

- **create-plan:** `gh issue create` in blocker-first order. Body includes what to build, acceptance criteria, specs to read, and "Blocked by #N". Use native blocked-by or sub-issue relations when `gh` and the repo support them; otherwise the body is enough. Apply configured labels. Write a thin `state.md` index of issue numbers.
- **implement:** take the next unblocked open issue, comment that work started and include the branch name, and open or link a PR with the issue reference when a PR exists.
- **Handoff and review:** create workflow labels if needed and apply the mapping below. Remove stale workflow labels on each transition. Comment with the exact workflow status and include the review result when available. Read the issue's open or closed state and workflow label to determine its status.

| Workflow status | GitHub issue |
| --- | --- |
| `implemented, awaiting review` | Open with `awaiting-review` |
| `changes requested` | Open with `changes-requested` |
| `unverified` | Open with `unverified` |
| `done` | Closed |

## Thin `state.md` index (linear / github)

Never delete a useful **Done (existing)** or **Baseline review** section to make room for the index. A typical index table:

```markdown
Ticket backend: linear  (see `.agentic/config.md`)

| ID | Tracker | Title | Status | Blockers |
| --- | --- | --- | --- | --- |
| T00 | ENG-123 | Scaffolding and project structure | todo | — |
```

Use the exact workflow status in the Status column. Refresh it after implement and review so a later session can find the frontier without listing the whole tracker, but believe the tracker if the two disagree and then fix the index.
