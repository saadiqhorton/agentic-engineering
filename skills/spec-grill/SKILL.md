---
name: spec-grill
description: Interview the user with clarifying questions, recommend an answer to each one, and write concise spec files under .agentic/spec/ plus a root AGENTS.md for the app they want to build. Use when starting a greenfield project or a large feature, when requirements are still vague, or when the user asks to define constraints, grill them on the product, or create the spec tree.
---

# Spec grill

Run the research phase: turn a rough product idea into clean, concise spec files an implementing agent can follow. Mistakes in the specs get passed down the line, so be precise and make the user read what you write.

Plugin layout: write product specs under **`.agentic/spec/`**, keep **`AGENTS.md` at the repo root**, and commit `.agentic/`. See `assets/layout.md`. If you detect a legacy repo-root `spec/` or `state.md`, offer the non-destructive migration in `layout.md` before writing new files.

If this repo already has substantial code, prefer `/adopt-project` instead of writing a speculative greenfield `.agentic/spec/` tree over the existing product. If the user still wants a grill, interview only on intent and gaps, and do not overwrite existing specs.

Ask once, with a recommended answer, where tickets should live: `local` (recommended unless they already use Linear or GitHub Issues for this repo), `linear`, or `github`. Write or update `.agentic/config.md` from this skill's bundled `assets/config.md`. Do not overwrite an existing config without asking. Details: `assets/ticket-backends.md`.


## Prompt to start from

Spoken in the source video (from captions; not verified verbatim on screen):

> This is the app I want to make using an AI agent. Help me define its constraints and requirements precisely by asking me questions and grilling me. Also recommend an answer to each question because we are lazy. Your goal is to create clean concise spec files required by the AI agent to create the app inside this directory.

If the user already pasted a brief, use that as the starting material. If they have not, ask for one: the app's job, features and commands, important use cases, tech stack, and architecture constraints.

## Interview

1. Read any existing brief, `.agentic/spec/` files (or legacy root `spec/`), or `AGENTS.md` in the project first. Do not invent requirements the user did not give or accept.
2. Ask numbered clarifying questions that force precise constraints and requirements. Cover goals, out-of-scope work, success metrics, tech stack, architecture, platforms, data, integrations, UX, and anything still ambiguous.
3. Recommend an answer for every question so the user can accept, edit, or reject it quickly.
4. Wait for their answers. Do not treat your recommended answers as approved until they say so.
5. If a later answer conflicts with an earlier one, point it out and resolve it with them before writing files.

## What to write

Start from the templates in this skill's bundled `assets/` (`assets/AGENTS.md` and `assets/spec/`). Spec filenames follow `assets/layout.md`.

**Always create or update these four specs** (every project), plus root `AGENTS.md` and `.agentic/config.md` if new:

```text
.agentic/spec/00-overview.md
.agentic/spec/06-ui-design.md
.agentic/spec/07-architecture.md
.agentic/spec/08-milestones.md
AGENTS.md                         # repo root
.agentic/config.md                # ticket backend (if new)
```

**Extra specs** only when the interview produced work those four files do not cover. Write `.agentic/spec/NN-kebab-slug.md` with a matching H1, both taken from that work. Use the lowest unused `NN` that is not `00`, `06`, `07`, or `08`. Copy section structure from `assets/spec/extra.md` (or from a source-video example outline under `assets/spec/` when the concern matches). Do not create `01-data-and-sync.md`, `02-agent-and-tools.md`, `03-memory-and-context.md`, `04-commands-and-skills.md`, or `05-review-video.md` unless that slug is this project's actual work. Do not create a `05-*` file just to fill a slot. The source-video tree is documented in `assets/layout.md`.

- Keep each file concise and complete enough that a later agent can implement from it.
- In `00-overview.md`, point at the always-present specs and at each extra spec you actually wrote. Do not list files this project does not have.
- If an existing spec's filename or H1 does not describe its body, **rename** it using the steps in `assets/layout.md`. Update the ledger, plan, `AGENTS.md`, and cross-links. Name the file for the work; do not leave a misleading path in place.
- `06-ui-design.md` can stay a short placeholder if design work will be done with the `design-principles` skill (reference images). Do not invent a visual language here just to fill the file.
- `AGENTS.md` is project-level guidance at the **repo root**. Point it at `.agentic/` (ledger, specs, Active phase). Use the template; put in only rules the user approved.
- Give agents use cases, not only feature lists. The source video's point: agents understand the app much better when you include concrete use cases.

## After writing

Tell the user to read every spec file before implementation, and to **commit `.agentic/`**. Then suggest `design-principles` if UI matters and they have (or can gather) reference images, then `create-plan` to make the implementation plan and `.agentic/state.md` ledger.
