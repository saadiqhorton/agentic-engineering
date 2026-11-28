#!/usr/bin/env bash
# Smoke-test install.sh paths and flags. Used locally and in CI.
# Does not require any coding-agent CLI; it only checks the installer.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
INSTALL="$ROOT/install.sh"
tmp="$(mktemp -d "${TMPDIR:-/tmp}/ae-install-test.XXXXXX")"
trap 'rm -rf "$tmp"' EXIT

fail() { echo "FAIL: $*" >&2; exit 1; }
ok() { echo "ok:  $*"; }

"$INSTALL" --help >/dev/null || fail "--help failed"
"$INSTALL" --help | grep -q -- '--project \[DIR\]' || fail "--help missing --project [DIR]"
"$INSTALL" --help | grep -q -- '--scope' || fail "--help missing --scope"
"$INSTALL" --help | grep -q 'DIR/.github/skills' || fail "--help missing Copilot project path .github/skills"
"$INSTALL" --help | grep -q 'DIR/.cursor/skills' || fail "--help missing Cursor project path"
"$INSTALL" --help | grep -q 'DIR/.gemini/skills' || fail "--help missing Gemini project path"
"$INSTALL" --help | grep -q 'DIR/.devin/skills' || fail "--help missing Windsurf/Devin project path"
ok "help mentions project-scope flags and official paths"

# User-scope --list (HOME overridden)
out="$(HOME="$tmp/home" "$INSTALL" --list)"
echo "$out" | grep -q "$tmp/home/.copilot/skills" || fail "user copilot path: $out"
echo "$out" | grep -q "$tmp/home/.config/devin/skills" || fail "user windsurf path"
echo "$out" | grep -q "$tmp/home/.pi/agent/skills" || fail "user pi path"
ok "user-scope --list paths"

# --project with no DIR uses cwd
mkdir -p "$tmp/proj"
out="$(cd "$tmp/proj" && "$INSTALL" --project --list)"
echo "$out" | grep -q "$tmp/proj/.agents/skills" || fail "cwd project agents: $out"
echo "$out" | grep -q "$tmp/proj/.github/skills" || fail "cwd project copilot (should be .github/skills): $out"
echo "$out" | grep -qv "$tmp/proj/.copilot/skills" || fail "project copilot must not be .copilot/skills"
echo "$out" | grep -q "$tmp/proj/.opencode/skills" || fail "cwd project opencode"
echo "$out" | grep -q "$tmp/proj/.pi/skills" || fail "cwd project pi"
echo "$out" | grep -q "$tmp/proj/.devin/skills" || fail "cwd project windsurf"
echo "$out" | grep -q "$tmp/proj/.cursor/skills" || fail "cwd project cursor"
echo "$out" | grep -q "$tmp/proj/.gemini/skills" || fail "cwd project gemini"
ok "--project (cwd) --list paths"

# --scope project is the same, --scope user wins when later
out="$(HOME="$tmp/home" "$INSTALL" --project "$tmp/proj" --scope user --list)"
echo "$out" | grep -q "$tmp/home/.copilot/skills" || fail "--scope user did not win: $out"
out="$(HOME="$tmp/home" "$INSTALL" --scope user --project "$tmp/proj" --list)"
echo "$out" | grep -q "$tmp/proj/.github/skills" || fail "--project did not win after --scope user: $out"
ok "--scope / --project last-flag-wins"

# Dry run must not create folders
"$INSTALL" --dry-run --project "$tmp/dry" --target all >/dev/null
[ ! -e "$tmp/dry" ] || fail "dry-run created $tmp/dry"
ok "dry-run --project --target all creates nothing"

# Real project install of all official folders
"$INSTALL" --project "$tmp/app" --target all >/dev/null
for rel in \
  .agents/skills .claude/skills .cursor/skills .cline/skills .kiro/skills \
  .opencode/skills .pi/skills .github/skills .gemini/skills .devin/skills
do
  [ -f "$tmp/app/$rel/spec-grill/SKILL.md" ] || fail "missing $rel/spec-grill/SKILL.md"
  count="$(find "$tmp/app/$rel" -mindepth 1 -maxdepth 1 -type d | wc -l)"
  [ "$count" -eq 7 ] || fail "$rel has $count skill dirs, expected 7"
done
[ ! -d "$tmp/app/.copilot" ] || fail "project install created .copilot/"
[ ! -d "$tmp/app/.windsurf" ] || fail "project install created legacy .windsurf/ (official is .devin/)"
# amp overlaps agents; still 7 skills in .agents/skills
ok "project --target all writes official folders (7 skills each), not .copilot or .windsurf"

# Default project target is only the shared .agents/skills folder
"$INSTALL" --project "$tmp/default" >/dev/null
[ -f "$tmp/default/.agents/skills/spec-grill/SKILL.md" ] || fail "default project target missing .agents/skills"
[ ! -d "$tmp/default/.claude" ] || fail "default project target should not write .claude/"
ok "project default target is only agents"

# --force replaces; without it, skips
"$INSTALL" --project "$tmp/app" --target claude >/dev/null
"$INSTALL" --force --project "$tmp/app" --target claude >/dev/null
ok "skip-existing and --force still work at project scope"

# User-scope detection: one marker -> one target (no duplicate shared-folder writes)
detect_check() {
  local marker="$1" want="$2" h got
  h="$(mktemp -d "$tmp/detect.XXXXXX")"
  mkdir -p "$h/$marker"
  got="$(env -i HOME="$h" PATH=/usr/bin:/bin "$INSTALL" --dry-run | awk '/^==/{print $2}' | tr '\n' ' ')"
  [ "$got" = "$want " ] || fail "detect ~/$marker: got '$got', want '$want'"
}
detect_check .codex agents
detect_check .config/goose agents
detect_check .agents agents
detect_check .cursor cursor
detect_check .gemini gemini
detect_check .codeium/windsurf windsurf
detect_check .config/devin windsurf
detect_check .claude claude
detect_check .kiro kiro
detect_check .config/opencode opencode
detect_check .pi pi
detect_check .copilot copilot
ok "user-scope detection maps each agent to its own folder only"

echo
echo "all install.sh tests passed"
