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
SCOPE="user"
TARGETS=()
LIST=0
CLEANUP_DIRS=()

ALL_TARGETS=(agents claude cursor cline kiro opencode pi amp copilot gemini windsurf)

usage() {
  cat <<'HELP'
Install the agentic-engineering skills into the skill folders of your coding agents.

Usage:
  ./install.sh [options]
  curl -fsSL https://raw.githubusercontent.com/saadiqhorton/agentic-engineering/main/install.sh | bash -s -- [options]

When you run ./install.sh from a clone, the skills next to the script are used.
When the script is piped (curl | bash) and no local skills/ folder is
available, the installer downloads a GitHub tarball of main (see
AGENTIC_ENGINEERING_REPO). That needs curl or wget, and tar;
git is not required.

Scope:
  The default is user-scope (folders under $HOME), which keeps existing
  behavior. Pass --project or --scope project to install into a repository
  instead of your home directory, so these skills are not copied into your
  global skills folder. When --project is given with no directory, the
  current working directory is used. Prefer project-scope inside a git repo,
  and commit the installed skill folders so the team shares them (do not
  gitignore them).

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
                    when project-scope is set       (repeatable). Values: agents,
                                                    claude, cursor, cline, kiro,
                                                    opencode, pi, amp, copilot,
                                                    gemini, windsurf, or `all`.
  --project [DIR]   unset (user-scope, $HOME)       Project-scope install into
                                                    DIR instead of your home
                                                    directory. DIR defaults to
                                                    the current working directory
                                                    when omitted. Same as
                                                    --scope project.
  --scope SCOPE     user                            `user` (home directory) or
                                                    `project` (repo-local). 
                                                    --project implies project.
  --ref REF         unset; when a download is       Optional. Pin a branch or
                    required, main                  commit, for example
                                                    `--ref <branch-or-commit>`
                                                    (downloaded as a tarball).
                                                    From a clone, --ref still
                                                    downloads that ref instead
                                                    of using the sibling
                                                    skills/ folder. Also
                                                    settable with
                                                    AGENTIC_ENGINEERING_REF (the
                                                    flag wins if both are set).
  --list            off                             Print each target and the
                                                    folder it would use, then
                                                    exit. Honors --project and
                                                    --scope.

Environment:

  Variable                      Default
  HOME                          your current home; user-scope installs go here
                                (required for user-scope; --project works without it)
  AGENTIC_ENGINEERING_REPO      https://github.com/saadiqhorton/agentic-engineering.git
                                GitHub repo (https URL or owner/repo) to
                                download from when skills are not available
                                locally or when --ref is set.
                                git is not required.
  AGENTIC_ENGINEERING_REF       unset; same as --ref, flag wins if both are set

Targets and install paths (user-scope, then project-scope with --project DIR):

  Target    User-scope path                Project-scope path (--project DIR)
  agents    ~/.agents/skills               DIR/.agents/skills
            Codex, Cursor, Copilot, OpenCode, Amp, Goose, Windsurf/Devin, Gemini CLI, Pi
  claude    ~/.claude/skills               DIR/.claude/skills
            Claude Code (also read by OpenCode, Amp, Goose, Cline, Cursor)
  cursor    ~/.cursor/skills               DIR/.cursor/skills
            Cursor (also reads .agents/skills)
  cline     ~/.cline/skills                DIR/.cline/skills
            Cline (also reads DIR/.clinerules/skills and DIR/.claude/skills)
  kiro      ~/.kiro/skills                 DIR/.kiro/skills
            Kiro
  opencode  ~/.config/opencode/skills      DIR/.opencode/skills
            OpenCode (also reads .agents/.claude compat folders)
  pi        ~/.pi/agent/skills             DIR/.pi/skills
            Pi (the user and project paths differ; this is intentional)
  amp       ~/.config/agents/skills        DIR/.agents/skills
            Amp (project path is the shared .agents/skills folder)
  copilot   ~/.copilot/skills              DIR/.github/skills
            GitHub Copilot (project path is the official .github/skills folder;
            Copilot also reads DIR/.agents/skills and DIR/.claude/skills)
  gemini    ~/.gemini/skills               DIR/.gemini/skills
            Gemini CLI (also reads .agents/skills)
  windsurf  ~/.config/devin/skills         DIR/.devin/skills
            Windsurf / Devin Local (also reads .agents/skills; legacy
            project path .windsurf/skills is still read)

Examples (local clone):
  ./install.sh
  ./install.sh --dry-run
  ./install.sh --dry-run --target opencode
  ./install.sh --project
  ./install.sh --project ~/code/my-app
  ./install.sh --project ~/code/my-app --target claude
  ./install.sh --scope project --target cursor --target copilot
  ./install.sh --project --target all
  ./install.sh --list
  ./install.sh --project --list

Examples (curl; flags go after bash -s --):
  curl -fsSL https://raw.githubusercontent.com/saadiqhorton/agentic-engineering/main/install.sh | bash -s -- --dry-run
  curl -fsSL https://raw.githubusercontent.com/saadiqhorton/agentic-engineering/main/install.sh | bash -s -- --dry-run --target opencode
  curl -fsSL https://raw.githubusercontent.com/saadiqhorton/agentic-engineering/main/install.sh | bash -s -- --project
  curl -fsSL https://raw.githubusercontent.com/saadiqhorton/agentic-engineering/main/install.sh | bash -s -- --project ~/code/my-app --target claude
  curl -fsSL https://raw.githubusercontent.com/saadiqhorton/agentic-engineering/main/install.sh | bash -s -- --scope project --target all
  curl -fsSL https://raw.githubusercontent.com/saadiqhorton/agentic-engineering/main/install.sh | bash -s -- --list
  curl -fsSL https://raw.githubusercontent.com/saadiqhorton/agentic-engineering/main/install.sh | bash -s -- --project --list
HELP
}

