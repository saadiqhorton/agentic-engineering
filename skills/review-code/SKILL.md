---
name: review-code
description: Spawn fresh, unbiased sub-agents to write challenging tests, check acceptance criteria and design principles, and run the full test suite after an implementation ticket. Use after a ticket is implemented, when the user asks for review or verification, or when .agentic/state.md shows work that has not been reviewed yet.
---

# Review code

Review with a fresh, unbiased agent, not the one that just wrote the code. Testing is part of the core loop: research, implement, test.

Before starting, follow the shared setup in `assets/layout.md` and the ticket backend in `.agentic/config.md` (`assets/ticket-backends.md`).

**Baseline review:** if `.agentic/state.md` has a **Baseline review** section that is `not run`, run the existing suite first, record pass/fail and the command you used, and do not treat that as a completed implementation ticket. If the user asks for a review or baseline without a ledger, still run the existing suite.

## Procedure

1. Read the implemented ticket in the active phase through the configured backend, including its acceptance criteria and the spec files it named. For frontend work, also read `.agentic/spec/06-ui-design.md` (unless named otherwise) and look at the reference images. For bug tickets, re-read Observed / Expected / Evidence.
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
