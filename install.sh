#!/usr/bin/env bash
# Install the agentic-engineering skills into the skill folders of your coding agents.
# Each skills/<name>/ folder is self-contained (SKILL.md plus the templates it reads).
# Safe to re-run: existing skill folders are skipped unless you pass --force.
set -euo pipefail

DEFAULT_REPO="https://github.com/saadiqhorton/agentic-engineering.git"
DEFAULT_REF="main"
REPO="${AGENTIC_ENGINEERING_REPO:-$DEFAULT_REPO}"
REF="${AGENTIC_ENGINEERING_REF:-}"
DRY=0
FORCE=0
PROJECT=""
TARGETS=()
LIST=0
CLEANUP_DIRS=()

usage() {
  cat <<'HELP'
Install the agentic-engineering skills into the skill folders of your coding agents.

Usage:
  ./install.sh [options]
  curl -fsSL https://raw.githubusercontent.com/saadiqhorton/agentic-engineering/main/install.sh | bash -s -- [options]

When you run ./install.sh from a clone, the skills next to the script are used
unless you pass --ref, which fetches that git ref instead. When the script is
piped (curl | bash) and no local skills/ folder is available, the installer
clones the repo (see --ref and AGENTIC_ENGINEERING_REPO).

Options:

  Option            Default                         Description
  -h, --help        (prints help and exits)         Show this help and exit.
  --dry-run         off                             Print what would be installed;
                                                    change nothing.
  --force           off                             Replace a skill folder that
                                                    already exists. Without this
                                                    flag, existing folders are
                                                    skipped (safe to re-run).
  --target NAME     detected agents, or `agents`    Install only this target
                    when --project is set           (repeatable). Values: agents,
                                                    claude, cline, kiro, opencode,
                                                    pi, amp, copilot.
  --project DIR     unset (user-scope, $HOME)       Project-scope install into
                                                    DIR instead of your home
                                                    directory. See the path table.
  --ref REF         unset; when a clone is          Install skills from this git
                    required, main                  branch, tag, or commit. Also
                                                    settable with
                                                    AGENTIC_ENGINEERING_REF (the
                                                    flag wins if both are set).
  --list            off                             Print each target and the
                                                    folder it would use, then
                                                    exit. Honors --project.

Environment:

  Variable                      Default
  HOME                          your current home; user-scope installs go here
  AGENTIC_ENGINEERING_REPO      https://github.com/saadiqhorton/agentic-engineering.git
                                Git URL to clone when skills are not available
                                locally or when --ref is set
  AGENTIC_ENGINEERING_REF       unset; same as --ref, flag wins if both are set

Targets and install paths (user-scope, then project-scope with --project DIR):

  Target    User-scope path                Project-scope path (--project DIR)
  agents    ~/.agents/skills               DIR/.agents/skills
            Codex, Cursor, Copilot, OpenCode, Amp, Goose, Windsurf, Gemini CLI, Pi
  claude    ~/.claude/skills               DIR/.claude/skills
            Claude Code (also read by OpenCode, Amp, Goose)
  cline     ~/.cline/skills                DIR/.cline/skills
            Cline
  kiro      ~/.kiro/skills                 DIR/.kiro/skills
            Kiro
  opencode  ~/.config/opencode/skills      DIR/.opencode/skills
            OpenCode
  pi        ~/.pi/agent/skills             DIR/.pi/skills
            Pi (the user and project paths differ; this is intentional)
  amp       ~/.config/agents/skills        DIR/.agents/skills
            Amp
  copilot   ~/.copilot/skills              DIR/.copilot/skills
            GitHub Copilot (project-scope still uses DIR/.copilot/skills;
            Copilot also reads DIR/.agents/skills if you use --target agents)

Examples (local clone):
  ./install.sh
  ./install.sh --dry-run
  ./install.sh --dry-run --target opencode
  ./install.sh --project ~/code/my-app --target claude
  ./install.sh --ref publish-v0.3.0 --force
  ./install.sh --list
  ./install.sh --project ~/code/my-app --list

Examples (curl; flags go after bash -s --):
  curl -fsSL https://raw.githubusercontent.com/saadiqhorton/agentic-engineering/main/install.sh | bash -s -- --dry-run
  curl -fsSL https://raw.githubusercontent.com/saadiqhorton/agentic-engineering/main/install.sh | bash -s -- --dry-run --target opencode
  curl -fsSL https://raw.githubusercontent.com/saadiqhorton/agentic-engineering/main/install.sh | bash -s -- --project ~/code/my-app --target claude
  curl -fsSL https://raw.githubusercontent.com/saadiqhorton/agentic-engineering/publish-v0.3.0/install.sh | bash -s -- --ref publish-v0.3.0 --force
  curl -fsSL https://raw.githubusercontent.com/saadiqhorton/agentic-engineering/main/install.sh | bash -s -- --list
HELP
}

