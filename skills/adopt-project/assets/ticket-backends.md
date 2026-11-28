# Ticket backends

Shared rules for `create-plan`, `implement`, `review-code`, `adopt-project`, `spec-grill`, `fix-issues`, and `ticket-sync`. Read `.agentic/config.md` before creating or moving tickets. If that file is missing, treat the backend as `local` and, on a first-time setup, ask the user once (recommended answer: `local` unless they already use Linear or GitHub Issues for this repo). Then write `.agentic/config.md` from this skill's bundled `assets/config.md`. Do not overwrite an existing config without asking. Commit `.agentic/` with the project (see `layout.md`).

Phase folders under `.agentic/phases/` use the **same** `.agentic/config.md`. Their `state.md` is either the full local ledger for that phase or a thin index of tracker IDs, same rules as the primary `.agentic/state.md`.

## What we borrow from Matt Pocock's skills

Source: [mattpocock/skills](https://github.com/mattpocock/skills), especially `setup-matt-pocock-skills` and `to-tickets` (the successor to `to-issues` / `prd-to-issues`). Docs: [setup](https://github.com/mattpocock/skills/blob/main/docs/engineering/setup-matt-pocock-skills.md), [to-tickets](https://github.com/mattpocock/skills/blob/main/docs/engineering/to-tickets.md).

Borrowed:

- Ask once, during setup, where tickets live. Write a repo-local config file that later skills only read. His file is `docs/agents/issue-tracker.md`. Ours is `.agentic/config.md`.
- Local markdown is a first-class option, not a failure mode.
- The tickets are the same artifact on every backend. The backend only changes how blocking edges are stored (text in the ledger vs native blocker relations).
- Publish in dependency order (blockers first) so real IDs exist before you link them.
- Work the **frontier**: the next ticket whose blockers are done.
- Pick one backend. Do not also keep a second live tracker in sync unless the user is deliberately migrating with `ticket-sync`.
- Lead the setup question with a recommended answer.

Not borrowed: his "tracer bullet" that cuts frontend and backend in one ticket. This package follows the source video: do not put frontend and backend in the same ticket.

## `local`

Keep Manware's ledger flow under `.agentic/`. Ticket bodies, blockers, specs to read, and acceptance criteria live in the **active** phase's `state.md` (`.agentic/state.md` when Active phase is `.`). Status changes happen only there.

## `linear`

Use the Linear MCP (official server: `https://mcp.linear.app/mcp`, docs: [linear.app/docs/mcp](https://linear.app/docs/mcp)). Official docs describe tools for finding, creating, and updating issues and comments, but they do not publish a stable tool-name list.

**Do not hardcode a single tool name as the only valid one.** At the start of a Linear action, list the tools the connected Linear MCP actually exposes, and use those. As a hint only: in [linear/linear#1049](https://github.com/linear/linear/issues/1049) a Linear maintainer confirmed (Feb 2026) that `update_issue` was renamed to `save_issue`, and a community commenter reports that `save_issue` now also covers creating (omit `id` to create, pass `id` to update). If `save_issue` is present, use it; if the session still exposes separate create/update tools, use those. For comments, use the MCP's comment tool. For reads, use the MCP's list/get issue tools.

Required fields when creating an issue: title, description (including acceptance criteria and spec files to read), blockers as relations when the tool supports `blockedBy` / blocked-by relations (otherwise write a "Blocked by" section in the description), labels from `.agentic/config.md`, and the configured team (and project if set). Map status through `linear.status` in the config (`todo`, `in_progress`, `done`).

- **create-plan:** after the user approves the breakdown, create one Linear issue per ticket in blocker-first order. Write a thin `state.md` index (local ID, Linear ID such as `ENG-123`, title, status, blockers). The Linear issue is the source of truth for the body.
- **implement:** read the index and the Linear issue. Take the next unblocked issue, set its status to `linear.status.in_progress`, and attach the branch or PR as a link on the issue when the tool allows it.
- **review-code:** comment the review result on the issue. On a full pass, set status to `linear.status.done`. On a failure, set it back to `linear.status.todo` (or leave it in progress if the user wants to keep the branch). Update the `state.md` index to match.
- **Degrade:** if the Linear MCP is not connected, not authorized, or the write fails, say so, switch this run to `local`, and keep working in `state.md`. Do not silently pretend the Linear write succeeded. Leave `.agentic/config.md` as `linear` unless the user asks to change it; the next run should try the MCP again.

## `github`

Use the official GitHub CLI (`gh`), same as Pocock's GitHub template. Confirm `gh auth status` and the repo (`github.repo` or `origin`).

- **create-plan:** `gh issue create` in blocker-first order. Body includes what to build, acceptance criteria, specs to read, and "Blocked by #N". Use native blocked-by or sub-issue relations when `gh` and the repo support them; otherwise the body is enough. Apply configured labels. Write a thin `state.md` index of issue numbers.
- **implement:** take the next unblocked open issue, comment that work started and include the branch name, and open or link a PR with the issue reference when a PR exists.
- **review-code:** comment the result. On a full pass, close the issue (or leave it for the merge if the user prefers). On a failure, leave it open and comment what failed. Update the `state.md` index.
- **Degrade:** if `gh` is missing or unauthenticated, say so and use `local` for this run, same rule as Linear.

## Thin `state.md` index (linear / github)

Never delete a useful **Done (existing)** or **Baseline review** section to make room for the index. A typical index table:

```markdown
Ticket backend: linear  (see `.agentic/config.md`)

| ID | Tracker | Title | Status | Blockers |
| --- | --- | --- | --- | --- |
| T00 | ENG-123 | Scaffolding and project structure | Todo | — |
```

Refresh the Status column after implement and review so a later session can find the frontier without listing the whole tracker, but believe the tracker if the two disagree and then fix the index.
