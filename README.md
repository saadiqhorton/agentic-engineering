# agentic-engineering

Reusable [Agent Skills](https://agentskills.io/specification) for everyday coding projects, new or already underway. It packages the **research → spec → plan → implement → review** loop from Manware's video [You can learn 80% of AI coding in 11 mins bro](https://www.youtube.com/watch?v=ClenBA8FvVs), and adds a path for existing repos and optional Linear or GitHub ticket backends.

One package, many agents. The skills are plain `SKILL.md` folders, so they run in Claude Code, Cursor, OpenAI Codex, GitHub Copilot, Gemini CLI, OpenCode, Windsurf, Cline, Amp, Goose, Kiro, and any other tool that reads the Agent Skills format. See [Install](#install).

> Skill bodies follow what the video said and showed, plus the ordinary practice needed to run that loop on real repos. File bodies the camera never captured (the original `AGENTS.md` and most of his `SKILL.md` files) are not invented and passed off as his.

## The loop

| Step | Skill | What it does |
| --- | --- | --- |
| 1 | `spec-grill` | New idea: interview you (numbered questions, each with a recommended answer), then write `spec/` and a root `AGENTS.md`. |
| 1 | `adopt-project` | Existing repo: inventory what is there, reverse-engineer short *Observed vs Intended* specs, merge into `AGENTS.md`/`CLAUDE.md` without overwriting, write a `state.md` baseline, commit the docs on a branch. |
| 2 | `design-principles` | Turn reference images (or the existing UI and code) into a concrete design language in `spec/06-ui-design.md`. |
| 3 | `create-plan` | Write the plan and tickets: vertical slices, blockers, spec files to read, acceptance criteria. *Explicit invoke only.* |
| 4 | `implement` | Take the next unblocked ticket (sub-agents and git worktrees where useful) and update the ledger or tracker. *Explicit invoke only.* |
| 5 | `review-code` | Fresh, unbiased sub-agents write hard tests, check acceptance criteria and design principles, and run the full suite. Repeat 4 and 5 until done. |
| — | `ticket-sync` | Move tickets between `local`, `linear`, and `github`, or switch the backend later. |

Run each step in a **new chat session**. State lives in files (`spec/`, `AGENTS.md`, `state.md`), not in the conversation.

## Quick start

How you invoke a skill depends on the agent. Examples below use `/name`. In Claude Code plugin installs the name is `/agentic-engineering:name`; in Codex use `$name`; in Windsurf use `@name`; in Gemini CLI skills activate from your request and you can name the skill in the prompt. Check your agent's section under [Install](#install).

### New project

```text
/spec-grill          # interview, then spec/ + AGENTS.md
/design-principles   # optional, when there is a UI (attach reference images)
/create-plan         # plan + tickets
/implement           # next unblocked ticket, in a fresh session
/review-code         # tests and review, in another fresh session
```

### Project you already started

Do not run `spec-grill` as if the app were greenfield.

```text
/adopt-project       # inventory, observed specs, state.md baseline, docs commit on a branch
/review-code         # run the existing suite and record the baseline pass/fail
/implement           # next unblocked ticket, only after that baseline (unless you override it)
```

`adopt-project` never overwrites your files. It merges a marked `<!-- agentic-engineering:start -->` block into `AGENTS.md` or `CLAUDE.md`, creates only what is missing, and is safe to re-run. `create-plan`, `implement`, and `review-code` follow the repo's own style and test commands over the bundled templates and suggest `/adopt-project` when `state.md` is missing.

## Ticket backends

Tickets live in one of three places, chosen once and stored in `.agentic/config.md`:

| Backend | Source of truth | Needs |
| --- | --- | --- |
| `local` (default) | `state.md` | nothing |
| `linear` | Linear issues; `state.md` is a thin index | a connected [Linear MCP server](https://linear.app/docs/mcp) |
| `github` | GitHub Issues; `state.md` is a thin index | the `gh` CLI, authenticated |

`spec-grill` and `adopt-project` ask once. If Linear or `gh` is unavailable, the run falls back to `local` and says so. `ticket-sync` migrates between backends. Rules are in [`assets/ticket-backends.md`](assets/ticket-backends.md). The setup is modeled on [Matt Pocock's skills](https://github.com/mattpocock/skills) (ask once, repo-local config, local markdown as a first-class option, publish blockers first, work the unblocked frontier).

## Install

Pick the row for your agent. Every command below refers to this repo, `saadiqhorton/agentic-engineering`.

| Agent | Easiest install | Docs |
| --- | --- | --- |
| Claude Code | `claude plugin marketplace add saadiqhorton/agentic-engineering` then `claude plugin install agentic-engineering@saadiqhorton-plugins` | [plugins](https://code.claude.com/docs/en/plugins), [marketplaces](https://code.claude.com/docs/en/plugin-marketplaces), [skills](https://code.claude.com/docs/en/skills) |
| OpenAI Codex | `codex plugin marketplace add saadiqhorton/agentic-engineering` then `codex plugin add agentic-engineering@saadiqhorton-plugins` | [plugins](https://developers.openai.com/plugins/build/plugins), [skills](https://developers.openai.com/plugins/build/skills) |
| Cursor | Copy skills to `~/.cursor/skills` or `.cursor/skills` (or `npx skills add`) | [skills](https://cursor.com/docs/skills), [plugins](https://cursor.com/docs/plugins) |
| GitHub Copilot (CLI, VS Code, cloud agent) | `gh skill install saadiqhorton/agentic-engineering --all --agent github-copilot --scope user` | [agent skills](https://docs.github.com/en/copilot/concepts/customizations/agent-skills), [`gh skill install`](https://cli.github.com/manual/gh_skill_install) |
| Gemini CLI | `gemini extensions install https://github.com/saadiqhorton/agentic-engineering` (see the version note) | [extensions](https://geminicli.com/docs/extensions/), [skills](https://geminicli.com/docs/cli/skills/) |
| OpenCode | Copy skills to `~/.config/opencode/skills` or `~/.agents/skills` | [skills](https://opencode.ai/docs/skills) |
| Windsurf | Copy skills to `~/.codeium/windsurf/skills` or `~/.agents/skills` | [skills](https://docs.windsurf.com/windsurf/cascade/skills) |
| Cline | Copy skills to `~/.cline/skills` | [skills](https://docs.cline.bot/customization/skills) |
| Amp | `amp skill add saadiqhorton/agentic-engineering --global` | [skills](https://ampcode.com/docs/customize/skills) |
| Goose | Copy skills to `~/.agents/skills` | [skills](https://goose-docs.ai/docs/guides/context-engineering/using-skills/) |
| Kiro | Copy skills to `~/.kiro/skills` | [skills](https://kiro.dev/docs/skills/) |
| Anything else | `npx skills add saadiqhorton/agentic-engineering` or `gh skill install ...` | [`vercel-labs/skills`](https://github.com/vercel-labs/skills), [`gh skill`](https://cli.github.com/manual/gh_skill_install) |

"Copy skills" means: copy each `skills/<name>/` folder (SKILL.md plus its `assets/`) into the directory shown. [`install.sh`](#installsh) does that for you.

Which of these were run against this repo, and which are only documented, is listed in [Verification status](#verification-status).

### One command for most agents

[`npx skills`](https://github.com/vercel-labs/skills) (Node 22.20 or newer) is a third-party installer that knows the skill folders of dozens of agents:

```bash
npx skills add saadiqhorton/agentic-engineering              # interactive: pick agents
npx skills add saadiqhorton/agentic-engineering -g -y        # user-level, no prompts
npx skills add saadiqhorton/agentic-engineering -a claude-code -a codex -a cursor -y
npx skills add saadiqhorton/agentic-engineering --list       # just list the skills
```

GitHub's own CLI does the same: `gh skill install saadiqhorton/agentic-engineering --all --agent <agent> --scope user|project` (`gh skill install --help` lists every supported `--agent`, including Claude Code, Cursor, Codex, Gemini CLI, Amp, Goose, Junie, OpenCode, Kilo Code, Warp, and more). `gh` adds source-tracking metadata to each installed `SKILL.md` so `gh skill update` works.

### install.sh

No Node or `gh` needed. Run it from a clone of this repo:

```bash
git clone https://github.com/saadiqhorton/agentic-engineering.git
cd agentic-engineering
./install.sh --dry-run          # show what would happen, change nothing
./install.sh                    # user-level install for every agent it detects
./install.sh --target claude    # one target: agents | claude | cline | kiro (repeatable)
./install.sh --project ~/code/my-app   # install into a project's .agents/skills instead
./install.sh --force            # replace skill folders that already exist
./install.sh --list             # show the folders it writes
```

It never overwrites an existing skill folder unless you pass `--force`, so re-running is safe. Targets:

| Target | Folder | Read by (per each agent's docs) |
| --- | --- | --- |
| `agents` | `~/.agents/skills` | Codex, Cursor, GitHub Copilot, OpenCode, Amp, Goose, Windsurf, Gemini CLI |
| `claude` | `~/.claude/skills` | Claude Code (also read by OpenCode, Amp, Goose) |
| `cline` | `~/.cline/skills` | Cline |
| `kiro` | `~/.kiro/skills` | Kiro |

### Claude Code

```bash
claude plugin marketplace add saadiqhorton/agentic-engineering
claude plugin install agentic-engineering@saadiqhorton-plugins
```

On Claude Code 2.1.275 or newer this also works in one step: `claude plugin install agentic-engineering --marketplace saadiqhorton/agentic-engineering`. Inside a session the same thing is `/plugin marketplace add saadiqhorton/agentic-engineering` then `/plugin install agentic-engineering@saadiqhorton-plugins`. Skills are namespaced: `/agentic-engineering:spec-grill`. Try it without installing: `claude --plugin-dir /path/to/clone`.

Without the plugin system, copy skills to `~/.claude/skills/<name>/` (all projects) or `.claude/skills/<name>/` (one project). Files: `.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json`.

### OpenAI Codex

```bash
codex plugin marketplace add saadiqhorton/agentic-engineering
codex plugin add agentic-engineering@saadiqhorton-plugins
```

Codex reads the portable root `plugin.json` ([Agent Plugins](https://agent-plugins.org)) and the repo marketplace at `.agents/plugins/marketplace.json`. Invoke skills with `$spec-grill` and so on. Codex's skill docs list `.agents/skills` (project, from the working directory up to the repo root) and `~/.agents/skills` (user), so copying skills there also works. Keep always-on repo rules in `AGENTS.md`.

### Cursor

Cursor loads Agent Plugins (root `plugin.json`) and Cursor Plugins (`.cursor-plugin/plugin.json`), and this repo ships both manifests. Cursor distributes plugins through its reviewed [Marketplace](https://cursor.com/docs/plugins) (submit at `cursor.com/marketplace/publish`) or a team marketplace, so there is no one-line `install` command for a plain GitHub repo. Cursor's own [plugin template](https://github.com/cursor/plugin-template) says a single-plugin repo should keep one `.cursor-plugin/plugin.json` and no `marketplace.json`, so this repo does the same.

To use the skills today, copy them to one of the folders from [Cursor's skill docs](https://cursor.com/docs/skills): `.cursor/skills/` or `.agents/skills/` (project), `~/.cursor/skills/` or `~/.agents/skills/` (user). Then type `/spec-grill` in Agent chat. Cursor's docs say it does not copy `~/.agents/skills` or unsynced local skills to Cloud Agents.

### GitHub Copilot

Skills are read from `.github/skills`, `.claude/skills`, or `.agents/skills` (project) and `~/.copilot/skills` or `~/.agents/skills` (personal), in Copilot CLI, VS Code, Visual Studio, JetBrains, and the cloud agent (support varies by surface; see the [docs](https://docs.github.com/en/copilot/concepts/customizations/agent-skills) and the [VS Code page](https://code.visualstudio.com/docs/agent-customization/agent-skills)).

```bash
gh skill install saadiqhorton/agentic-engineering --all --agent github-copilot --scope user
# in Copilot CLI: /skills reload, then /skills list
```

### Gemini CLI

This repo is a Gemini CLI extension (`gemini-extension.json` at the root; skills in `skills/` are discovered automatically).

```bash
gemini extensions install https://github.com/saadiqhorton/agentic-engineering
gemini extensions list
```

**Version note:** Gemini CLI 0.70.0 to 0.71.1 fail to install or update extensions from a git URL (upstream [issue #30416](https://github.com/google-gemini/gemini-cli/issues/30416)). Until a fixed release, clone and install from the folder, or skip the extension and use skills directly:

```bash
git clone https://github.com/saadiqhorton/agentic-engineering.git
gemini extensions install ./agentic-engineering      # local path; asks you to trust the folder
# or
./agentic-engineering/install.sh --target agents      # Gemini reads ~/.agents/skills
```

### OpenCode, Windsurf, Cline, Amp, Goose, Kiro

These all use the Agent Skills folder layout; copy `skills/<name>/` into the folder in the table above (or run `./install.sh`). Extra detail from each agent's docs:

- **OpenCode** also reads `.opencode/skills`, `.claude/skills`, `.agents/skills` in a project and `~/.claude/skills`, `~/.agents/skills` globally.
- **Windsurf** project folder is `.windsurf/skills/`; it also scans `.agents/skills/`. Invoke with `@spec-grill`.
- **Cline** project folders are `.cline/skills/`, `.clinerules/skills/`, or `.claude/skills/`. Invoke with `/spec-grill`.
- **Amp** `amp skill add <repo> --global` installs to `~/.config/agents/skills/`; project skills go in `.agents/skills/`. `amp skills list` shows what it found.
- **Goose** recommends `~/.agents/skills/` (global) and `.agents/skills/` (project); `goose skills list` shows what it found.
- **Kiro** project folder is `.kiro/skills/`; invoke with `/spec-grill`. Custom Kiro agents do not load skills by default; add `skill://.kiro/skills/*/SKILL.md` to the agent's `resources`.

### Roo Code

Roo Code supported Agent Skills (`.roo/skills`, `.agents/skills`), but the project announced a shutdown on May 15, 2026 and its docs are archived. It is not a supported target here.

### Agents without skills support

If a tool has no `SKILL.md` support, the closest portable mechanism is `AGENTS.md`. `assets/AGENTS.md` is a template you can copy to a project root, and most coding agents read `AGENTS.md`. You lose the on-demand skills, so run the loop by pasting the relevant `skills/<name>/SKILL.md` into the chat.

## How the skills find their templates

The skills read templates (`state.md`, `AGENTS.md`, `.agentic/config.md`, the `spec/` stubs, the ticket template, the adopt merge block). Each skill carries the files it needs in its own `assets/` folder, so a skill still works when installed on its own through `npx skills`, `gh skill`, or a plain folder copy. The canonical copies live in the top-level [`assets/`](assets/); `scripts/sync-skill-assets.sh` copies them into each skill and CI fails if they drift.

## Repository layout

```text
.
├── plugin.json                     # Agent Plugins 1.0.0 manifest (portable; Codex, Cursor, others)
├── .claude-plugin/
│   ├── plugin.json                 # Claude Code plugin manifest
│   └── marketplace.json            # makes this repo a Claude Code marketplace
├── .cursor-plugin/plugin.json      # Cursor plugin manifest
├── .agents/plugins/marketplace.json  # Codex repo marketplace
├── gemini-extension.json           # Gemini CLI extension manifest
├── skills/<name>/SKILL.md          # the 7 skills (each with its own assets/)
├── assets/                         # canonical templates (copied into each skill)
├── scripts/
│   ├── validate.py                 # CI validator
│   └── sync-skill-assets.sh        # keeps skills/*/assets in sync with assets/
├── install.sh                      # copy skills into detected agents' folders
├── .github/workflows/validate.yml  # CI
├── CHANGELOG.md
└── LICENSE
```

## Verification status

Checked on 2026-11-28 against the `publish-v0.3.0` branch of this repo, in a clean home directory, using these CLIs: Claude Code 2.1.332, Codex CLI 0.172.0, Gemini CLI 0.71.1, `npx skills` 1.9.1, `gh` 2.103.0.

| Agent | Status |
| --- | --- |
| Claude Code | **Run:** `claude plugin validate .`, marketplace add, plugin install (`claude plugin list` shows `agentic-engineering@saadiqhorton-plugins` 0.3.0 enabled, with all 7 skills). |
| OpenAI Codex | **Run:** `codex plugin marketplace add`, `codex plugin add` (installed and enabled, 0.3.0, 7 skills in the plugin cache). Skill invocation inside a session not tried. |
| Gemini CLI | **Run:** local-path `gemini extensions install` (extension enabled, all 7 skills listed). Git-URL install fails on the 0.71.1 bug above, so it is documented but not verified. |
| Skills via `npx skills` | **Run:** `--list` and install for Claude Code, Codex, Cursor, Cline, Kiro CLI (skill folders and bundled `assets/` copied). |
| Skills via `gh skill` | **Run:** `gh skill install ... --all` into a folder (7 skills). |
| `install.sh` | **Run:** dry run, install, skip-existing, `--force`, project mode, detection. |
| Cursor, Copilot, OpenCode, Windsurf, Cline, Amp, Goose, Kiro | **Documented only.** Paths and commands come from the linked official docs; the apps and their CLIs were not run here. |

None of the agents above were run end to end on a coding task; verification covers install and discovery, not model behavior.

## Development

```bash
pip install skills-ref jsonschema pyyaml
python scripts/validate.py                      # skills, manifests, versions, bundled assets
for d in skills/*/; do agentskills validate "$d"; done
scripts/sync-skill-assets.sh                    # after editing anything in assets/
claude plugin validate .                        # needs Claude Code
```

Releasing: bump `version` in `plugin.json`, `.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json` (`metadata.version`), `.cursor-plugin/plugin.json`, and `gemini-extension.json`, add a `## [x.y.z]` entry to `CHANGELOG.md`, and run `scripts/validate.py` (CI checks they all match).

## Credits

- Workflow adapted from Manware's video [You can learn 80% of AI coding in 11 mins bro](https://www.youtube.com/watch?v=ClenBA8FvVs). The video also recommends Anthropic's Frontend Design skill as a separate install for non-generic UI; it is not vendored here. Don't install a huge pile of extra skills next to this one: his warning is that too many skills choke the context window.
- Ticket-backend design informed by [mattpocock/skills](https://github.com/mattpocock/skills).
- Formats: [Agent Skills](https://agentskills.io/specification), [Agent Plugins](https://agent-plugins.org).

Licensed under the [MIT License](LICENSE).