while [ $# -gt 0 ]; do
  case "$1" in
    --dry-run) DRY=1 ;;
    --force) FORCE=1 ;;
    --target)
      shift
      TARGETS+=("${1:?--target needs a value (agents|claude|cline|kiro|opencode|pi|amp|copilot)}")
      ;;
    --project)
      shift
      PROJECT="${1:?--project needs a directory}"
      ;;
    --ref)
      shift
      REF="${1:?--ref needs a branch, tag, or commit}"
      ;;
    --list) LIST=1 ;;
    -h|--help) usage; exit 0 ;;
    *)
      echo "unknown option: $1" >&2
      echo "Try --help for the full list of options." >&2
      exit 2
      ;;
  esac
  shift
done

dir_for() {
  local base
  if [ -n "${PROJECT}" ]; then
    base="$PROJECT"
  else
    base="$HOME"
  fi
  case "$1" in
    agents)   echo "$base/.agents/skills" ;;
    claude)   echo "$base/.claude/skills" ;;
    cline)    echo "$base/.cline/skills" ;;
    kiro)     echo "$base/.kiro/skills" ;;
    opencode)
      if [ -n "$PROJECT" ]; then echo "$base/.opencode/skills"
      else echo "$base/.config/opencode/skills"; fi ;;
    pi)
      if [ -n "$PROJECT" ]; then echo "$base/.pi/skills"
      else echo "$base/.pi/agent/skills"; fi ;;
    amp)
      if [ -n "$PROJECT" ]; then echo "$base/.agents/skills"
      else echo "$base/.config/agents/skills"; fi ;;
    copilot)  echo "$base/.copilot/skills" ;;
    *)
      echo "unknown target: $1 (use agents|claude|cline|kiro|opencode|pi|amp|copilot)" >&2
      return 1
      ;;
  esac
}

if [ "$LIST" = 1 ]; then
  for t in agents claude cline kiro opencode pi amp copilot; do
    printf '%-8s %s\n' "$t" "$(dir_for "$t")"
  done
  exit 0
fi

has() { command -v "$1" >/dev/null 2>&1; }

detect() {
  local found=()
  if has codex || has cursor || has agent || has goose || has gemini || has windsurf \
     || [ -d "$HOME/.codex" ] || [ -d "$HOME/.cursor" ] || [ -d "$HOME/.config/goose" ] || [ -d "$HOME/.gemini" ] \
     || [ -d "$HOME/.codeium/windsurf" ] || [ -d "$HOME/.agents" ]; then found+=(agents); fi
  if has claude || [ -d "$HOME/.claude" ]; then found+=(claude); fi
  if has cline || [ -d "$HOME/.cline" ]; then found+=(cline); fi
  if has kiro || has kiro-cli || [ -d "$HOME/.kiro" ]; then found+=(kiro); fi
  if has opencode || [ -d "$HOME/.config/opencode" ]; then found+=(opencode); fi
  if has pi || [ -d "$HOME/.pi" ]; then found+=(pi); fi
  if has amp || [ -d "$HOME/.config/amp" ] || [ -d "$HOME/.config/agents" ]; then found+=(amp); fi
  if has copilot || [ -d "$HOME/.copilot" ]; then found+=(copilot); fi
  printf '%s\n' "${found[@]:-}"
}

