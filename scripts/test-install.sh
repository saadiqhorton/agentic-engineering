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
"$INSTALL" --help | grep -q 'git is not required' || fail "--help should say git is not required"
"$INSTALL" --help | grep -q 'tarball' || fail "--help should mention tarball download"
if "$INSTALL" --help | grep -q 'clones the repo'; then fail "--help still says the installer clones the repo"; fi
ok "help mentions project-scope flags, official paths, and git-free tarball fetch"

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
if echo "$out" | grep -q "$tmp/proj/.copilot/skills"; then fail "project copilot must not be .copilot/skills"; fi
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
  [ -f "$tmp/app/$rel/fix-issues/SKILL.md" ] || fail "missing $rel/fix-issues/SKILL.md"
  count="$(find "$tmp/app/$rel" -mindepth 1 -maxdepth 1 -type d | wc -l)"
  [ "$count" -eq 8 ] || fail "$rel has $count skill dirs, expected 8"
done
[ ! -d "$tmp/app/.copilot" ] || fail "project install created .copilot/"
[ ! -d "$tmp/app/.windsurf" ] || fail "project install created legacy .windsurf/ (official is .devin/)"
# amp overlaps agents; still 8 skills in .agents/skills
ok "project --target all writes official folders (8 skills each), not .copilot or .windsurf"

for skill in create-plan implement; do
  policy="skills/$skill/agents/openai.yaml"
  cmp -s "$ROOT/$policy" "$tmp/app/.agents/$policy" || fail "Codex policy missing or changed for $skill"
done
ok "project install copies explicit-only Codex policies"

# Default project target is only the shared .agents/skills folder
"$INSTALL" --project "$tmp/default" >/dev/null
[ -f "$tmp/default/.agents/skills/spec-grill/SKILL.md" ] || fail "default project target missing .agents/skills"
[ ! -d "$tmp/default/.claude" ] || fail "default project target should not write .claude/"
ok "project default target is only agents"

# --force replaces; without it, skips (assert the file content, not just exit codes)
printf 'tampered\n' > "$tmp/app/.claude/skills/implement/SKILL.md"
"$INSTALL" --project "$tmp/app" --target claude >/dev/null
[ "$(head -1 "$tmp/app/.claude/skills/implement/SKILL.md")" = "tampered" ] || fail "no --force should have skipped the existing skill"
"$INSTALL" --force --project "$tmp/app" --target claude >/dev/null
[ "$(head -1 "$tmp/app/.claude/skills/implement/SKILL.md")" = "---" ] || fail "--force did not replace the existing skill"
ok "skip-existing and --force still work at project scope"

# No HOME: fail with a clear message instead of an unbound-variable abort
set +e
outh="$(env -u HOME "$INSTALL" --list 2>&1)"
rch=$?
set -e
[ "$rch" -ne 0 ] || fail "user-scope install without HOME should fail: $outh"
echo "$outh" | grep -q 'HOME is not set' || fail "missing-HOME message unclear: $outh"
ok "missing HOME fails with a clear message"

# An unknown --target must not install anything, even next to a valid target
set +e
outt="$("$INSTALL" --project "$tmp/badtarget" --target claude --target bogus 2>&1)"
rct=$?
set -e
[ "$rct" -ne 0 ] || fail "unknown --target should exit non-zero: $outt"
echo "$outt" | grep -q 'unknown target: bogus' || fail "unknown --target message missing: $outt"
[ ! -d "$tmp/badtarget/.claude" ] || fail "unknown --target still installed claude skills (partial install)"
ok "unknown --target fails before writing anything"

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

# Build a PATH that includes common tools from /usr/bin and /bin but omits
# named commands. Used to prove remote install does not need git, and that a
# local clone does not need git, curl, or wget.
make_path() {
  local bindir d f n skip
  bindir="$(mktemp -d "$tmp/bin.XXXXXX")"
  for d in /usr/bin /bin /usr/local/bin; do
    [ -d "$d" ] || continue
    for f in "$d"/*; do
      n="${f##*/}"
      skip=0
      for hide in "$@"; do
        case "$n" in
          "$hide"|"$hide"-*) skip=1; break ;;
        esac
      done
      [ "$skip" -eq 0 ] || continue
      [ -e "$bindir/$n" ] || ln -s "$f" "$bindir/$n"
    done
  done
  printf '%s\n' "$bindir"
}