is_flag() { case "${1:-}" in -*) return 0 ;; *) return 1 ;; esac; }

while [ $# -gt 0 ]; do
  case "$1" in
    --dry-run) DRY=1 ;;
    --force) FORCE=1 ;;
    --target)
      shift
      TARGETS+=("${1:?--target needs a value (agents|claude|cursor|cline|kiro|opencode|pi|amp|copilot|gemini|windsurf|all)}")
      ;;
    --project)
      if [ $# -ge 2 ] && ! is_flag "$2" && [ -n "$2" ]; then
        shift
        PROJECT="$1"
      else
        PROJECT="."
      fi
      SCOPE="project"
      ;;
    --scope)
      shift
      case "${1:-}" in
        user)
          SCOPE="user"
          PROJECT=""
          ;;
        project)
          SCOPE="project"
          if [ -z "$PROJECT" ]; then PROJECT="."; fi
          ;;
        *)
          echo "unknown --scope: ${1:-} (use user|project)" >&2
          exit 2
          ;;
      esac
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

# If --scope project was set (or --project), resolve the project directory.
if [ "$SCOPE" = "project" ]; then
  if [ -z "$PROJECT" ]; then PROJECT="."; fi
fi

# User-scope installs are rooted at $HOME; under `set -u` a missing HOME aborts
# half way through with an unbound-variable message, so fail early and say why.
if [ "$SCOPE" = "user" ] && [ -z "${HOME:-}" ]; then
  echo "HOME is not set, and a user-scope install needs it. Pass --project DIR (or --scope project) to install into a repository instead." >&2
  exit 2
fi

# Validate every target before anything is written, so a typo does not leave a
# partially installed set of skills behind.
if [ ${#TARGETS[@]} -gt 0 ]; then
  for t in "${TARGETS[@]}"; do
    [ "$t" = "all" ] && continue
    case "$t" in
      agents|claude|cursor|cline|kiro|opencode|pi|amp|copilot|gemini|windsurf) ;;
      *)
        echo "unknown target: $t (use agents|claude|cursor|cline|kiro|opencode|pi|amp|copilot|gemini|windsurf|all)" >&2
        exit 2
        ;;
    esac
  done
fi

dir_for() {
  local base
  if [ "$SCOPE" = "project" ]; then
    base="$PROJECT"
  else
    base="$HOME"
  fi
  case "$1" in
    agents)   echo "$base/.agents/skills" ;;
    claude)   echo "$base/.claude/skills" ;;
    cursor)   echo "$base/.cursor/skills" ;;
    cline)    echo "$base/.cline/skills" ;;
    kiro)     echo "$base/.kiro/skills" ;;
    opencode)
      if [ "$SCOPE" = "project" ]; then echo "$base/.opencode/skills"
      else echo "$base/.config/opencode/skills"; fi ;;
    pi)
      if [ "$SCOPE" = "project" ]; then echo "$base/.pi/skills"
      else echo "$base/.pi/agent/skills"; fi ;;
    amp)
      if [ "$SCOPE" = "project" ]; then echo "$base/.agents/skills"
      else echo "$base/.config/agents/skills"; fi ;;
    copilot)
      if [ "$SCOPE" = "project" ]; then echo "$base/.github/skills"
      else echo "$base/.copilot/skills"; fi ;;
    gemini)   echo "$base/.gemini/skills" ;;
    windsurf)
      if [ "$SCOPE" = "project" ]; then echo "$base/.devin/skills"
      else echo "$base/.config/devin/skills"; fi ;;
    *)
      echo "unknown target: $1 (use agents|claude|cursor|cline|kiro|opencode|pi|amp|copilot|gemini|windsurf|all)" >&2
      return 1
      ;;
  esac
}

