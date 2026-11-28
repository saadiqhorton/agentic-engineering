---
name: spec-grill
description: Interview the user with clarifying questions, recommend an answer to each one, and write concise spec files plus a root AGENTS.md for the app they want to build. Use when starting a greenfield project or a large feature, when requirements are still vague, or when the user asks to define constraints, grill them on the product, or create the spec/ tree.
---

# Spec grill

Run the research phase: turn a rough product idea into clean, concise spec files an implementing agent can follow. Mistakes in the specs get passed down the line, so be precise and make the user read what you write.

If this repo already has substantial code, prefer `/adopt-project` instead of writing a speculative greenfield `spec/` tree over the existing product. If the user still wants a grill, interview only on intent and gaps, and do not overwrite existing specs.

Ask once, with a recommended answer, where tickets should live: `local` (recommended unless they already use Linear or GitHub Issues for this repo), `linear`, or `github`. Write or update `.agentic/config.md` from this skill's bundled `assets/config.md`. Do not overwrite an existing config without asking. Details: `assets/ticket-backends.md`.


## Prompt to start from

Spoken in the source video (from captions; not verified verbatim on screen):

> This is the app I want to make using an AI agent. Help me define its constraints and requirements precisely by asking me questions and grilling me. Also recommend an answer to each question because we are lazy. Your goal is to create clean concise spec files required by the AI agent to create the app inside this directory.

If the user already pasted a brief, use that as the starting material. If they have not, ask for one: the app's job, features and commands, important use cases, tech stack, and architecture constraints.

## Interview

1. Read any existing brief, `spec/` files, or `AGENTS.md` in the project first. Do not invent requirements the user did not give or accept.
2. Ask numbered clarifying questions that force precise constraints and requirements. Cover goals, out-of-scope work, success metrics, tech stack, architecture, platforms, data, integrations, UX, and anything still ambiguous.
3. Recommend an answer for every question so the user can accept, edit, or reject it quickly.
4. Wait for their answers. Do not treat your recommended answers as approved until they say so.
5. If a later answer conflicts with an earlier one, point it out and resolve it with them before writing files.

## What to write

Create or update these files in the project. Start from the templates in this skill's bundled `assets/` directory (`assets/AGENTS.md` and `assets/spec/`). The filenames follow the source video's spec tree; fill them for the **current** project, not the video's demo app.

```text
spec/00-overview.md
spec/01-data-and-sync.md
spec/02-agent-and-tools.md
spec/03-memory-and-context.md
spec/04-commands-and-skills.md
spec/05-review-video.md
spec/06-ui-design.md
spec/07-architecture.md
spec/08-milestones.md
AGENTS.md
```

- Keep each file concise and complete enough that a later agent can implement from it.
- `spec/05-review-video.md` is named for a specific feature in the source video. For other apps, keep the filename unless the user asks to rename it, and write the project's equivalent specific feature area in the body.
- `spec/06-ui-design.md` can stay a short placeholder if design work will be done with the `design-principles` skill (reference images). Do not invent a visual language here just to fill the file.
- `AGENTS.md` is project-level guidance for later agents. We do not have the body of the file from the source video; use the template and put in only rules the user approved (for example, where specs live, and that `state.md` is the first file a new implementing agent should read once it exists).
- Give agents use cases, not only feature lists. The source video's point: agents understand the app much better when you include concrete use cases.

## After writing

Tell the user to read every spec file before implementation. Then suggest `design-principles` if UI matters and they have (or can gather) reference images, then `create-plan` to make the implementation plan and `state.md` ledger.
