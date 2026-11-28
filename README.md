# agentic-engineering

A reusable Agent Plugin of Agent Skills for everyday coding projects, including ones already underway. It packages the research → implement → test workflow from Manware's video [You can learn 80% of AI coding in 11 mins bro](https://www.youtube.com/watch?v=ClenBA8FvVs) (`ClenBA8FvVs`).

The package is not a copy of hidden project files. Skill bodies follow what the video said and showed, plus ordinary practice needed to run that loop on new or existing repos. Verbatim on-screen prompts are quoted in the skills. File bodies the camera did not capture (including the original `AGENTS.md` and most of his `SKILL.md` files) are not invented and passed off as his.

## Workflow

The source video's core loop is **research, implement, and test**. In this package that is:

1. **`spec-grill`** — For a new idea: interview the user (numbered questions, recommended answers), then write `spec/` and a root `AGENTS.md`. On an existing codebase, prefer `adopt-project`.
2. **`adopt-project`** — For a repo that already has code: inventory what exists, reverse-engineer short observed-vs-intended specs, merge conventions without overwriting files, write a `state.md` baseline, and commit the docs on a branch.
3. **`design-principles`** — Study reference images, or the existing UI and code when there are no images, and write a concrete design language to `spec/06-ui-design.md`.
4. **`create-plan`** — (Explicit invoke only.) Write an implementation plan and tickets (see Ticket backends) with vertical slices, blockers, spec files to read, and acceptance criteria.
5. **`implement`** — (Explicit invoke only.) Take the next unblocked ticket (sub-agents and git worktrees where needed) and update the ledger or tracker.
6. **`review-code`** — Fresh, unbiased sub-agents write challenging tests, check acceptance criteria and design principles, and run the full test suite (including a brownfield baseline run).
7. Repeat steps 5–6 until the work is done.

