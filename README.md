# agentic-engineering

Reusable [Agent Skills](https://agentskills.io/specification) for everyday coding projects, new or already underway. It packages the **research → spec → plan → implement → review** loop from Manware's video [You can learn 80% of AI coding in 11 mins bro](https://www.youtube.com/watch?v=ClenBA8FvVs), and adds a path for existing repos and optional Linear or GitHub ticket backends.

One package, many agents. The skills are plain `SKILL.md` folders, so they run in Claude Code, Cursor, OpenAI Codex, GitHub Copilot, Gemini CLI, OpenCode, Pi, Windsurf, Cline, Amp, Goose, Kiro, and any other tool that reads the Agent Skills format. See [Install](#install).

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

Every supported agent has a **user-scope** install (folders under your home directory, available in every project) and a **project-scope** install (folders inside a repository, only for that repo). Prefer project-scope when you are setting this up for a coding project, so the skills are not copied into your global skills directory. Commit the project skill folders so the team shares them; do not add them to `.gitignore`. (`npx skills` also writes a `skills-lock.json` at project scope — commit that too.)

The shared portable project folder is `.agents/skills/`. Codex, Cursor, Copilot, OpenCode, Amp, Goose, Windsurf/Devin, Gemini CLI, and Pi all read it. Use an agent-specific project folder when you want that agent's official path (for example `.claude/skills/` or `.github/skills/`).

Pick the row for your agent. Commands below refer to this repo, `saadiqhorton/agentic-engineering`. Pin a released version with `--ref v0.3.0` (or `@v0.3.0` on a Pi git URL). The `v0.3.0` tag is created at the merge commit onto `main`; see [RELEASING.md](RELEASING.md).

| Agent | User-scope | Project-scope | Docs |
| --- | --- | --- | --- |
| Claude Code | `claude plugin marketplace add saadiqhorton/agentic-engineering` then `claude plugin install agentic-engineering@saadiqhorton-plugins`, or copy to `~/.claude/skills/` | Copy to `.claude/skills/`, or `./install.sh --project --target claude` | [plugins](https://code.claude.com/docs/en/plugins), [skills](https://code.claude.com/docs/en/skills) |
| OpenAI Codex | `codex plugin marketplace add saadiqhorton/agentic-engineering` then `codex plugin add agentic-engineering@saadiqhorton-plugins`, or copy to `~/.agents/skills/` | Copy to `.agents/skills/`, or `./install.sh --project --target agents` | [plugins](https://developers.openai.com/plugins/build/plugins), [skills](https://developers.openai.com/plugins/build/skills) |
| Cursor | Copy to `~/.cursor/skills/` or `~/.agents/skills/` | Copy to `.cursor/skills/` or `.agents/skills/`, or `./install.sh --project --target cursor` (or `--target agents`) | [skills](https://cursor.com/docs/skills), [plugins](https://cursor.com/docs/plugins) |
| GitHub Copilot | `gh skill install saadiqhorton/agentic-engineering --all --agent github-copilot --scope user`, or `./install.sh --target copilot` → `~/.copilot/skills/` (also `~/.agents/skills/`) | `gh skill install saadiqhorton/agentic-engineering --all --agent github-copilot` (default `--scope project`), or `./install.sh --project --target copilot` → `.github/skills/` (also `.agents/skills/` and `.claude/skills/`) | [agent skills](https://docs.github.com/en/copilot/concepts/customizations/agent-skills), [`gh skill install`](https://cli.github.com/manual/gh_skill_install) |
| Gemini CLI | `gemini extensions install https://github.com/saadiqhorton/agentic-engineering` (see the version note), or copy to `~/.gemini/skills/` / `~/.agents/skills/` | `gemini skills install /path/to/clone --scope workspace --consent`, or `./install.sh --project --target gemini` → `.gemini/skills/` (also `.agents/skills/`) | [extensions](https://geminicli.com/docs/extensions/), [skills](https://geminicli.com/docs/cli/skills/) |
| OpenCode | `./install.sh --target opencode` → `~/.config/opencode/skills/`, or `npx skills add saadiqhorton/agentic-engineering -a opencode -g -y` | `./install.sh --project --target opencode` → `.opencode/skills/`, or `npx skills add saadiqhorton/agentic-engineering -a opencode -y` (also reads `.agents/skills/` and `.claude/skills/`) | [skills](https://opencode.ai/docs/skills) |
| Pi | `pi install git:github.com/saadiqhorton/agentic-engineering` (writes the package to `~/.pi/agent/settings.json`), or copy to `~/.pi/agent/skills/` | `pi install -l git:github.com/saadiqhorton/agentic-engineering` (writes `.pi/settings.json` after project trust), or `./install.sh --project --target pi` → `.pi/skills/` (also `.agents/skills/`) | [skills](https://docs.pi.dev/latest/skills), [packages](https://docs.pi.dev/latest/packages) |
| Windsurf / Devin Local | Copy to `~/.config/devin/skills/` or `~/.agents/skills/` | Copy to `.devin/skills/` or `.agents/skills/`, or `./install.sh --project --target windsurf`. Legacy `.windsurf/skills/` is still read. | [skills](https://docs.windsurf.com/windsurf/cascade/skills) |
| Cline | Copy to `~/.cline/skills/`, or `npx skills add saadiqhorton/agentic-engineering -a cline -g -y` | Copy to `.cline/skills/`, or `./install.sh --project --target cline`. `cline skill add saadiqhorton/agentic-engineering -y` installs to project `.agents/skills/` (it wraps `npx skills`). Also reads `.clinerules/skills/` and `.claude/skills/`. | [skills](https://docs.cline.bot/customization/skills) |
| Amp | `amp skill add saadiqhorton/agentic-engineering --global` → `~/.config/agents/skills/` (needs an Amp login) | `amp skill add saadiqhorton/agentic-engineering` (no `--global`) → `.agents/skills/`, or `./install.sh --project --target amp` | [skills](https://ampcode.com/docs/customize/skills) |
| Goose | Copy to `~/.agents/skills/`, or `./install.sh --target agents` | Copy to `.agents/skills/`, or `./install.sh --project --target agents`. Then `goose skills list`. | [skills](https://goose-docs.ai/docs/guides/context-engineering/using-skills/) |
| Kiro | Copy to `~/.kiro/skills/` | Copy to `.kiro/skills/`, or `./install.sh --project --target kiro` | [skills](https://kiro.dev/docs/skills/) |
| Anything else | `npx skills add saadiqhorton/agentic-engineering -g` or `gh skill install ... --scope user` | `npx skills add saadiqhorton/agentic-engineering` or `gh skill install ...` (both default to project scope) | [`vercel-labs/skills`](https://github.com/vercel-labs/skills), [`gh skill`](https://cli.github.com/manual/gh_skill_install) |

"Copy skills" means: copy each `skills/<name>/` folder (SKILL.md plus its `assets/`) into the directory shown. [`install.sh`](#installsh) does that for you. Every agent in the table has a project-scope path; none of them are user-scope only.

Which of these were run against this repo, and which are only documented, is listed in [Verification status](#verification-status).

### One command for most agents

[`npx skills`](https://github.com/vercel-labs/skills) (Node 22.20 or newer) is a third-party installer that knows the skill folders of dozens of agents. The default is **project-scope** (folders inside the current repo). Pass `-g` / `--global` for user-scope.

```bash
npx skills add saadiqhorton/agentic-engineering              # interactive: pick agents (project)
npx skills add saadiqhorton/agentic-engineering -y           # project-level, no prompts
npx skills add saadiqhorton/agentic-engineering -g -y        # user-level, no prompts
npx skills add saadiqhorton/agentic-engineering -a claude-code -a codex -a cursor -a opencode -a pi -y
npx skills add saadiqhorton/agentic-engineering --list       # just list the skills
```

GitHub's own CLI does the same: `gh skill install saadiqhorton/agentic-engineering --all --agent <agent> --scope project|user` (`gh skill install --help` lists every supported `--agent`, including Claude Code, Cursor, Codex, Gemini CLI, Amp, Goose, Junie, OpenCode, Kilo Code, Warp, and more). The default scope is **project**. At project scope, several agents (including Copilot, Cursor, Codex, Gemini CLI, Amp, Cline, and OpenCode) share `.agents/skills`. `gh` adds source-tracking metadata to each installed `SKILL.md` so `gh skill update` works.

### install.sh

No Node or `gh` needed. You can run the script from a clone, or pipe it from GitHub. A remote (piped or `--ref`) install needs `curl` or `wget`, and `tar`; `git` is not required. `./install.sh --help` prints the same options, defaults, paths, and examples as this section.

When you run `./install.sh` from a clone, the skills next to the script are used unless you pass `--ref`, which downloads that GitHub ref as a tarball instead. When the script is piped (`curl | bash`) and no local `skills/` folder is available, the installer downloads a GitHub tarball (see `--ref` and `AGENTIC_ENGINEERING_REPO`). It never overwrites an existing skill folder unless you pass `--force`.

```bash
# local clone
git clone https://github.com/saadiqhorton/agentic-engineering.git
cd agentic-engineering
./install.sh --help
```

To pin this release, curl the `v0.3.0` tag and pass `--ref v0.3.0` so the script and the skills match. On `main` you can omit `--ref`. The tag is created at the merge commit; see [RELEASING.md](RELEASING.md).

The default is still **user-scope** (`$HOME`) when you pass neither `--project` nor `--scope project`, so existing user-scope commands keep working. Inside a git repo, prefer `--project` (or `--scope project`) so the skills land in the repository instead of your home directory.

#### Options

| Option | Default | Description |
| --- | --- | --- |
| `-h`, `--help` | prints help and exits | Show this help and exit. |
| `--dry-run` | off | Print what would be installed; change nothing. |
| `--force` | off | Replace a skill folder that already exists. Without this flag, existing folders are skipped (safe to re-run). |
| `--target NAME` | detected agents (user-scope), or `agents` when project-scope is set | Install only this target (repeatable). Values: `agents`, `claude`, `cursor`, `cline`, `kiro`, `opencode`, `pi`, `amp`, `copilot`, `gemini`, `windsurf`, or `all`. |
| `--project [DIR]` | unset (user-scope, `$HOME`) | Project-scope install into `DIR` instead of your home directory. `DIR` defaults to the current working directory when omitted. Same as `--scope project`. See the path table. |
| `--scope SCOPE` | `user` | `user` (home directory) or `project` (repo-local). `--project` implies project. Later flags win if both are passed. |
| `--ref REF` | unset; when a download is required, `main` | Install skills from this GitHub branch, tag, or commit (downloaded as a tarball). Also settable with `AGENTIC_ENGINEERING_REF` (the flag wins if both are set). |
| `--list` | off | Print each target and the folder it would use, then exit. Honors `--project` and `--scope`. |

When neither `--target` nor `--project` is given, user-scope install picks targets from each agent's command on `PATH` or its config folder: `agents` (Codex, Goose, or an existing `~/.agents`), `claude`, `cline`, `kiro`, `opencode`, `pi`, `amp`, `copilot`, `gemini`, `cursor`, `windsurf` (Windsurf or Devin). Cursor, Gemini, and Windsurf/Devin are matched to their own folders only, so detecting one of them does not also write the shared `~/.agents/skills`. If nothing is detected, the script exits with a message asking for `--target`.

#### Environment

| Variable | Default |
| --- | --- |
| `HOME` | your current home; user-scope installs go here |
| `AGENTIC_ENGINEERING_REPO` | `https://github.com/saadiqhorton/agentic-engineering.git` — GitHub repo (`https` URL or `owner/repo`) to download from when skills are not available locally or when `--ref` is set. `git` is not required. |
| `AGENTIC_ENGINEERING_REF` | unset; same as `--ref`. The flag wins if both are set |

#### Targets and install paths

| Target | User-scope path | Project-scope path (`--project DIR`) | Read by (per each agent's docs) |
| --- | --- | --- | --- |
| `agents` | `~/.agents/skills` | `DIR/.agents/skills` | Codex, Cursor, Copilot, OpenCode, Amp, Goose, Windsurf/Devin, Gemini CLI, Pi |
| `claude` | `~/.claude/skills` | `DIR/.claude/skills` | Claude Code (also read by OpenCode, Amp, Goose, Cline, Cursor) |
| `cursor` | `~/.cursor/skills` | `DIR/.cursor/skills` | Cursor (also reads `.agents/skills`) |
| `cline` | `~/.cline/skills` | `DIR/.cline/skills` | Cline (also reads `DIR/.clinerules/skills` and `DIR/.claude/skills`) |
| `kiro` | `~/.kiro/skills` | `DIR/.kiro/skills` | Kiro |
| `opencode` | `~/.config/opencode/skills` | `DIR/.opencode/skills` | OpenCode (also reads `.agents` / `.claude` compat folders) |
| `pi` | `~/.pi/agent/skills` | `DIR/.pi/skills` | Pi (the user and project paths differ; this is intentional) |
| `amp` | `~/.config/agents/skills` | `DIR/.agents/skills` | Amp (project path is the shared `.agents/skills` folder) |
| `copilot` | `~/.copilot/skills` | `DIR/.github/skills` | GitHub Copilot (official project path is `.github/skills`; also reads `DIR/.agents/skills` and `DIR/.claude/skills`) |
| `gemini` | `~/.gemini/skills` | `DIR/.gemini/skills` | Gemini CLI (also reads `.agents/skills`) |
| `windsurf` | `~/.config/devin/skills` | `DIR/.devin/skills` | Windsurf / Devin Local (also reads `.agents/skills`; legacy project path `.windsurf/skills` is still read) |

A project-scope install with no `--target` writes only the shared `DIR/.agents/skills` folder, which most of the agents above already read. Pass `--target claude` (or `cursor`, `copilot`, `all`, and so on) when you want that agent's official project folder as well. Overlapping targets that resolve to the same folder (for example `amp` and `agents` at project scope) are installed once.

#### Examples

Local clone (`./install.sh <flags>`):

```bash
./install.sh
./install.sh --dry-run
./install.sh --dry-run --target opencode
./install.sh --project
./install.sh --project ~/code/my-app
./install.sh --project ~/code/my-app --target claude
./install.sh --scope project --target cursor --target copilot
./install.sh --project --target all
./install.sh --ref v0.3.0 --force
./install.sh --list
./install.sh --project --list
```

Curl one-liner (`curl -fsSL .../install.sh | bash -s -- <flags>`). Flags go after `bash -s --`:

```bash
curl -fsSL https://raw.githubusercontent.com/saadiqhorton/agentic-engineering/main/install.sh | bash -s -- --dry-run
curl -fsSL https://raw.githubusercontent.com/saadiqhorton/agentic-engineering/main/install.sh | bash -s -- --dry-run --target opencode
curl -fsSL https://raw.githubusercontent.com/saadiqhorton/agentic-engineering/main/install.sh | bash -s -- --project
curl -fsSL https://raw.githubusercontent.com/saadiqhorton/agentic-engineering/main/install.sh | bash -s -- --project ~/code/my-app --target claude
curl -fsSL https://raw.githubusercontent.com/saadiqhorton/agentic-engineering/main/install.sh | bash -s -- --scope project --target all
curl -fsSL https://raw.githubusercontent.com/saadiqhorton/agentic-engineering/v0.3.0/install.sh | bash -s -- --ref v0.3.0 --force
curl -fsSL https://raw.githubusercontent.com/saadiqhorton/agentic-engineering/main/install.sh | bash -s -- --list
curl -fsSL https://raw.githubusercontent.com/saadiqhorton/agentic-engineering/main/install.sh | bash -s -- --project --list
```

### Claude Code

```bash
claude plugin marketplace add saadiqhorton/agentic-engineering
claude plugin install agentic-engineering@saadiqhorton-plugins
```

On Claude Code 2.1.275 or newer this also works in one step: `claude plugin install agentic-engineering --marketplace saadiqhorton/agentic-engineering`. Inside a session the same thing is `/plugin marketplace add saadiqhorton/agentic-engineering` then `/plugin install agentic-engineering@saadiqhorton-plugins`. Skills are namespaced: `/agentic-engineering:spec-grill`. Try it without installing: `claude --plugin-dir /path/to/clone`.

Without the plugin system, copy skills to `~/.claude/skills/<name>/` (all projects) or `.claude/skills/<name>/` (one project). Files: `.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json`. Commit `.claude/skills/` when you use the project folder.

### OpenAI Codex

```bash
codex plugin marketplace add saadiqhorton/agentic-engineering
codex plugin add agentic-engineering@saadiqhorton-plugins
```

Codex reads the portable root `plugin.json` ([Agent Plugins](https://agent-plugins.org)) and the repo marketplace at `.agents/plugins/marketplace.json`. Invoke skills with `$spec-grill` and so on. Codex's skill docs list `.agents/skills` (project, from the working directory up to the repo root) and `~/.agents/skills` (user), so copying skills there also works. Keep always-on repo rules in `AGENTS.md`.

### Cursor

Cursor loads Agent Plugins (root `plugin.json`) and Cursor Plugins (`.cursor-plugin/plugin.json`), and this repo ships both manifests. Cursor distributes plugins through its reviewed [Marketplace](https://cursor.com/docs/plugins) (submit at `cursor.com/marketplace/publish`) or a team marketplace, so there is no one-line `install` command for a plain GitHub repo. Cursor's own [plugin template](https://github.com/cursor/plugin-template) says a single-plugin repo should keep one `.cursor-plugin/plugin.json` and no `marketplace.json`, so this repo does the same.

To use the skills today, copy them to one of the folders from [Cursor's skill docs](https://cursor.com/docs/skills): `.cursor/skills/` or `.agents/skills/` (project), `~/.cursor/skills/` or `~/.agents/skills/` (user). Then type `/spec-grill` in Agent chat. Cursor's docs say it does not copy `~/.agents/skills` or unsynced local skills to Cloud Agents. There is no Cursor CLI skill-list command used in this repo's verification; the paths come from those docs.

### GitHub Copilot

Skills are read from `.github/skills`, `.claude/skills`, or `.agents/skills` (project) and `~/.copilot/skills` or `~/.agents/skills` (personal), in Copilot CLI, VS Code, Visual Studio, JetBrains, and the cloud agent (support varies by surface; see the [docs](https://docs.github.com/en/copilot/concepts/customizations/agent-skills) and the [VS Code page](https://code.visualstudio.com/docs/agent-customization/agent-skills)).

```bash
# project-scope (official folder: .github/skills)
gh skill install saadiqhorton/agentic-engineering --all --agent github-copilot
# or
./install.sh --project --target copilot

# user-scope (~/.copilot/skills)
gh skill install saadiqhorton/agentic-engineering --all --agent github-copilot --scope user
# or
./install.sh --target copilot

# then, in Copilot CLI:
copilot skill list          # also /skills reload and /skills list inside a session
```

### Gemini CLI

This repo is a Gemini CLI extension (`gemini-extension.json` at the root; skills in `skills/` are discovered automatically).

```bash
gemini extensions install https://github.com/saadiqhorton/agentic-engineering
gemini extensions list
```

An extension install is user-scoped. For workspace (project) skills, use `gemini skills install` with `--scope workspace`, or copy skills to `.gemini/skills/` or `.agents/skills/`.

**Version note:** `gemini extensions install <git URL>` fails on Gemini CLI 0.71.1 (the latest at the time of checking) with a `GIT_CONFIG_SYSTEM` / `allowUnsafeConfigPaths` error; the same error is reported upstream for `gemini extensions update` on 0.70.0 ([issue #30416](https://github.com/google-gemini/gemini-cli/issues/30416), still open). Installing from a local folder works. Until a fixed release, clone and install from the folder, or skip the extension and use skills directly:

```bash
git clone https://github.com/saadiqhorton/agentic-engineering.git
gemini extensions install ./agentic-engineering      # local path; asks you to trust the folder
# or project skills:
./agentic-engineering/install.sh --project --target gemini   # .gemini/skills
# or the shared folder:
./agentic-engineering/install.sh --project --target agents    # .agents/skills, also read by Gemini
```

`/skills list` (in a session) or `gemini skills list` shows what was discovered. `/skills link --scope workspace` can link a local skills directory into the project.

### OpenCode

Official CLI: [`@opencode/cli`](https://opencode.ai/docs/cli/commands) (`npm install -g @opencode/cli`). Skills are discovered from `~/.config/opencode/skills` and `.opencode/skills`, plus the compatibility folders `~/.agents/skills`, `~/.claude/skills`, `.agents/skills`, and `.claude/skills`. See [OpenCode skills](https://opencode.ai/docs/skills).

```bash
# user-scope
./install.sh --target opencode
npx skills add saadiqhorton/agentic-engineering -a opencode -g -y

# project-scope
./install.sh --project --target opencode
npx skills add saadiqhorton/agentic-engineering -a opencode -y
```

To list what OpenCode loaded, start the background service and call the official [`GET /api/skill`](https://opencode.ai/docs/api) route (`skill.list`):

```bash
opencode service start
opencode api GET /api/skill
```

`opencode api --standalone GET /api/skill` is also documented, but on 2.4.2 a first call can return an empty `data` list if skills have not finished loading. Start the service and retry, or wait and call again.

### Pi

[Pi](https://pi.dev/) is Mario Zechner's coding agent (docs at [docs.pi.dev](https://docs.pi.dev/latest/skills)). The current npm package is [`@earendil-works/pi-coding-agent`](https://www.npmjs.com/package/@earendil-works/pi-coding-agent) (`npm install -g --ignore-scripts @earendil-works/pi-coding-agent`). The earlier `@mariozechner/pi-coding-agent` package is deprecated in favor of that one (Pi moved to Earendil on 7 May 2026).

This repo is a [Pi package](https://docs.pi.dev/latest/packages): `package.json` declares `"keywords": ["pi-package"]` and `"pi": { "skills": ["./skills"] }`. (Without the `pi` key, Pi would still auto-discover a conventional `skills/` directory.)

```bash
# user-scope (writes ~/.pi/agent/settings.json)
pi install git:github.com/saadiqhorton/agentic-engineering
# pin a release tag: pi install git:github.com/saadiqhorton/agentic-engineering@v0.3.0
# or from a clone:     pi install ./agentic-engineering

# project-scope (writes .pi/settings.json; loaded after project trust)
pi install -l git:github.com/saadiqhorton/agentic-engineering
# or
./install.sh --project --target pi    # copies into .pi/skills/

pi list
```

Pi also loads skills copied into `~/.pi/agent/skills/` (user) or `.pi/skills/` (project), and the shared Agent Skills folders `~/.agents/skills/` and `.agents/skills/`. `./install.sh --target pi` uses those official folders. Invoke a skill with `/skill:spec-grill`. `npx skills add saadiqhorton/agentic-engineering -a pi -y` installs to project `.agents/skills/`.

### Windsurf, Cline, Amp, Goose, Kiro

These all use the Agent Skills folder layout; copy `skills/<name>/` into the folder in the table above, or run `./install.sh`. Extra detail from each agent's docs:

- **Windsurf / Devin Local** official project folder is `.devin/skills/`; it also reads `.agents/skills/` and the legacy `.windsurf/skills/`. User folder is `~/.config/devin/skills/` (and `~/.agents/skills/`). Invoke with `@spec-grill` or `/skill-name`. [Docs](https://docs.windsurf.com/windsurf/cascade/skills).
- **Cline** official skill folders are `.cline/skills/`, `.clinerules/skills/`, or `.claude/skills/` (project) and `~/.cline/skills/` (user). The Cline CLI's `cline skill` command is a wrapper around `npx skills` and installs to project `.agents/skills/` by default: `cline skill add saadiqhorton/agentic-engineering -y`, then `cline skill list`. Pass the skills-CLI `-g` flag for user-scope. Invoke with `/spec-grill`. [Docs](https://docs.cline.bot/customization/skills).
- **Amp** `amp skill add <repo>` installs project skills to `.agents/skills/`; add `--global` for `~/.config/agents/skills/`. `amp skill list` shows what it found. The CLI starts a device login if no Amp API key is configured. [Docs](https://ampcode.com/docs/customize/skills).
- **Goose** recommends `~/.agents/skills/` (global) and `.agents/skills/` (project); `goose skills list` shows what it found. [Docs](https://goose-docs.ai/docs/guides/context-engineering/using-skills/).
- **Kiro** project folder is `.kiro/skills/`; user folder is `~/.kiro/skills/`. Invoke with `/spec-grill`. Custom Kiro agents do not load skills by default; add `skill://.kiro/skills/*/SKILL.md` to the agent's `resources`. The Kiro CLI has no skill-list command; `kiro-cli agent list` and chat require `kiro-cli login`. [Docs](https://kiro.dev/docs/skills/).

### Roo Code

Roo Code supported Agent Skills (`.roo/skills`, `.agents/skills`), but the project announced on April 21, 2026 that it would shut down, and the extension, Cloud, and Router were shut down on May 15, 2026 (the extension repository was archived). See the [sunset notice](https://github.com/RooCodeInc/Roo-Code-Docs/blob/main/docs/sunset.md). It is not a supported target here.

### Agents without skills support

If a tool has no `SKILL.md` support, the closest portable mechanism is `AGENTS.md`. `assets/AGENTS.md` is a template you can copy to a project root, and most coding agents read `AGENTS.md`. You lose the on-demand skills, so run the loop by pasting the relevant `skills/<name>/SKILL.md` into the chat.

## How the skills find their templates

The skills read templates (`state.md`, `AGENTS.md`, `.agentic/config.md`, the `spec/` stubs, the ticket template, the adopt merge block). Each skill carries the files it needs in its own `assets/` folder, so a skill still works when installed on its own through `npx skills`, `gh skill`, or a plain folder copy. The canonical copies live in the top-level [`assets/`](assets/); `scripts/sync-skill-assets.sh` copies them into each skill and CI fails if they drift.

## Repository layout

```text
.
├── plugin.json                     # Agent Plugins 1.0.0 manifest (portable; Codex, Cursor, others)
├── package.json                    # Pi package manifest (`pi.skills`, `pi-package` keyword)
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

Checked on 2026-11-28 against this repo during the v0.3.0 release (before the `v0.3.0` tag existed). User-scope checks used a clean home directory. Project-scope checks used a temporary git repo and a separate empty `$HOME`, so the harness could only see the project folders (plus its own built-ins). CLIs: Claude Code 2.1.332, Codex CLI 0.172.0, Gemini CLI 0.71.1, OpenCode 2.4.2 (`@opencode/cli`), Pi 1.7.0 (`@earendil-works/pi-coding-agent`), Goose 1.61.1, Cline 3.0.76, GitHub Copilot CLI 1.0.117, Amp 0.0.1795881634-gdb9f00, Kiro CLI 3.7.1, `npx skills` 1.9.1, `gh` 2.103.0, Cursor CLI 2026.11.22-e9042b2.

| Agent | User-scope | Project-scope |
| --- | --- | --- |
| Claude Code | **Verified:** `claude plugin validate .`, marketplace add, plugin install, and the one-step `claude plugin install agentic-engineering --marketplace saadiqhorton/agentic-engineering` (`claude plugin list` shows `agentic-engineering@saadiqhorton-plugins` 0.3.0 enabled). A copy into `~/.claude/skills` and `claude --plugin-dir <clone>` each listed all 7 in the `init` event (`--plugin-dir` names them `agentic-engineering:<skill>`). | **Verified:** `./install.sh --project --target claude` writes all 7 skills to `.claude/skills/`. `claude -p ... --output-format stream-json --verbose` emits a `system`/`init` event whose `skills` list (read from an empty `$HOME`, no login, no model call) contained all 7. The same check with skills only in `.agents/skills/` listed none of them, so Claude Code does not read `.agents/skills/`. |
| OpenAI Codex | **Verified:** `codex plugin marketplace add`, `codex plugin add`, `codex plugin list` (installed, enabled, 0.3.0). `app-server` `skills/list` then showed `agentic-engineering:<skill>` for all 7, and a copy into `~/.agents/skills` listed all 7 at `scope: "user"`. Skill invocation inside a model session not tried. | **Verified:** `./install.sh --project --target agents` writes all 7 skills to `.agents/skills/`. `codex app-server` (no login needed) answered a `skills/list` request with all 7 at `scope: "repo"`. Skills only in `.claude/skills/` were not listed. The same folder was discovered by Goose, Gemini CLI, `npx skills`, and `gh skill list` (below). |
| OpenCode | **Verified:** skills copied to `~/.config/opencode/skills`; after `opencode service start`, `opencode api GET /api/skill` listed all 7 (plus built-ins). A first `opencode api --standalone GET /api/skill` can return an empty list before skills finish loading. | **Verified:** skills copied only to `.opencode/skills/` (empty home). `opencode serve` in that repo, then `opencode api --server … GET /api/skill`, listed all 7 from `.opencode/skills/` (plus built-ins). The first request can be empty; the second succeeded after skills loaded. |
| Pi | **Verified:** `pi install` of a local path and of a git URL pinned to this release; `pi list` showed the package; `pi --mode rpc` `get_commands` listed `skill:adopt-project` through `skill:ticket-sync` (7/7). The same 7 appeared after a copy into `~/.pi/agent/skills` and `~/.agents/skills`. | **Verified:** `./install.sh --project --target pi` into `.pi/skills/`; `pi --mode rpc --approve` `get_commands` listed all 7 with paths under the project `.pi/skills/` folder (empty home). `pi install -l` of a local clone wrote `.pi/settings.json` only (no user settings file) and `get_commands` listed the same 7 after project trust (`--approve`). |
| GitHub Copilot CLI | **Verified:** skills copied to `~/.copilot/skills`; `copilot skill list --json` listed all 7 (plus built-in Copilot skills). No login was required for listing. | **Verified:** `./install.sh --project --target copilot` writes to the official `.github/skills/` folder (not `.copilot/skills`). `copilot skill list --json` listed all 7 with `"source": "project"` and paths under `.github/skills/` (empty home; only Copilot's own built-ins lived under that home cache). |
| Goose | **Verified:** skills copied to `~/.agents/skills`; `goose skills list` listed all 7 (plus built-ins). No model key was required. | **Verified:** the same command, from a temp repo with skills only in `.agents/skills/` and an empty home, listed all 7 with paths under the project `.agents/skills/` folder (plus built-ins). |
| Cline CLI | **Verified:** `cline skill add` (wraps `npx skills`) installed all 7 into project `.agents/skills`; `cline skill list` showed them. A copy into `~/.cline/skills` (the path in Cline's own docs) was not visible to `cline skill list -g`, which uses the skills-CLI paths. The Cline IDE itself was not opened. | **Partial.** `./install.sh --project --target cline` writes all 7 to the official `.cline/skills/` folder. `cline skill list` does **not** list that folder (it wraps `npx skills`, which looks at `.agents/skills/`). In a repo that has `.agents/skills/`, `cline skill list` listed all 7 from that shared folder. Discovery of `.cline/skills/` by the Cline IDE was not run (documented only). |
| Gemini CLI | **Verified** for local-path `gemini extensions install` (extension enabled, all 7 skills listed). Git-URL extension install fails on the 0.71.1 bug above, so that path is documented but not verified. | **Verified:** `./install.sh --project --target gemini` into `.gemini/skills/` only (no `.agents/skills`). `gemini skills list` with `GEMINI_CLI_TRUST_WORKSPACE=true` listed all 7 from `.gemini/skills/`. Without workspace trust, Gemini skipped project skills ("untrusted folder"). The shared `.agents/skills/` folder is also discovered (and takes precedence over `.gemini/skills/` when both exist, per Gemini's docs). |
| Skills via `npx skills` | **Verified:** `--list` and install for Claude Code, Codex, Cursor, Cline, Kiro CLI, OpenCode, and Pi (skill folders and bundled `assets/` copied). `-g` is user-scope. | **Verified:** default `npx skills list` in a temp repo listed all 7 from `./.agents/skills/` (empty home). Default `npx skills add` is project-scope; `-g` is required for user-scope. |
| Skills via `gh skill` | **Verified:** `gh skill install ... --all` into a folder (7 skills). | **Verified:** `gh skill list --scope project` in a temp repo listed all 7 (mapped onto the agents that share those project folders). `gh skill list --scope user` with the empty home listed none of them. `gh skill install` defaults to `--scope project`. |
| `install.sh` | **Verified:** dry run, install, skip-existing, `--force`, `--help`, user-scope detection (each agent marker maps to its own folder only), `--ref` with a branch name and a full commit SHA (a bogus ref exits non-zero and installs nothing), `AGENTIC_ENGINEERING_REF` / `AGENTIC_ENGINEERING_REPO` (the `--ref` flag wins over the env var), `HOME` as the user-scope root, and the real `curl -fsSL …/install.sh \| bash -s -- … --ref <commit>` form for `--project`, `--list`, `--dry-run --scope project --target all`, `--force`, and user-scope `--target opencode`. Piped with git hidden from `PATH` it downloads a GitHub tarball (`curl` or `wget`, plus `tar`) and installs; a bad `--ref` exits non-zero with HTTP 404 and writes nothing. A 68-case path matrix (11 targets × user/project) matched the tables above. | **Verified:** `--project` (optional DIR, default cwd), `--scope user|project` (later flag wins), `--project --list` paths, `--dry-run --project --target all` (creates nothing), `--project --target all` writes the official folders including `.github/skills`, `.cursor/skills`, `.gemini/skills`, `.devin/skills`, `.pi/skills`, `.opencode/skills` (7 skills each) and does **not** write `.copilot/skills` or legacy `.windsurf/skills`. Default `--project` with no `--target` writes only `.agents/skills`. A piped `cat install.sh | bash -s -- --project --target claude --target copilot --ref <commit>` installed those official project folders (CI uses `AE_TEST_REF`, the commit under test). `scripts/test-install.sh` covers these path and flag checks in CI. |
| Amp | **Blocked.** Amp CLI 0.0.1795881634-gdb9f00 is installed. `amp skill add` and `amp skill list` both start a device-login flow ("No API key found") and wait on a browser confirmation. Skill discovery was not reached. Project skills still install to `.agents/skills/` via `./install.sh --project --target amp` (or `--target agents`). | **Blocked** for discovery, same login wall, from a project directory with an empty home. |
| Kiro CLI | **Blocked** for discovery. Kiro CLI 3.7.1 is installed and skills were copied to `~/.kiro/skills`. The CLI has no skill-list command; `kiro-cli agent list` and chat require `kiro-cli login`. | **Install verified, discovery blocked.** `./install.sh --project --target kiro` writes all 7 to `.kiro/skills/`. `kiro-cli whoami` / `agent list` still require login; there is no skill-list command. |
| Cursor, Windsurf / Devin Local | **Partly verified.** Cursor CLI 2026.11.22 installs from `https://cursor.com/install` (provides both `agent` and `cursor-agent`); its bundled code references `~/.cursor/skills` and the compatibility folders `.claude`, `.codex`, `.agents` skills. It has no skill-list command, and `agent plugin marketplace add` and skill discovery need `agent login`. Windsurf/Devin Local and the Cursor app were not run; their paths come from the linked official docs. | **Install verified, discovery documented only.** `./install.sh --project --target cursor` writes `.cursor/skills/`; `--target windsurf` writes `.devin/skills/` (current official Windsurf/Devin Local project path; legacy `.windsurf/skills/` is still read, but the installer uses `.devin/skills/`). Neither app was opened. Cursor also reads `.agents/skills/`, which was discovered by other CLIs above. |

None of the agents above were run end to end on a coding task; verification covers install and discovery, not model behavior.

## Development

```bash
pip install skills-ref jsonschema pyyaml
python scripts/test-validate.py                 # validate.py helper tests
python scripts/validate.py                      # skills, manifests, versions, bundled assets
for d in skills/*/; do agentskills validate "$d"; done
scripts/sync-skill-assets.sh                    # after editing anything in assets/
scripts/test-install.sh                         # install.sh flags and official project/user paths
AE_TEST_REF=<your-branch> scripts/test-install.sh   # same, while the branch is not on main yet
claude plugin validate .                        # needs Claude Code
```

Releasing is documented in [RELEASING.md](RELEASING.md). For v0.3.0, tag the merge commit on `main` (`git tag -a v0.3.0 … && git push origin v0.3.0`), not a pre-merge branch head. Later releases: bump `version` in the manifests listed there, add a `## [x.y.z]` entry to `CHANGELOG.md`, run `scripts/validate.py` (CI checks they all match), merge, then tag the merge commit.

## Credits

- Workflow adapted from Manware's video [You can learn 80% of AI coding in 11 mins bro](https://www.youtube.com/watch?v=ClenBA8FvVs). The video also recommends Anthropic's Frontend Design skill as a separate install for non-generic UI; it is not vendored here. Don't install a huge pile of extra skills next to this one: his warning is that too many skills choke the context window.
- Ticket-backend design informed by [mattpocock/skills](https://github.com/mattpocock/skills).
- Formats: [Agent Skills](https://agentskills.io/specification), [Agent Plugins](https://agent-plugins.org).

Licensed under the [MIT License](LICENSE).