nogit="$(make_path git)"
if PATH="$nogit" command -v git >/dev/null; then fail "git visible on nogit PATH"; fi
nocurl="$(make_path git curl wget)"
if PATH="$nocurl" command -v git >/dev/null; then fail "git visible on nocurl PATH"; fi
if PATH="$nocurl" command -v curl >/dev/null; then fail "curl visible on nocurl PATH"; fi
if PATH="$nocurl" command -v wget >/dev/null; then fail "wget visible on nocurl PATH"; fi

# Local clone uses files next to the script: no network, no git/curl/wget needed.
PATH="$nocurl" "$INSTALL" --project "$tmp/local-only" --target claude >/dev/null
[ -f "$tmp/local-only/.claude/skills/spec-grill/SKILL.md" ] || fail "local clone install failed without git/curl"
[ -f "$tmp/local-only/.claude/skills/fix-issues/SKILL.md" ] || fail "local clone install missing fix-issues"
count="$(find "$tmp/local-only/.claude/skills" -mindepth 1 -maxdepth 1 -type d | wc -l)"
[ "$count" -eq 8 ] || fail "local-only install has $count skill dirs, expected 8"
ok "local clone install works with git, curl, and wget hidden from PATH"

# Remote tarball fetch with git hidden (piped, so BASH_SOURCE is unset).
# AE_TEST_REF picks the ref to download: CI sets it to the commit under test (PR
# head or pushed commit), so this never depends on a throwaway branch. Locally it
# defaults to main, so pass AE_TEST_REF=<your pushed branch> before merging.
TEST_REF="${AE_TEST_REF:-main}"
export TEST_REF
set +e
remote_out="$(PATH="$nogit" bash -c 'cat "$1" | bash -s -- --project "$2" --target claude --target copilot --ref "$3"' _ "$INSTALL" "$tmp/remote" "$TEST_REF" 2>&1)"
remote_rc=$?
set -e
if [ "$remote_rc" -ne 0 ]; then
  case "$remote_out" in
    *"failed to fetch skills"*)
      fail "git-free remote install could not fetch ref '$TEST_REF' (set AE_TEST_REF to a ref that exists): $remote_out"
      ;;
    *"skills/ folder not found"*)
      fail "git-free remote install fetched ref '$TEST_REF' but it has no skills/ directory (pick a ref from this PR or after it merges): $remote_out"
      ;;
    *)
      fail "git-free remote install of ref '$TEST_REF' failed: $remote_out"
      ;;
  esac
fi
[ -f "$tmp/remote/.claude/skills/spec-grill/SKILL.md" ] || fail "git-free remote install of ref '$TEST_REF' fetched no claude skill (does '$TEST_REF' contain skills/?)"
[ -f "$tmp/remote/.claude/skills/fix-issues/SKILL.md" ] || fail "git-free remote install of ref '$TEST_REF' missing fix-issues"
[ -f "$tmp/remote/.github/skills/spec-grill/SKILL.md" ] || fail "git-free remote install missing copilot skill"
count="$(find "$tmp/remote/.claude/skills" -mindepth 1 -maxdepth 1 -type d | wc -l)"
[ "$count" -eq 8 ] || fail "git-free remote install has $count skill dirs, expected 8"
[ ! -d "$tmp/remote/.copilot" ] || fail "remote project install created .copilot/"
ok "piped --ref tarball install works with git hidden from PATH (8 skills)"

# Bad ref: nonzero exit, HTTP 404, nothing installed.
mkdir -p "$tmp/badref"
set +e
out="$(PATH="$nogit" "$INSTALL" --project "$tmp/badref" --target claude --ref no-such-ref-xyz-abc 2>&1)"
rc=$?
set -e
[ "$rc" -ne 0 ] || fail "bad --ref should fail, got rc=0: $out"
echo "$out" | grep -q 'HTTP 404' || fail "bad --ref message should include HTTP 404: $out"
[ -z "$(find "$tmp/badref" -name SKILL.md -print -quit)" ] || fail "bad --ref installed files"
ok "bad --ref exits nonzero with HTTP 404 and installs nothing"


echo
echo "all install.sh tests passed"