`create-plan` and `implement` are written so they should not auto-start. Invoke them with `/create-plan` and `/implement` (or your host's equivalent).

`ticket-sync` migrates tickets between the local ledger and Linear or GitHub, or changes the backend later.

Templates for `state.md`, `AGENTS.md`, `.agentic/config.md`, the `spec/00`–`08` stubs, a ticket, and the adopt merge block live in `assets/`. Copy them into the project you are working on; do not edit only the copies inside this plugin unless you mean to change the template.

His four skill folder names are kept: `create-plan`, `design-principles`, `implement`, `review-code`. This package also adds `spec-grill`, `adopt-project`, and `ticket-sync`.

## Using on an existing project

Do not run `spec-grill` as if the app were greenfield. Use `adopt-project`. It will:

- Detect READMEs, `AGENTS.md` / `CLAUDE.md`, Cursor and Copilot rules, docs and ADRs, manifests, tests, CI, git history, and `TODO`/`FIXME` comments.
- Never overwrite existing files. It merges a marked `<!-- agentic-engineering:start -->` block into `AGENTS.md` or `CLAUDE.md`, and only creates files that are missing. Reruns are idempotent.
- Reverse-engineer a short `spec/` tree labeled **Observed** vs **Intended (ask user)**. It will not force all eight stub files.
- Interview you only on gaps and intent, with recommended answers.
- Write `state.md` with **Done (existing)**, known debt, a **Baseline review** slot, and next vertical-slice tickets.
- Recommend running the existing test suite (`/review-code`) and recording pass/fail before any new implementation ticket.
- Work on a `docs/adopt-agentic-engineering` branch and commit only those docs.

`create-plan`, `implement`, and `review-code` will suggest `/adopt-project` when `state.md` is missing in an existing repo, and will follow the repo's own style and test commands over the plugin templates. `design-principles` will extract a design language from the existing UI when you have no reference images.

### Three-command quick start

After this plugin or its skills are installed (see Install), in the existing project:

```text
/adopt-project
/review-code
/implement
```

1. `/adopt-project` — inventory, specs, `state.md` baseline, docs commit on a branch.
2. `/review-code` — run the existing test suite and record the baseline pass/fail in `state.md`.
3. `/implement` — next unblocked ticket, only after that baseline (unless you override it).

Use `/create-plan` first if the remaining-work tickets still need a revision, and `/ticket-sync` if you want those tickets in Linear or GitHub.

## Ticket backends

Tickets can live in `state.md` (`local`, the default and the source video's flow), in **Linear**, or in **GitHub Issues**. `spec-grill` and `adopt-project` ask once and write `.agentic/config.md`. Later skills read that file. `ticket-sync` migrates or switches backends.

- **`local`:** `state.md` stays the source of truth.
- **`linear`:** `create-plan` publishes vertical-slice issues through the Linear MCP; `state.md` becomes a thin index of issue IDs; `implement` takes the next unblocked issue, sets it in progress, and links the branch or PR; `review-code` comments the result and moves the issue to done or back to todo. If the Linear MCP is not connected, the run degrades to `local` and says so.
- **`github`:** the same shape, using the `gh` CLI. If `gh` is missing or unauthenticated, the run degrades to `local`.

This is modeled on [Matt Pocock's skills](https://github.com/mattpocock/skills) (`setup-matt-pocock-skills` and `to-tickets`, the successor to `to-issues`): ask once, write a repo-local config, treat local markdown as a first-class option, publish blockers first, and work the unblocked frontier. We did not borrow his "one ticket cuts through frontend and backend" rule; this package keeps the source video's split. Details and citations are in `assets/ticket-backends.md`.

Linear tool names are not hardcoded as the only valid names. Official docs ([linear.app/docs/mcp](https://linear.app/docs/mcp)) describe create/update/comment tools but do not publish a stable list. Skills should use whatever the connected Linear MCP exposes. A Linear maintainer noted in [linear/linear#1049](https://github.com/linear/linear/issues/1049) that create and update were unified into `save_issue` (omit `id` to create, pass `id` to update); treat that as a hint, not a contract.

## Install

This directory is already an **Agent Plugin** (`plugin.json` at the plugin root) and also includes `.cursor-plugin/plugin.json` and `.claude-plugin/plugin.json` so Cursor and Claude Code can load it as a native plugin.

### Cursor

- Prefer loading the folder as an Agent Plugin (root `plugin.json`) or as a Cursor Plugin (`.cursor-plugin/plugin.json`).
- To use the skills without a plugin install, copy each `skills/<name>/` folder to one of these locations (from Cursor's skill docs):
  - Project: `.cursor/skills/` or `.agents/skills/`
  - User (this machine): `~/.cursor/skills/` or `~/.agents/skills/`
- Example:

```bash
# from this package directory
for d in skills/*/; do
  name=$(basename "$d")
  mkdir -p ~/.cursor/skills/"$name"
  cp -R "$d". ~/.cursor/skills/"$name"/
done
```

User-level `~/.cursor/skills/` stays on the machine until you sync or publish it for Cloud Agents or a team. Cursor does not copy `~/.agents/skills/` to Cloud Agents.

### Claude Code

- Load the folder as a plugin for a session:

```bash
claude --plugin-dir /path/to/agentic-engineering
```

- Or keep it enabled through Claude Code's plugin install / marketplace flow. The Claude manifest is `.claude-plugin/plugin.json`. Skills then run as `/agentic-engineering:<skill-name>`.
- Standalone skills (without a plugin) can be copied into a project or user skills directory. A common Claude Code layout is `.claude/skills/<name>/SKILL.md` in the project, or `~/.claude/skills/<name>/SKILL.md` for your account.

### Codex and other Agent Skills hosts

Skills follow the open [Agent Skills](https://agentskills.io/specification) format (`SKILL.md` with `name` and `description`).

- **Codex** (from OpenAI's skill docs): copy each `skills/<name>/` folder to a `.agents/skills/` directory Codex scans:
  - Project: `.agents/skills/` in the current working directory, in a parent folder, or at the repo root
  - User: `~/.agents/skills/`
- Codex does **not** load skills from `~/.codex/skills`. Put always-on repo rules in `AGENTS.md`; put this reusable workflow in the skill folders above.
- Other Agent Skills hosts: install the folder as an Agent Plugin when the host supports [Agent Plugins](https://agent-plugins.org/specification), or copy `skills/<name>/` into that host's skill directory.

Do not install a huge extra set of skills alongside this package. The source video's warning: too many skills can choke the context window.

## Source

- Video: [You can learn 80% of AI coding in 11 mins bro](https://www.youtube.com/watch?v=ClenBA8FvVs) — Manware, Nov 28, 2026
- Ticket-backend setup is also informed by [mattpocock/skills](https://github.com/mattpocock/skills)
- Research notes used to build this package: `content-outline.md`, `format-notes.md`, `transcript.txt`, and `watch-log.md` next to this folder

The video recommends Anthropic's Frontend Design skill (`anthropics/skills`, shown on agenticskills.com) as a separate install for non-generic UI. It is not vendored here. The demo in the video used Abacus AI agent; this package is host-agnostic.
