---
name: review-code
description: Spawn fresh, unbiased sub-agents to write challenging tests, check acceptance criteria and design principles, and run the full test suite after an implementation ticket. Use after a ticket is implemented, when the user asks for review or verification, or when .agentic/state.md shows work that has not been reviewed yet.
---

# Review code

Review with a fresh, unbiased agent — not the same one that just wrote the code. The source video's test step is part of the core loop: research, implement, and test.

Layout: `.agentic/` (`assets/layout.md`).

## Existing projects, phases, and ticket backends

- If `.agentic/state.md` is missing and the repo already has code, suggest `/adopt-project`. Still run the existing test suite if the user asked for a review or a baseline.
- Resolve **Active phase** from `.agentic/state.md` (`assets/phases.md`). Review the ticket in that phase's ledger; do not rewrite earlier phases.
- Use the repo's own format, lint, and test commands (from `AGENTS.md`, `package.json`, Makefile, or CI). Do not add a new framework just because a template mentions one. Prefer treating lint warnings as errors when the repo already does (for example `eslint --max-warnings 0` or `-Werror`).
- **Baseline review:** if `.agentic/state.md` has a **Baseline review** section that is `not run`, run the existing suite first, record pass/fail and the command you used, and do not treat that as a completed implementation ticket.
- Read `.agentic/config.md` and this skill's bundled `assets/ticket-backends.md`.
  - `local`: write the review outcome into the **active** `state.md`.
  - `linear` or `github`: comment the result on the issue; on a full pass move or close it to done; on a failure move it back to todo (or leave it open) and say what failed. Refresh the active `state.md` index. If the MCP or `gh` is unavailable, record the review locally and say so.


## Prompt

This is the review half of the on-screen implementation prompt from the source video (the video pasted the full prompt into `state.md`):

> after implementation, spawn fresh, unbiased sub agents to create comprehensive test cases to challenge the development, test whether the acceptance criteria is met, check if design principles are followed correctly, and run the full test suite.

## Procedure

1. Read `.agentic/state.md`, resolve **Active phase**, then read that phase's `state.md` and the ticket that was just implemented, including its acceptance criteria and the spec files it named. For frontend work, also read `.agentic/spec/06-ui-design.md` (unless named otherwise) and look at the reference images. For bug tickets, re-read Observed / Expected / Evidence.
2. Spawn fresh, unbiased sub-agents. Do not reuse the implementing agent's narrative as if it were evidence that the ticket passed.
3. Have those sub-agents:
   - Create comprehensive test cases that **challenge** the development, not only tests that repeat the happy path.
   - For bug / `fix-issues` tickets, add **regression tests** that fail on the old behavior and pass after the fix.
   - Check whether the ticket's acceptance criteria are met.
   - Check whether design principles and the design spec were followed (especially on frontend tickets).
   - Run **final checks** using the repo's own commands when they exist: format check, lint (warnings as errors if that is the project norm), and the **full** test suite including tests you just added. Record each command and result in the ledger.
4. **Fix vs report.** The reviewer may fix **clear, small bugs within the ticket's scope** that its new tests expose. After each such fix, re-run the full suite, and record the fix in the active ledger. Anything larger, unclear, or out of scope: do **not** fix it silently — file a new ticket/issue via the configured backend (`local` / `linear` / `github`), or a phase via `/fix-issues` when that fits.
5. Report what passed, what failed, what you fixed, and what is still unverified. Do not claim format/lint/suite are green unless you actually ran them.
6. Update the **active** `state.md`: review outcome, fixes made during review, failing checks, final-check results, and whether the ticket is actually done or needs another implement pass.

If the project has no test runner yet, say so, add the challenging tests you can, and record the gap in the ledger instead of inventing a pass.
