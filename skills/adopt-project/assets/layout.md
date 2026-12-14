# Project layout (`.agentic/`)

Everything this plugin keeps for a project lives under **`.agentic/`**, except `AGENTS.md` at the **repo root** (harnesses read it there). **Commit `.agentic/`** so the team shares specs, the ledger, phases, and ticket-backend config. Do not add `.agentic/` to `.gitignore`.

## Tree

```text
AGENTS.md                          # repo root — points agents at .agentic/
.agentic/
  config.md                        # ticket backend: local | linear | github
  state.md                         # primary ledger + Phases index + Active phase
  spec/                            # initial-phase product specs
    00-overview.md                 # always
    01-<kebab-slug>.md             # extra; only if that work exists
    06-ui-design.md                # always
    07-architecture.md             # always
    08-milestones.md               # always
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

## Spec filenames

Specs under `.agentic/spec/` (and a phase `spec/`) use `NN-kebab-slug.md`. The slug and the H1 title name **this project's** work in that file.

**Always present** (every project, these four names):

| File | Role |
| --- | --- |
| `00-overview.md` | Product, use cases, constraints |
| `06-ui-design.md` | Design language (`design-principles` writes here) |
| `07-architecture.md` | Architecture |
| `08-milestones.md` | Milestones |

`06-ui-design.md` may stay a short placeholder until there are reference images or an existing UI.

**Extra specs** are generated only when this project actually has that work. Write `.agentic/spec/NN-kebab-slug.md` with a matching H1, both taken from the work. Use the lowest unused `NN` that is not `00`, `06`, `07`, or `08` (so extras are typically `01`–`05`, then `09`…). Copy section structure from `assets/spec/extra.md`. Do not invent a file to fill a slot.

If a spec's filename or H1 does not describe its body, **rename** it using the steps below. Name the file for the work.

### Rename a misleading spec

For example, rename `02-notifications.md` if the body describes account settings.

A rename is path, H1, and references only. Do not silently delete or overwrite user content. Do not rewrite product requirements.

1. Propose `NN-kebab-slug.md` from the actual work (keep the number unless the user asked to reorder). Tell the user the old path and the new path. Wait for approval before renaming.
2. Search the repo for the old filename (at least `.agentic/`, root `AGENTS.md`, and `README.md`). Note every hit so step 5 can update them.
3. If the destination already exists with **different** content, stop and ask which file wins. Do not overwrite.
4. If the destination is absent, write the body there (`git mv` when this is a git repo; otherwise copy). Set the H1 to the new name. Remove any sentence that the old filename is kept. Leave requirement labels (Must / Decided / Proposed, Observed / Intended, and any others already in the file) and the rest of the body unchanged.
5. Update every in-repo reference found in step 2: `.agentic/state.md`, active phase `state.md`, `.agentic/implementation-plan.md` and phase plans, root `AGENTS.md`, pointers in other spec files (especially `00-overview.md`), ticket "specs to read" fields, and README if it named the old path. Do not edit Linear or GitHub issue bodies unless the user asked.
6. After the new file exists and references point at it, remove the old path. That is the rest of the rename, not a silent delete of user work.

Do not delete or overwrite unrelated project files.

## Shared setup for every skill

- If an existing repo has substantial code and lacks `.agentic/state.md`, suggest `/adopt-project` before starting the ledger workflow, unless you are already adopting it. Continue with requested one-off work or an explicit greenfield plan when applicable.
- Offer the migration below when you find legacy paths. If the user declines, put new files under `.agentic/` and note that both layouts may coexist.
- Follow the repo's existing style and commands for formatting, linting, testing, building, and running. Check agent guidance, config, manifests, and CI for those conventions. Use bundled templates as fallbacks for missing files.
- Preserve existing Must / Decided / Proposed and Observed / Intended labels. Ask before deleting or overwriting consumer content.
- Resolve the **Active phase** before working with specs or tickets. Follow `.agentic/config.md` and `ticket-backends.md` for ticket work.

## Active phase

`.agentic/state.md` holds **Phases** and **Active phase**:

- **Active phase:** `.` → use `.agentic/state.md` and `.agentic/spec/`.
- **Active phase:** `phases/02-post-launch-fixes` → path is relative to `.agentic/`; use that folder's `state.md` and `spec/`.

If `.agentic/state.md` exists, read it first, then read the active phase ledger. Never edit an earlier phase's files when starting a new one. Phase folder names: `NN` zero-padded, then a short kebab-case slug (no spaces), for example `02-post-launch-fixes`.

## Migration from older layouts

If the repo still has any of:

- repo-root `spec/`, `state.md`, or `implementation-plan.md`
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