if [ "$LIST" = 1 ]; then
  # Absolutize for --list when the directory already exists, so the printed
  # paths are easier to read. Missing dirs stay as given.
  if [ "$SCOPE" = "project" ] && [ -d "$PROJECT" ]; then
    PROJECT="$(cd "$PROJECT" && pwd)"
  fi
  for t in "${ALL_TARGETS[@]}"; do
    printf '%-8s %s\n' "$t" "$(dir_for "$t")"
  done
  exit 0
fi

has() { command -v "$1" >/dev/null 2>&1; }

detect() {
  local found=()
  # `agents` (the shared ~/.agents/skills folder) is only for agents that read it
  # as their own folder: Codex and Goose. Cursor, Gemini, and Windsurf/Devin get
  # their own folders below, so detecting them does not also fill the shared one.
  if has codex || has goose || [ -d "$HOME/.codex" ] || [ -d "$HOME/.config/goose" ] || [ -d "$HOME/.agents" ]; then found+=(agents); fi
  if has claude || [ -d "$HOME/.claude" ]; then found+=(claude); fi
  if has cline || [ -d "$HOME/.cline" ]; then found+=(cline); fi
  if has kiro || has kiro-cli || [ -d "$HOME/.kiro" ]; then found+=(kiro); fi
  if has opencode || [ -d "$HOME/.config/opencode" ]; then found+=(opencode); fi
  if has pi || [ -d "$HOME/.pi" ]; then found+=(pi); fi
  if has amp || [ -d "$HOME/.config/amp" ] || [ -d "$HOME/.config/agents" ]; then found+=(amp); fi
  if has copilot || [ -d "$HOME/.copilot" ]; then found+=(copilot); fi
  if has gemini || [ -d "$HOME/.gemini" ]; then found+=(gemini); fi
  if has cursor || has cursor-agent || [ -d "$HOME/.cursor" ]; then found+=(cursor); fi
  if has windsurf || has devin || [ -d "$HOME/.config/devin" ] || [ -d "$HOME/.codeium/windsurf" ]; then found+=(windsurf); fi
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

# Derive GitHub owner/repo from AGENTIC_ENGINEERING_REPO.
# Accepts https://github.com/owner/repo[.git] or owner/repo (and the common
# git@github.com:owner/repo.git form).
github_slug() {
  local r="$1"
  r="${r%/}"
  r="${r%.git}"
  case "$r" in
    https://github.com/*|http://github.com/*)
      r="${r#*://github.com/}"
      ;;
    https://www.github.com/*|http://www.github.com/*)
      r="${r#*://www.github.com/}"
      ;;
    ssh://git@github.com/*)
      r="${r#ssh://git@github.com/}"
      ;;
    git@github.com:*)
      r="${r#git@github.com:}"
      ;;
  esac
  case "$r" in
    */*/*|"")
      echo "cannot derive GitHub owner/repo from AGENTIC_ENGINEERING_REPO=$1 (use https://github.com/owner/repo.git or owner/repo)." >&2
      exit 1
      ;;
    */*)
      if [ -n "${r%/*}" ] && [ -n "${r#*/}" ] && [ "${r#*/}" = "${r##*/}" ]; then
        printf '%s\n' "$r"
        return 0
      fi
      ;;
  esac
  echo "cannot derive GitHub owner/repo from AGENTIC_ENGINEERING_REPO=$1 (use https://github.com/owner/repo.git or owner/repo)." >&2
  exit 1
}

fetch_tarball() {
  local url="$1" out="$2" code wget_help
  if has curl; then
    # Restrict protocols so -L cannot follow a redirect onto http.
    code="$(curl -sS -L --proto '=https' --proto-redir '=https' --connect-timeout 30 -o "$out" -w '%{http_code}' "$url")" || code="000"
    if [ "$code" != "200" ]; then
      rm -f "$out"
      echo "failed to fetch skills from $url (HTTP $code). Check --ref / AGENTIC_ENGINEERING_REF and AGENTIC_ENGINEERING_REPO." >&2
      exit 1
    fi
  elif has wget; then
    # codeload returns the tarball directly (zero redirects). Refuse redirects so
    # an http downgrade cannot sneak in. GNU wget's --https-only only applies in
    # recursive mode, so it would not protect this single-file fetch.
    #
    # Capture the help text before matching it: piping `wget --help` into `grep -q`
    # lets grep exit early, SIGPIPE wget (141) and - under `set -o pipefail` -
    # silently select the unprotected branch below.
    wget_help="$(wget --help 2>&1 || true)"
    case "$wget_help" in
      *--max-redirect*)
        if ! wget --max-redirect=0 -T 30 -q -O "$out" "$url"; then
          rm -f "$out"
          echo "failed to fetch skills from $url. Check --ref / AGENTIC_ENGINEERING_REF and AGENTIC_ENGINEERING_REPO." >&2
          exit 1
        fi
        ;;
      *)
        if ! wget -T 30 -q -O "$out" "$url"; then
          rm -f "$out"
          echo "failed to fetch skills from $url. Check --ref / AGENTIC_ENGINEERING_REF and AGENTIC_ENGINEERING_REPO." >&2
          exit 1
        fi
        ;;
    esac
  else
    echo "curl or wget is required to fetch skills (install one of them, or run ./install.sh from a clone)." >&2
    exit 1
  fi
}

