<!-- agentic-engineering:start -->
## Agentic engineering (adopted)

This block is maintained by the `adopt-project` skill. Replace only the text between the `agentic-engineering` markers when refreshing. Do not copy this block a second time.

### Existing guidance

- Other agent files or rules already in this repo (keep reading them):
- Specs: `.agentic/spec/` (observed vs intended; do not treat them as a greenfield brief)
- Ledger: `.agentic/state.md` — read this first before implementing. Honor **Done (existing)**, **Baseline review**, and **Active phase**.
- Layout: all plugin state is under `.agentic/` (commit it). See skill asset `layout.md`.

### Observed conventions

Fill from the repo; delete a line if it does not apply.

- Stack:
- Test:
- Lint:
- Format:
- Build:
- Run / dev:
- Package manager:
- Style: follow the existing code and docs in this repo, not the bundled templates.

### Ticket backend

- See `.agentic/config.md` (`tickets: local | linear | github`). When not `local`, `.agentic/state.md` (or the active phase ledger) is a thin index of tracker IDs.

### Workflow

Research, implement, and test. For remaining work: `/create-plan` only if the ticket list needs a revision, `/implement` for the next unblocked ticket, `/review-code` after each ticket and for the baseline test run. Do not start new tickets until the baseline review is recorded, unless the user explicitly overrides that. Observed bugs after a ship go through `/fix-issues` (`.agentic/phases/NN-short-name/`); do not overwrite the adoption baseline.
<!-- agentic-engineering:end -->