cleanup() {
  local d
  [ ${#CLEANUP_DIRS[@]} -eq 0 ] && return 0
  for d in "${CLEANUP_DIRS[@]}"; do
    [ -n "$d" ] && rm -rf "$d"
  done
  return 0
}
trap cleanup EXIT

# Resolve the skills/ folder to copy from.
script_dir=""
if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]}" ] && [ -r "${BASH_SOURCE[0]}" ]; then
  script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fi

fetch_repo() {
  local dest="$1" ref="$2"
  has git || { echo "git is required to fetch skills (install git, or run ./install.sh from a clone)." >&2; exit 1; }
  mkdir -p "$dest"
  if [ -n "$ref" ]; then
    echo "Fetching $REPO at ref $ref ..."
    if git clone --depth 1 --branch "$ref" "$REPO" "$dest" >/dev/null 2>&1; then
      return 0
    fi
    # Tags and branch names work with --branch; a raw commit SHA may not.
    rm -rf "$dest"
    mkdir -p "$dest"
    git clone --depth 1 "$REPO" "$dest" >/dev/null 2>&1 || git clone "$REPO" "$dest"
    git -C "$dest" fetch --depth 1 origin "$ref" >/dev/null
    git -C "$dest" checkout --detach FETCH_HEAD >/dev/null
  else
    echo "Fetching $REPO (default branch) ..."
    git clone --depth 1 "$REPO" "$dest" >/dev/null
  fi
}

SRC=""
if [ -n "$REF" ]; then
  work="$(mktemp -d "${TMPDIR:-/tmp}/agentic-engineering.XXXXXX")"
  CLEANUP_DIRS+=("$work")
  fetch_repo "$work" "$REF"
  SRC="$work/skills"
elif [ -n "$script_dir" ] && [ -d "$script_dir/skills" ]; then
  SRC="$script_dir/skills"
else
  work="$(mktemp -d "${TMPDIR:-/tmp}/agentic-engineering.XXXXXX")"
  CLEANUP_DIRS+=("$work")
  fetch_repo "$work" "${REF:-$DEFAULT_REF}"
  SRC="$work/skills"
fi

if [ ! -d "$SRC" ]; then
  echo "skills/ folder not found at $SRC" >&2
  exit 1
fi

if [ ${#TARGETS[@]} -eq 0 ]; then
  if [ -n "$PROJECT" ]; then
    TARGETS=(agents)
  else
    while IFS= read -r t; do
      [ -n "$t" ] && TARGETS+=("$t")
    done < <(detect)
  fi
fi
if [ ${#TARGETS[@]} -eq 0 ]; then
  echo "No supported agent detected. Re-run with --target agents|claude|cline|kiro|opencode|pi|amp|copilot (see --help)." >&2
  exit 1
fi

# Absolutize --project when the directory exists; otherwise keep it as given
# (mkdir -p will create dest folders).
if [ -n "$PROJECT" ] && [ -d "$PROJECT" ]; then
  PROJECT="$(cd "$PROJECT" && pwd)"
fi

installed=0
skipped=0
for t in "${TARGETS[@]}"; do
  dest="$(dir_for "$t")"
  echo "== $t -> $dest"
  for skill in "$SRC"/*/; do
    name="$(basename "$skill")"
    [ -f "$skill/SKILL.md" ] || continue
    target="$dest/$name"
    if [ -e "$target" ] && [ "$FORCE" -ne 1 ]; then
      echo "  skip    $name (exists; use --force to replace)"
      skipped=$((skipped + 1))
      continue
    fi
    if [ "$DRY" -eq 1 ]; then
      echo "  would install $name"
      continue
    fi
    mkdir -p "$dest"
    rm -rf "$target"
    cp -R "$skill" "$target"
    echo "  install $name"
    installed=$((installed + 1))
  done
done
if [ "$DRY" -eq 1 ]; then
  echo "(dry run: nothing was changed)"
else
  echo "done: $installed installed, $skipped skipped"
fi
