---
name: design-principles
description: Extract a visual design language from reference images, or from the existing UI and code when there are no references, and write it into .agentic/spec/06-ui-design.md so later agents do not produce default AI-slop UI. Use when the user provides reference images, the repo already has a UI to document, they ask for a design language or UI spec, or frontend work is about to start without a design spec.
---

# Design principles

Do not trust a default LLM UI. The source video's point: models will come up with slop unless you give them a design language taken from real reference images.

Write under **`.agentic/spec/`** (commit `.agentic/`). See `assets/layout.md`. If only a legacy root `spec/06-ui-design.md` exists, offer migration into `.agentic/spec/` (copy, do not delete) before editing.

## Inputs

- Work from reference images the user has already placed in the project (in the source video, images from Pinterest went in a `design-inspirations/` folder). Prefer those when present.
- If there are no reference images but the project already has a UI, do not invent a new look. Extract the design language from the existing UI and code (tokens, CSS variables, palettes, typography, spacing, component library, layout). Write or merge that into `.agentic/spec/06-ui-design.md`, labeled **Observed**. Ask only about intended changes. If there is no UI and no references, ask for references before inventing a look.
- Mention specific image files in the prompt when the host supports it (in the source video, `@` filename mentions).
- Read any existing `.agentic/spec/06-ui-design.md`, legacy `spec/06-ui-design.md`, or `design.md` first.

## Prompt to start from

Spoken in the source video (from captions; partly paraphrased on the recording, not a complete on-screen quote):

> Study all the UI reference images in this folder and extract that visual design patterns. Define the design language, color palettes, […]. Update the results inside our design.md file. Revamp the file entirely. I want the UI to take heavy inspiration from the reference images.

Write the result to **`.agentic/spec/06-ui-design.md`** (that is the filename in the source video's final spec tree; `design.md` was the spoken name earlier). If the file does not exist, create it (and `.agentic/spec/` if needed). If it already exists, do not overwrite it: refresh a marked block, or revamp only when the user asked for a full rewrite.

## What to extract

Define a concrete design language the implementing agent can follow, including:

- Visual patterns taken from the references (motifs, texture, mood)
- Color palettes
- Typography
- Layout
- Component rules (buttons, inputs, cards, and any other components this app needs)

Only specify values you can justify from the references or from the user. Do not invent a generic "clean modern SaaS" look.

The source video's own UI spec included, as an example of the level of concreteness wanted (these are **not** default rules for every project): icon grid 24px with a 2px stroke, local SVGs under `web/src/lib/icons/`, paper grain at 4–6%. Match that specificity for the current references.

If Anthropic's Frontend Design skill (`anthropics/skills`, shown on agenticskills.com in the source video) is available in this environment, use it as additional guidance for non-generic, creative UI. Do not skip the reference images just because that skill is present.

## After writing

Tell the user to read `.agentic/spec/06-ui-design.md` before any frontend work. Frontend tickets must use this spec and the reference images (that is one of the planning rules in `create-plan`).
