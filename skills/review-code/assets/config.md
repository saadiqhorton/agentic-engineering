---
tickets: local
linear:
  team: ""
  project: ""
  labels: []
  status:
    todo: Todo
    in_progress: In Progress
    done: Done
github:
  repo: ""
  labels: []
---

# Ticket backend

This is the source of truth for where tickets live in this repo. `spec-grill` or `adopt-project` should set it once after asking you. Use `ticket-sync` to change backends later.

Valid `tickets` values:

- `local` — Manware's `state.md` ledger is the source of truth (default).
- `linear` — tickets live in Linear; `state.md` is a thin index of issue IDs. Requires the Linear MCP to be connected, or skills degrade to `local` and say so.
- `github` — tickets live in GitHub Issues; `state.md` is a thin index of issue numbers. Requires the `gh` CLI to be authenticated, or skills degrade to `local` and say so.

Fill `linear.team` (required for create), and optionally `linear.project`, `linear.labels`, and `linear.status` names as they appear in the workspace. Fill `github.repo` as `owner/repo` if it is not the `origin` remote.

Do not use two backends at once. Pick one.
