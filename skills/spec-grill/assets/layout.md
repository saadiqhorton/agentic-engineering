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
2. Merge at **file** granularity (not whole directories). Map root `spec/` → `.agentic/spec/`, root `state.md` → `.agentic/state.md`, root `implementation-plan.md` → `.agentic/implementation-plan.md`. For each legacy file, compare it with the same relative path under `.agentic/`:
   - **Absent** → copy the file (copy, never move).
   - **Present, same content** → list it as skipped; nothing to decide.
   - **Present, different content** → do not overwrite. Report both paths and **ask** which copy wins before touching either one.
   Never skip the rest of a folder just because the folder (or some files in it) already exist — e.g. root `spec/07-architecture.md` must still be considered even when `.agentic/spec/` was created earlier. The same three-way rule applies to the single files `state.md` and `implementation-plan.md`.
3. For each `development-tracker/NN - Name/` (or similar), map into `.agentic/phases/NN-kebab-name/` (spaces → hyphens; lowercase slug). Copy each file the same way: absent → copy; present with the same content → skipped; present with different content → report both paths and ask which wins. Do not skip an entire phase folder because the destination directory exists. After the copy, if the destination has no `state.md` (the legacy folder had no ledger), create one from `assets/phase-state.md` (fill Name / Folder; leave tickets empty or note what still needs inventory). A phase folder without a ledger is not usable by `implement` / `review-code`.
4. Update `.agentic/state.md` **Phases** to list every migrated phase path. Set **Active phase** only to a path that actually has `state.md` (`.`, or a migrated phase after step 3 filled one). Prefer `.` when migrating the primary ledger; if pointing Active at a phase, confirm that folder's `state.md` exists first. Update root `AGENTS.md` to point at `.agentic/`.
5. Leave the old files in place until the user confirms they can remove them. Never silently delete. Tell the user which paths were copied, which were skipped, any `state.md` files created, and any conflicts awaiting a choice.

Prefer running this from `/adopt-project` when adopting, or when any skill detects the old layout at start.
