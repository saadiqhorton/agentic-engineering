#!/usr/bin/env bash
# Install the agentic-engineering skills into the skill folders of your coding agents.
#
# Copies skills/<name>/ (each skill is self-contained) into folders documented by each agent.
# Never overwrites an existing skill folder unless you pass --force. Safe to re-run.
#
#   ./install.sh                 # user-level install into every detected target
#   ./install.sh --dry-run       # show what would happen, change nothing
#   ./install.sh --target agents # only one target (repeatable): agents | claude | cline | kiro
#   ./install.sh --project DIR   # install into DIR's project folders instead of your home
#   ./install.sh --force         # replace skill folders that already exist
#   ./install.sh --list          # show targets, folders, and which agents read them
#
# Targets (docs are linked in README.md):
#   agents  ~/.agents/skills  read by Codex, Cursor, GitHub Copilot, OpenCode, Amp, Goose, Windsurf, Gemini CLI
#   claude  ~/.claude/skills  read by Claude Code (also read by Copilot, OpenCode, Amp, Goose, Cline)
#   cline   ~/.cline/skills   read by Cline
#   kiro    ~/.kiro/skills    read by Kiro
set -euo pipefail

SRC="$(cd "$(dirname "$0")" && pwd)/skills"
DRY=0; FORCE=0; PROJECT=""; TARGETS=()

usage() { sed -n '2,19p' "$0" | sed 's/^# \{0,1\}//'; }

while [ $# -gt 0 ]; do
  case "$1" in
    --dry-run) DRY=1 ;;
    --force) FORCE=1 ;;
    --target) shift; TARGETS+=("${1:?--target needs a value}") ;;
    --project) shift; PROJECT="${1:?--project needs a directory}" ;;
    --list) LIST=1 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
  shift
done

if [ -n "$PROJECT" ]; then BASE="$PROJECT"; else BASE="$HOME"; fi
dir_for() {
  case "$1" in
    agents) echo "$BASE/.agents/skills" ;;
    claude) echo "$BASE/.claude/skills" ;;
    cline)  echo "$BASE/.cline/skills" ;;
    kiro)   echo "$BASE/.kiro/skills" ;;
    *) echo "unknown target: $1 (use agents|claude|cline|kiro)" >&2; return 1 ;;
  esac
}

if [ "${LIST:-0}" = 1 ]; then
  for t in agents claude cline kiro; do printf '%-7s %s\n' "$t" "$(dir_for "$t")"; done
  exit 0
fi

has() { command -v "$1" >/dev/null 2>&1; }
detect() {
  local found=()
  if has codex || has cursor || has agent || has copilot || has opencode || has amp || has goose || has gemini || has windsurf \
     || [ -d "$HOME/.codex" ] || [ -d "$HOME/.cursor" ] || [ -d "$HOME/.copilot" ] || [ -d "$HOME/.config/opencode" ] \
     || [ -d "$HOME/.config/amp" ] || [ -d "$HOME/.config/goose" ] || [ -d "$HOME/.gemini" ] || [ -d "$HOME/.codeium/windsurf" ] \
     || [ -d "$HOME/.agents" ]; then found+=(agents); fi
  if has claude || [ -d "$HOME/.claude" ]; then found+=(claude); fi
  if has cline || [ -d "$HOME/.cline" ]; then found+=(cline); fi
  if has kiro || has kiro-cli || [ -d "$HOME/.kiro" ]; then found+=(kiro); fi
  printf '%s\n' "${found[@]:-}"
}

if [ ${#TARGETS[@]} -eq 0 ]; then
  if [ -n "$PROJECT" ]; then
    TARGETS=(agents)   # project installs default to the shared .agents/skills folder
  else
    while IFS= read -r t; do [ -n "$t" ] && TARGETS+=("$t"); done < <(detect)
  fi
fi
if [ ${#TARGETS[@]} -eq 0 ]; then
  echo "No supported agent detected. Re-run with --target agents|claude|cline|kiro (see --list)." >&2
  exit 1
fi

[ -d "$SRC" ] || { echo "skills/ folder not found next to install.sh" >&2; exit 1; }

installed=0; skipped=0
for t in "${TARGETS[@]}"; do
  dest="$(dir_for "$t")"
  echo "== $t -> $dest"
  for skill in "$SRC"/*/; do
    name="$(basename "$skill")"
    [ -f "$skill/SKILL.md" ] || continue
    target="$dest/$name"
    if [ -e "$target" ] && [ "$FORCE" -ne 1 ]; then
      echo "  skip    $name (exists; use --force to replace)"; skipped=$((skipped+1)); continue
    fi
    if [ "$DRY" -eq 1 ]; then
      echo "  would install $name"; continue
    fi
    mkdir -p "$dest"
    rm -rf "$target"
    cp -R "$skill" "$target"
    echo "  install $name"; installed=$((installed+1))
  done
done
[ "$DRY" -eq 1 ] && echo "(dry run: nothing was changed)" || echo "done: $installed installed, $skipped skipped"
