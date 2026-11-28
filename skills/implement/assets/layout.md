# Project layout (`.agentic/`)

Everything this plugin keeps for a project lives under **`.agentic/`**, except `AGENTS.md` at the **repo root** (harnesses read it there). **Commit `.agentic/`** so the team shares specs, the ledger, phases, and ticket-backend config. Do not add `.agentic/` to `.gitignore`.

## Tree

```text
AGENTS.md                          # repo root — points agents at .agentic/
.agentic/
  config.md                        # ticket backend: local | linear | github
  state.md                         # primary ledger + Phases index + Active phase
  spec/                            # initial-phase product specs
    00-overview.md
    …
    06-ui-design.md
    …
  implementation-plan.md           # optional; initial create-plan output
  phases/
    NN-short-name/                 # filesystem-friendly: digits, hyphen, [a-z0-9-] only
      spec/                        # scoped delta for this phase
        00-issues.md
      state.md                     # this phase's tickets (or thin tracker index)
      implementation-plan.md       # optional short plan for the phase
```

## Paths skills use

| Concern | Path |
| --- | --- |
| Ticket backend config | `.agentic/config.md` |
| Primary ledger / phase index | `.agentic/state.md` |
| Initial specs | `.agentic/spec/` |
| Design language | `.agentic/spec/06-ui-design.md` |
| Later phases | `.agentic/phases/NN-short-name/` |
| Root agent guidance | `AGENTS.md` (repo root) |

## Active phase

`.agentic/state.md` holds **Phases** and **Active phase**:

- **Active phase:** `.` → use `.agentic/state.md` and `.agentic/spec/`.
- **Active phase:** `phases/02-post-launch-fixes` → path is relative to `.agentic/`; use that folder's `state.md` and `spec/`.

`implement` and `review-code` always read `.agentic/state.md` first, then the active phase ledger. Never edit an earlier phase's files when starting a new one. Phase folder names: `NN` zero-padded, then a short kebab-case slug (no spaces), for example `02-post-launch-fixes`.

## Migration from older layouts

If the repo still has any of:

- repo-root `spec/` and/or `state.md`
- `development-tracker/` (or `development tracker/`) phase folders

**Offer** a non-destructive migration into `.agentic/`:

1. Create `.agentic/` if missing. Do not delete or overwrite existing `.agentic/` files without asking.
2. Copy (do not move/delete) root `spec/` → `.agentic/spec/`, root `state.md` → `.agentic/state.md`, root `implementation-plan.md` → `.agentic/implementation-plan.md` when those targets are absent. If a target already exists, skip that item and say so.
3. For each `development-tracker/NN - Name/` (or similar), copy into `.agentic/phases/NN-kebab-name/` when that destination is absent. Translate spaces to hyphens; lowercase the slug.
4. Update `.agentic/state.md` **Phases** / **Active phase** to the new paths. Update root `AGENTS.md` to point at `.agentic/`.
5. Leave the old files in place until the user confirms they can remove them. Never silently delete.

Prefer running this from `/adopt-project` when adopting, or when any skill detects the old layout at start.
