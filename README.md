# agentic-engineering

Reusable [Agent Skills](https://agentskills.io/specification) for the research → spec → plan → implement → review loop — including adopting existing repos, post-launch fix phases, and optional Linear or GitHub tickets.

## Install

```bash
curl -fsSL https://raw.githubusercontent.com/saadiqhorton/agentic-engineering/main/install.sh | bash
```

Installs into detected agents under your home directory. Needs `curl` or `wget`, and `tar`. `git` is not required.

For the current project (recommended in a coding repo; commit the skill folders):

```bash
curl -fsSL https://raw.githubusercontent.com/saadiqhorton/agentic-engineering/main/install.sh | bash -s -- --project
```

That writes `.agents/skills/` by default. Prefer a specific agent folder with `--target` (for example `--target claude`). Run `bash -s -- --help` for all flags.

Alternatives: [`npx skills add saadiqhorton/agentic-engineering`](https://github.com/vercel-labs/skills) (Node 22.20+), or `gh skill install saadiqhorton/agentic-engineering --all --agent <agent>`.

## What you get

Eight skills. Plugin-managed project state lives under **`.agentic/`** (commit it). Root **`AGENTS.md`** stays at the repo root so harnesses find it.

```text
AGENTS.md
.agentic/
  config.md                 # local | linear | github
  state.md                  # ledger + Active phase
  spec/                     # product specs
  implementation-plan.md    # optional
  phases/
    02-post-launch-fixes/   # later passes (NN-kebab-slug, no spaces)
      spec/
      state.md
      implementation-plan.md
```

| Skill | Role |
| --- | --- |
| `spec-grill` | New idea → interview, then `.agentic/spec/` + root `AGENTS.md` |
| `adopt-project` | Existing repo → `.agentic/` baseline; offers migration from legacy layouts |
| `design-principles` | Reference images / UI → `.agentic/spec/06-ui-design.md` |
| `create-plan` | Plan + vertical-slice tickets in `.agentic/` (explicit invoke) |
| `implement` | Next unblocked ticket in the **Active phase** (explicit invoke) |
| `review-code` | Review tickets awaiting review, check UI by hand before tests, and report findings for `implement` |
| `fix-issues` | Observed bugs → new `.agentic/phases/NN-slug/` phase |
| `ticket-sync` | Move tickets between `local`, `linear`, and `github` |

Adapted from Manware's [11-minute agentic coding video](https://www.youtube.com/watch?v=ClenBA8FvVs). Skill bodies follow what the video said and showed; file bodies and the exact post-launch fix prompt the camera never captured are not invented as his.

## Usage

How you invoke a skill depends on the agent (`/name`, `/agentic-engineering:name`, `$name`, `@name`, …). Run each step in a **new chat session**.

**New project**

```text
/spec-grill
/design-principles   # optional, when there is a UI
/create-plan
/implement           # fresh session
/review-code         # fresh session; repeat with implement until done
```

**Existing project** — do not run `spec-grill` as greenfield:

```text
/adopt-project
/review-code         # baseline the existing suite first
/implement
```

**After launch / observed bugs** — new phase folder under `.agentic/phases/`, same loop:

```text
/fix-issues         # .agentic/phases/02-post-launch-fixes/
/implement           # fresh session (Active phase ledger)
/review-code         # hands-on UI check first, then regressions and repo checks
```

Tickets default to `local` (`.agentic/state.md`). Choose `linear` or `github` once in `.agentic/config.md` (see [`assets/ticket-backends.md`](assets/ticket-backends.md)).

## Per-agent install

Every harness below has **user-scope** (home directory) and **project-scope** (repo-local) options. Prefer project-scope for shared coding work and commit the skill folders (and `skills-lock.json` if `npx skills` wrote one). Installs track `main`.

Which of these were run against this repo, and which are blocked or documented-only, is in [VERIFICATION.md](VERIFICATION.md).

| Agent | User-scope | Project-scope | Notes |
| --- | --- | --- | --- |
| Claude Code | `claude plugin marketplace add saadiqhorton/agentic-engineering` then `claude plugin install agentic-engineering@saadiqhorton-plugins`, or `~/.claude/skills/` | `.claude/skills/` or `--project --target claude` | Invoke `/agentic-engineering:spec-grill`. [plugins](https://code.claude.com/docs/en/plugins) · [skills](https://code.claude.com/docs/en/skills) |
| OpenAI Codex | marketplace add + `codex plugin add agentic-engineering@saadiqhorton-plugins`, or `~/.agents/skills/` | `.agents/skills/` or `--project --target agents` | Invoke `$spec-grill`. [plugins](https://developers.openai.com/plugins/build/plugins) · [skills](https://developers.openai.com/plugins/build/skills) |
| Cursor | `~/.cursor/skills/` or `~/.agents/skills/` | `.cursor/skills/` / `.agents/skills/` or `--project --target cursor` | Type `/spec-grill` in Agent chat. [skills](https://cursor.com/docs/skills) · [plugins](https://cursor.com/docs/plugins) |
| GitHub Copilot | `gh skill install … --scope user` or `--target copilot` → `~/.copilot/skills/` | `gh skill install …` or `--project --target copilot` → `.github/skills/` | [agent skills](https://docs.github.com/en/copilot/concepts/customizations/agent-skills) · [`gh skill`](https://cli.github.com/manual/gh_skill_install) |
| Gemini CLI | Prefer local-path extension install (git-URL install is broken on 0.71.x); or `~/.gemini/skills/` | `--project --target gemini` → `.gemini/skills/`; project skills need a trusted workspace | [extensions](https://geminicli.com/docs/extensions/) · [skills](https://geminicli.com/docs/cli/skills/) · [#30416](https://github.com/google-gemini/gemini-cli/issues/30416) |
| OpenCode | `--target opencode` → `~/.config/opencode/skills/` | `--project --target opencode` → `.opencode/skills/` | [skills](https://opencode.ai/docs/skills) |
| Pi | `pi install git:github.com/saadiqhorton/agentic-engineering` or `~/.pi/agent/skills/` | `pi install -l …` or `--project --target pi` → `.pi/skills/` | Invoke `/skill:spec-grill`. [skills](https://docs.pi.dev/latest/skills) · [packages](https://docs.pi.dev/latest/packages) |
| Windsurf / Devin | `~/.config/devin/skills/` or `~/.agents/skills/` | `.devin/skills/` or `--project --target windsurf` (legacy `.windsurf/skills/` still read) | [skills](https://docs.windsurf.com/windsurf/cascade/skills) |
| Cline | `~/.cline/skills/` or `npx skills … -a cline -g` | `.cline/skills/` or `--project --target cline`; Cline CLI lists `.agents/skills/` | [skills](https://docs.cline.bot/customization/skills) |
| Amp | `amp skill add … --global` → `~/.config/agents/skills/` (needs Amp login) | `amp skill add …` or `--project --target amp` → `.agents/skills/` | [skills](https://ampcode.com/docs/customize/skills) |
| Goose | `~/.agents/skills/` or `--target agents` | `.agents/skills/` or `--project --target agents` | [skills](https://goose-docs.ai/docs/guides/context-engineering/using-skills/) |
| Kiro | `~/.kiro/skills/` | `.kiro/skills/` or `--project --target kiro` | [skills](https://kiro.dev/docs/skills/) |
| Anything else | `npx skills add … -g` or `gh skill install … --scope user` | `npx skills add …` or `gh skill install …` | [`vercel-labs/skills`](https://github.com/vercel-labs/skills) |

<details>
<summary>More install detail (Claude, Codex, Gemini, Pi, …)</summary>

### Claude Code

```bash
claude plugin marketplace add saadiqhorton/agentic-engineering
claude plugin install agentic-engineering@saadiqhorton-plugins
```

On Claude Code 2.1.275+: `claude plugin install agentic-engineering --marketplace saadiqhorton/agentic-engineering`. Try without installing: `claude --plugin-dir /path/to/clone`.

### OpenAI Codex

```bash
codex plugin marketplace add saadiqhorton/agentic-engineering
codex plugin add agentic-engineering@saadiqhorton-plugins
```

### GitHub Copilot

```bash
gh skill install saadiqhorton/agentic-engineering --all --agent github-copilot          # project → .github/skills
gh skill install saadiqhorton/agentic-engineering --all --agent github-copilot --scope user
```

### Gemini CLI

Git-URL `gemini extensions install` fails on 0.71.x ([#30416](https://github.com/google-gemini/gemini-cli/issues/30416)). Use a local clone, or skip the extension and install skills:

```bash
git clone https://github.com/saadiqhorton/agentic-engineering.git
gemini extensions install ./agentic-engineering   # asks you to trust the folder
# or
./agentic-engineering/install.sh --project --target gemini
```

Project skills are skipped in untrusted workspaces (`GEMINI_CLI_TRUST_WORKSPACE=true` or trust the folder).

### Pi

```bash
pi install git:github.com/saadiqhorton/agentic-engineering      # user
pi install -l git:github.com/saadiqhorton/agentic-engineering   # project (after trust)
```

### Windsurf, Cline, Amp, Goose, Kiro

Copy `skills/<name>/` into the paths in the table, or use `install.sh --target …`. Cline CLI's `cline skill add` wraps `npx skills` and installs to project `.agents/skills/` by default. Amp CLI prompts for login when no API key is set. Kiro custom agents need `skill://.kiro/skills/*/SKILL.md` in `resources`.

### Agents without skills support

Copy [`assets/AGENTS.md`](assets/AGENTS.md) to the project root and paste the relevant `skills/<name>/SKILL.md` into chat when you need a step.

</details>

## Advanced: `install.sh` options

From a clone, `./install.sh` uses the sibling `skills/` folder. Piped installs download a tarball of `main`. Existing skill folders are skipped unless you pass `--force`. Default without `--project` is user-scope (`$HOME`).

| Option | Default | Description |
| --- | --- | --- |
| `-h`, `--help` | — | Show help (same options, paths, examples). |
| `--dry-run` | off | Print what would be installed; change nothing. |
| `--force` | off | Replace an existing skill folder. |
| `--target NAME` | detected agents, or `agents` with `--project` | Install only this target (repeatable): `agents`, `claude`, `cursor`, `cline`, `kiro`, `opencode`, `pi`, `amp`, `copilot`, `gemini`, `windsurf`, or `all`. |
| `--project [DIR]` | unset (user-scope) | Project-scope into `DIR` (default: cwd). Same as `--scope project`. |
| `--scope SCOPE` | `user` | `user` or `project`. Later flags win. |
| `--ref REF` | unset; download default `main` | Optional. Pin a branch or commit (tarball). From a clone, `--ref` still downloads that ref instead of using sibling `skills/`. Also `AGENTIC_ENGINEERING_REF`. |
| `--list` | off | Print targets and folders, then exit. |

| Variable | Default |
| --- | --- |
| `HOME` | user-scope root (required for user-scope; `--project` works without it) |
| `AGENTIC_ENGINEERING_REPO` | `https://github.com/saadiqhorton/agentic-engineering.git` (`https` URL or `owner/repo`) |
| `AGENTIC_ENGINEERING_REF` | unset; same as `--ref` (flag wins) |

| Target | User-scope | Project-scope |
| --- | --- | --- |
| `agents` | `~/.agents/skills` | `DIR/.agents/skills` |
| `claude` | `~/.claude/skills` | `DIR/.claude/skills` |
| `cursor` | `~/.cursor/skills` | `DIR/.cursor/skills` |
| `cline` | `~/.cline/skills` | `DIR/.cline/skills` |
| `kiro` | `~/.kiro/skills` | `DIR/.kiro/skills` |
| `opencode` | `~/.config/opencode/skills` | `DIR/.opencode/skills` |
| `pi` | `~/.pi/agent/skills` | `DIR/.pi/skills` |
| `amp` | `~/.config/agents/skills` | `DIR/.agents/skills` |
| `copilot` | `~/.copilot/skills` | `DIR/.github/skills` |
| `gemini` | `~/.gemini/skills` | `DIR/.gemini/skills` |
| `windsurf` | `~/.config/devin/skills` | `DIR/.devin/skills` |

With `--project` and no `--target`, only `DIR/.agents/skills` is written. Overlapping targets that resolve to the same folder install once.

Each skill bundles the templates it needs under `skills/<name>/assets/`. Canonical copies live in [`assets/`](assets/); `scripts/sync-skill-assets.sh` keeps them in sync.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for validation, asset sync, and release version bumps. Harness verification status (verified / blocked / documented-only) is in [VERIFICATION.md](VERIFICATION.md).

## Credits

- Workflow adapted from Manware's [You can learn 80% of AI coding in 11 mins bro](https://www.youtube.com/watch?v=ClenBA8FvVs). Anthropic's Frontend Design skill is a separate optional install; too many skills choke the context window.
- Ticket-backend design informed by [mattpocock/skills](https://github.com/mattpocock/skills).
- Formats: [Agent Skills](https://agentskills.io/specification), [Agent Plugins](https://agent-plugins.org).

## License

[MIT](LICENSE)