fetch_repo() {
  local dest="$1" ref="$2" slug url tarball
  has tar || { echo "tar is required to unpack skills (install tar, or run ./install.sh from a clone)." >&2; exit 1; }
  if ! has curl && ! has wget; then
    echo "curl or wget is required to fetch skills (install one of them, or run ./install.sh from a clone)." >&2
    exit 1
  fi
  slug="$(github_slug "$REPO")"
  url="https://codeload.github.com/${slug}/tar.gz/${ref}"
  tarball="$(mktemp "${TMPDIR:-/tmp}/agentic-engineering.XXXXXX")"
  CLEANUP_DIRS+=("$tarball")
  echo "Fetching $url ..."
  fetch_tarball "$url" "$tarball"
  mkdir -p "$dest"
  if ! tar -xzf "$tarball" -C "$dest" --strip-components=1; then
    echo "failed to unpack the skills tarball from $url." >&2
    exit 1
  fi
  rm -f "$tarball"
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

expand_targets() {
  local t out=()
  for t in "$@"; do
    if [ "$t" = "all" ]; then
      out+=("${ALL_TARGETS[@]}")
    else
      out+=("$t")
    fi
  done
  printf '%s\n' "${out[@]}"
}

if [ ${#TARGETS[@]} -eq 0 ]; then
  if [ "$SCOPE" = "project" ]; then
    TARGETS=(agents)
  else
    while IFS= read -r t; do
      [ -n "$t" ] && TARGETS+=("$t")
    done < <(detect)
  fi
else
  _expanded=()
  while IFS= read -r t; do
    [ -n "$t" ] && _expanded+=("$t")
  done < <(expand_targets "${TARGETS[@]}")
  TARGETS=("${_expanded[@]}")
  unset _expanded
fi
if [ ${#TARGETS[@]} -eq 0 ]; then
  echo "No supported agent detected. Re-run with --target agents|claude|cursor|cline|kiro|opencode|pi|amp|copilot|gemini|windsurf|all (see --help)." >&2
  exit 1
fi

# Resolve --project to an absolute path. Existing directories are cd'd into;
# missing ones are resolved relative to the current working directory so
# mkdir -p later creates them under the intended parent.
if [ "$SCOPE" = "project" ]; then
  if [ -d "$PROJECT" ]; then
    PROJECT="$(cd "$PROJECT" && pwd)"
  else
    case "$PROJECT" in
      /*) ;;
      *) PROJECT="$(pwd)/$PROJECT" ;;
    esac
  fi
fi

installed=0
skipped=0
# Remember destinations already written in this run so overlapping targets
# (amp and agents both use DIR/.agents/skills at project scope) do not
# skip-or-reinstall the same folders. Uses a newline-separated list so the
# script stays compatible with Bash 3.2 (no associative arrays).
SEEN_DESTS=""
for t in "${TARGETS[@]}"; do
  dest="$(dir_for "$t")"
  already=""
  while IFS= read -r seen; do
    [ "$seen" = "$dest" ] && already="$t" && break
  done <<EOF
$SEEN_DESTS
EOF
  if [ -n "$already" ]; then
    echo "== $t -> $dest (already installed in this run)"
    continue
  fi
  SEEN_DESTS="${SEEN_DESTS}${dest}
"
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
    # Copy beside the destination and rename over it, so a copy that fails part
    # way through cannot leave the user with no skill folder at all.
    stage="$(mktemp -d "$dest/.agentic-engineering-stage.XXXXXX")"
    CLEANUP_DIRS+=("$stage")
    cp -R "$skill/." "$stage/"
    rm -rf "$target"
    mv "$stage" "$target"
    echo "  install $name"
    installed=$((installed + 1))
  done
done
if [ "$DRY" -eq 1 ]; then
  echo "(dry run: nothing was changed)"
else
  echo "done: $installed installed, $skipped skipped"
fi
