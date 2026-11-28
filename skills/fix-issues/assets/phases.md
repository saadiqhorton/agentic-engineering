# Phases

Post-launch and follow-up work uses numbered folders under **`.agentic/phases/`**. Full tree and migration rules: `layout.md` (same `assets/` folder).

## Rules

- Initial work: `.agentic/spec/` + `.agentic/state.md` (**Active phase:** `.`).
- Later passes: `.agentic/phases/NN-short-name/` with its own `spec/`, `state.md`, optional `implementation-plan.md`.
- Folder names are filesystem-friendly: `02-post-launch-fixes` (no spaces).
- Leave earlier phases untouched. Set **Active phase** in `.agentic/state.md` to the new relative path (for example `phases/02-post-launch-fixes`).
- Prefer `/fix-issues` to create the next phase. Then `/implement` and `/review-code` against that phase's ledger.
- Commit all of `.agentic/` with the project.
