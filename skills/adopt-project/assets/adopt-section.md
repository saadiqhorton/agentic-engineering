<!-- agentic-engineering:start -->
## Agentic engineering (adopted)

This block is maintained by the `adopt-project` skill. Replace only the text between the `agentic-engineering` markers when refreshing. Do not copy this block a second time.

### Existing guidance

- Other agent files or rules already in this repo (keep reading them):
- Specs: `spec/` (observed vs intended; do not treat them as a greenfield brief)
- Ledger: `state.md` — read this first before implementing. Honor **Done (existing)** and **Baseline review**.

### Observed conventions

Fill from the repo; delete a line if it does not apply.

- Stack:
- Test:
- Lint:
- Build:
- Run / dev:
- Package manager:
- Style: follow the existing code and docs in this repo, not the bundled templates.

### Ticket backend

- See `.agentic/config.md` (`tickets: local | linear | github`). When not `local`, `state.md` is a thin index of tracker IDs.

### Workflow

Research, implement, and test. For remaining work: `/create-plan` only if the ticket list in `state.md` needs a revision, `/implement` for the next unblocked ticket, `/review-code` after each ticket and for the baseline test run. Do not start new tickets until the baseline review is recorded, unless the user explicitly overrides that. Observed bugs after a ship go through `/fix-issues` (new `development-tracker/NN - …/` phase); do not overwrite the adoption baseline.
<!-- agentic-engineering:end -->
