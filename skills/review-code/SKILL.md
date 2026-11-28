---
name: review-code
description: Spawn fresh, unbiased sub-agents to write challenging tests, check acceptance criteria and design principles, and run the full test suite after an implementation ticket. Use after a ticket is implemented, when the user asks for review or verification, or when state.md shows work that has not been reviewed yet.
---

# Review code

Review with a fresh, unbiased agent — not the same one that just wrote the code. The source video's test step is part of the core loop: research, implement, and test.

## Existing projects and ticket backends

- If `state.md` is missing and the repo already has code, suggest `/adopt-project`. Still run the existing test suite if the user asked for a review or a baseline.
- Use the repo's own test runner and test style (from `AGENTS.md`, `package.json`, or CI). Do not add a new framework just because a template mentions one.
- **Baseline review:** if `state.md` has a **Baseline review** section that is `not run`, run the existing suite first, record pass/fail and the command you used, and do not treat that as a completed implementation ticket.
- Read `.agentic/config.md` and this skill's bundled `assets/ticket-backends.md`.
  - `local`: write the review outcome into `state.md`.
  - `linear` or `github`: comment the result on the issue; on a full pass move or close it to done; on a failure move it back to todo (or leave it open) and say what failed. Refresh the `state.md` index. If the MCP or `gh` is unavailable, record the review locally and say so.


## Prompt

This is the review half of the on-screen implementation prompt from the source video (the video pasted the full prompt into `state.md`):

> after implementation, spawn fresh, unbiased sub agents to create comprehensive test cases to challenge the development, test whether the acceptance criteria is met, check if design principles are followed correctly, and run the full test suite.

## Procedure

1. Read `state.md` and the ticket that was just implemented, including its acceptance criteria and the spec files it named. For frontend work, also read the design spec and look at the reference images.
2. Spawn fresh, unbiased sub-agents. Do not reuse the implementing agent's narrative as if it were evidence that the ticket passed.
3. Have those sub-agents:
   - Create comprehensive test cases that **challenge** the development, not only tests that repeat the happy path.
   - Check whether the ticket's acceptance criteria are met.
   - Check whether design principles and the design spec were followed (especially on frontend tickets).
   - Run the full test suite, including tests you just added.
4. Report what passed, what failed, and what is still unverified. Do not claim the suite is green unless you actually ran it.
5. Update `state.md`: review outcome, failing checks, and whether the ticket is actually done or needs another implement pass.

If the project has no test runner yet, say so, add the challenging tests you can, and record the gap in the ledger instead of inventing a pass.
