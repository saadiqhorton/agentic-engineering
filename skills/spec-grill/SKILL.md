---
name: spec-grill
description: Interview the user with clarifying questions, recommend an answer to each one, and write concise spec files under .agentic/spec/ plus a root AGENTS.md for the app they want to build. Use when starting a greenfield project or a large feature, when requirements are still vague, or when the user asks to define constraints, grill them on the product, or create the spec tree.
---

# Spec grill

Run the research phase: turn a rough product idea into clean, concise spec files an implementing agent can follow. Mistakes in the specs get passed down the line, so be precise and make the user read what you write.

Before starting, follow the shared setup in `assets/layout.md` and the ticket backend in `.agentic/config.md` (`assets/ticket-backends.md`).

For brownfield interviews that the user still wants after considering adoption, ask only about gaps and intent. Merge updates into existing specs without overwriting consumer content or changing requirement labels.

If `.agentic/config.md` is missing, run **Choose the ticket backend** in `assets/ticket-backends.md` exactly once.

## Starting prompt

> This is the app I want to make using an AI agent. Help me define its constraints and requirements precisely by asking me questions and grilling me. Also recommend an answer to each question. Your goal is to create clean concise spec files required by the AI agent to create the app inside this directory.

Use any brief the user already gave you. If there is no brief, start the first round with what you can learn from the repo.

## Interview

1. Look up facts before asking questions in each round. Check the brief, existing specs, manifests, code, docs, and `AGENTS.md`. If you can browse, check public docs for library or API capabilities, versions, limits, and platform constraints. State what you found and cite the sources. If you cannot verify a fact, say so and offer a recommendation for the user to confirm.
2. Ask a handful of numbered questions per round, only about decisions, preferences, priorities, or intent. Ask only when the prerequisites are settled. Name the earlier answer a question builds on when the link is unclear.
3. Start with the product's job, users, core use cases, scope, out-of-scope work, and platforms. Cover data, integrations, stack, and architecture once their prerequisites are settled. Then cover remaining UX details, success measures, and edge cases.
4. Recommend an answer for every question. Wait for the user's answers before the next round. Treat a recommendation as approved only when the user accepts it. Point out conflicts with earlier answers and resolve them before writing files.
5. In the last round, propose observable checks tied to use cases or requirements. Give a command and expected output, or user steps and what they see. Get the user's agreement on each check. Stop when no open questions remain.

## What to write

Start from the templates in this skill's bundled `assets/` (`assets/AGENTS.md` and `assets/spec/`). Spec filenames follow `assets/layout.md`.

**Always create or update these four specs** (every project), plus root `AGENTS.md` if missing:

```text
.agentic/spec/00-overview.md
.agentic/spec/06-ui-design.md
.agentic/spec/07-architecture.md
.agentic/spec/08-milestones.md
AGENTS.md                         # repo root
```

**Extra specs** only when the interview produced work those four files do not cover. Write `.agentic/spec/NN-kebab-slug.md` with a matching H1, both taken from that work. Use the lowest unused `NN` that is not `00`, `06`, `07`, or `08`. Copy section structure from `assets/spec/extra.md`.

- Keep each file concise and complete enough that a later agent can implement from it.
- In `00-overview.md`, point at the always-present specs and at each extra spec you actually wrote. Do not list files this project does not have.
- If an existing spec's filename or H1 does not describe its body, **rename** it using the steps in `assets/layout.md`. Update the ledger, plan, `AGENTS.md`, and cross-links. Name the file for the work; do not leave a misleading path in place.
- `06-ui-design.md` can stay a short placeholder if design work will be done with the `design-principles` skill (reference images). Do not invent a visual language here just to fill the file.
- `AGENTS.md` is project-level guidance at the **repo root**. Point it at `.agentic/` (ledger, specs, Active phase). Use the template when the file is absent. Merge only user-approved additions into existing guidance.
- Give agents concrete use cases alongside the feature list.
- Record the agreed checks under **How we'll test this** in the overview and relevant extra specs. Use the file's requirement labels, such as **Must** or **Proposed**. Preserve existing labels.

## After writing

Tell the user to read every spec file before implementation, and to **commit `.agentic/`**. Then suggest `design-principles` if UI matters and they have (or can gather) reference images, then `create-plan` to make the implementation plan and `.agentic/state.md` ledger.
