---
name: design-principles
description: Extract a visual design language from reference images, or from the existing UI and code when there are no references, and write it into .agentic/spec/06-ui-design.md so later agents do not produce default AI-slop UI. Use when the user provides reference images, the repo already has a UI to document, they ask for a design language or UI spec, or frontend work is about to start without a design spec.
---

# Design principles

Do not trust a default model-generated UI. Without a design language taken from real reference images (or the existing UI), models produce generic slop.

Before starting, follow the shared setup in `assets/layout.md`, including its `.agentic/config.md` rule if the work involves tickets.

## Inputs

- Work from reference images the user has already placed in the project (for example, in `design-inspirations/`).
- If there are no reference images but the project already has a UI, do not invent a new look. Extract the design language from the existing UI and code (tokens, CSS variables, palettes, typography, spacing, component library, layout). Write or merge that into `.agentic/spec/06-ui-design.md`, labeled **Observed**. Ask only about intended changes. If there is no UI and no references, ask for references before inventing a look.
- Mention specific image files in the prompt when the host supports it (for example, `@` filename mentions).
- Read any existing `.agentic/spec/06-ui-design.md`, legacy `spec/06-ui-design.md`, or `design.md` first.

Write the result to `.agentic/spec/06-ui-design.md`. Create it if absent. If it exists, refresh a marked block or rewrite it only at the user's request. Preserve existing requirement labels.

## What to extract

Study all the reference images and draw the design language from their visual patterns. Define a concrete design language the implementing agent can follow, including:

- Visual patterns taken from the references (motifs, texture, mood)
- Color palettes
- Typography
- Layout
- Component rules (buttons, inputs, cards, and any other components this app needs)

Only specify values you can justify from the references or from the user. Do not invent a generic "clean modern SaaS" look.

Match the specificity of the references. For example, document a 24px icon grid, a 2px stroke, local SVGs in `web/src/lib/icons/`, or paper grain at 4–6% when those details apply.

If Anthropic's Frontend Design skill (`anthropics/skills`) is available in this environment, use it as additional guidance for non-generic, creative UI. Do not skip the reference images just because that skill is present.

## After writing

Tell the user to read `.agentic/spec/06-ui-design.md` before any frontend work. Frontend tickets must use this spec and the reference images (that is one of the planning rules in `create-plan`).
