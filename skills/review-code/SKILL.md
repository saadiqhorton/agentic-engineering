---
name: review-code
description: Spawn fresh, unbiased sub-agents to write challenging tests, check acceptance criteria and design principles, and run the full test suite after an implementation ticket. Use after a ticket is implemented, when the user asks for review or verification, or when .agentic/state.md shows work that has not been reviewed yet.
---

# Review code

Review with a fresh, unbiased agent, not the one that just wrote the code. Testing is part of the core loop: research, implement, test.

Before starting, follow the shared setup in `assets/layout.md` and the ticket backend in `.agentic/config.md` (`assets/ticket-backends.md`).

## Procedure

1. Select the first ticket with status `implemented, awaiting review` in active ledger order. Use tracker status when configured. If the user names a ticket, select it if it has that status. If none qualifies, say so and stop. If **Baseline review** in the primary ledger is `not run`, run the existing suite instead and record the exact command and result there. Also run the suite when the user explicitly asks for a baseline without a ledger. A baseline run does not close a ticket.
2. Read the ticket, its acceptance criteria, its listed specs, and the applicable `AGENTS.md` rules. For bug tickets, read Observed / Expected / Evidence.
3. For a frontend ticket, or any ticket with criteria about what a user sees or does in the UI, read `.agentic/spec/06-ui-design.md` or the named design spec and check the reference images. Start the app with the repo's dev or run command. Use the changed flow by hand in a browser or with the available computer or browser tool **before running automated tests**. Record the command, steps, observed result, and screenshot path if captured. If you cannot start the app or use the flow, give the reason, set the ticket to `unverified`, report the available evidence, and stop.
4. Use fresh sub-agents to check criteria, each relevant **How we'll test this** point, and design requirements against evidence. They may add tests that challenge the implementation, including regression tests for bug tickets. Run the repo's format check, lint, type check, and full test suite, including the new tests. Use check-only commands for format and lint. Record exact commands and results, and say which checks the repo lacks. Review only reports failures. Keep product code unchanged and route fixes to `/implement`.
5. Set the status and route findings through the configured backend.
   - If review passes, set the ticket to `done`. A UI ticket requires a passing hands-on check.
   - For one bug or failed criterion, create an unblocked fix ticket in the active phase with Observed / Expected / Evidence and a regression test criterion. Link it from the reviewed ticket and set the reviewed ticket to `changes requested`. The next `/implement` picks up the fix ticket.
   - For several bugs or failed criteria, list them with evidence, recommend `/fix-issues`, and set the ticket to `changes requested`. Report other check failures too and set `changes requested` when they prevent a pass.
   - If missing evidence prevents a verdict, set the ticket to `unverified` and give the reason.

## Review report

Write the same report in the active ledger (under the reviewed ticket) and to the user. Use exactly two headings, `Standards` then `Spec`, even when a section is short, and end with a one-line verdict of `done`, `changes requested`, or `unverified`. Do not fold the two sections into one list.

### Standards

Record format, lint, type check, and test results with exact commands. Report whether the change follows repo style and `AGENTS.md` rules. Note checks that were absent or could not run.

### Spec

Report pass, fail, or unverified for each acceptance criterion and each relevant **How we'll test this** point. Give evidence or the reason a check was unverified. For UI work, include design spec adherence and hands-on observations. Link follow-up tickets when filed.
