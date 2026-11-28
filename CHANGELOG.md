# Changelog

All notable changes to this project are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project uses
[Semantic Versioning](https://semver.org/).

## [0.3.0] - 2026-11-28

First public release. The `v0.3.0` git tag is created at the merge commit onto
`main`, not on a pre-merge branch head; see [RELEASING.md](RELEASING.md).

### Added
- Skills: `spec-grill`, `design-principles`, `create-plan`, `implement`, `review-code`
  (the research → spec → plan → implement → review loop adapted from Manware's video).
- `adopt-project`: bring a repo that did not start with this workflow onto the loop
  without overwriting existing docs, tickets, style, or commands.
- Pluggable ticket backends (`local`, `linear`, `github`) chosen once in
  `.agentic/config.md`, plus the `ticket-sync` skill to move tickets between backends.
- Install support: Agent Plugins `plugin.json`, Claude Code plugin + marketplace,
  Cursor plugin, Gemini CLI extension, Codex marketplace entry, a Pi package
  manifest in `package.json` (`pi.skills`, `pi-package` keyword), and an
  `install.sh` that copies the skills into user-level or project skill folders
  of detected agents (targets: agents, claude, cursor, cline, kiro, opencode,
  pi, amp, copilot, gemini, windsurf). `install.sh` accepts `--dry-run`,
  `--force`, `--target` (including `all`), `--project [DIR]` (DIR defaults to
  the current working directory), `--scope user|project`, `--ref`, `--list`,
  and `--help`; it can also be piped from GitHub
  (`curl …/install.sh | bash -s -- <flags>`). The default remains user-scope
  when neither `--project` nor `--scope project` is passed. `--help` prints
  the same options, defaults, paths, and examples as the README. Project-scope
  paths follow each harness's official docs, including Copilot's
  `DIR/.github/skills`, Cursor's `DIR/.cursor/skills`, Gemini CLI's
  `DIR/.gemini/skills`, and Windsurf/Devin's `DIR/.devin/skills`.
- CI that validates every `SKILL.md`, the JSON manifests (including the Pi
  package.json), version consistency, and `install.sh` help, dry-run, and
  project-scope path tests (`scripts/test-install.sh`).

### Fixed
- Install and Pi examples pin the `v0.3.0` tag (`--ref v0.3.0`, `@v0.3.0`) instead
  of the throwaway `publish-v0.3.0` branch, which would 404 after the branch is
  deleted.
- `install.sh` tarball downloads use `curl --proto '=https' --proto-redir '=https'`
  (and `wget --https-only` when that flag is supported) so a redirect cannot
  downgrade to http.
- `scripts/validate.py` reports a clean FAIL when a manifest is valid JSON but
  not an object, instead of raising `AttributeError`.
- `adopt-project` includes `.agentic/config.md` (created or updated in step 3b)
  in the adoption commit list so the chosen ticket backend is tracked.
- `install.sh` downloads a GitHub tarball with `curl` (or `wget`) and `tar` when
  piped or when `--ref` is set, instead of running `git clone`. `git` is not
  required. `AGENTIC_ENGINEERING_REPO` accepts a GitHub `https` URL or `owner/repo`.
  A missing ref returns a clear error (HTTP 404) and installs nothing.
- User-scope auto-detection no longer writes the shared `~/.agents/skills` when only
  Cursor, Gemini CLI, or Windsurf/Devin is detected (it duplicated skills and made
  Gemini report skill conflicts); those agents now get only their own folder. Detection
  also checks `cursor-agent` instead of the generic `agent` command name.
- Gemini CLI version note: git-URL `extensions install` failing was reproduced on 0.71.1;
  issue #30416 itself documents `extensions update` on 0.70.0.
- Roo Code note now gives the real dates (announced April 21, 2026; shut down May 15, 2026).
- Linear MCP hint: the maintainer comment in linear/linear#1049 only confirms the
  `update_issue` to `save_issue` rename; the create behavior is a community report.

### Changed
- Each skill bundles the templates it reads in its own `assets/` folder, so a skill
  keeps working when installed by itself (`npx skills add`, `~/.claude/skills`,
  `.agents/skills`, and similar). `scripts/sync-skill-assets.sh` keeps the copies in
  sync with the canonical `assets/` folder.
