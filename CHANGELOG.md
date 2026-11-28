# Changelog

All notable changes to this project are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project uses
[Semantic Versioning](https://semver.org/).

## [0.3.0] - 2026-11-28

First public release.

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
  of detected agents (targets: agents, claude, cline, kiro, opencode, pi, amp,
  copilot). `install.sh` accepts `--dry-run`, `--force`, `--target`, `--project`,
  `--ref`, `--list`, and `--help`; it can also be piped from GitHub
  (`curl …/install.sh | bash -s -- <flags>`). `--help` prints the same options,
  defaults, paths, and examples as the README.
- CI that validates every `SKILL.md`, the JSON manifests (including the Pi
  package.json), version consistency, and `install.sh --help` / dry-run.

### Changed
- Each skill bundles the templates it reads in its own `assets/` folder, so a skill
  keeps working when installed by itself (`npx skills add`, `~/.claude/skills`,
  `.agents/skills`, and similar). `scripts/sync-skill-assets.sh` keeps the copies in
  sync with the canonical `assets/` folder.
