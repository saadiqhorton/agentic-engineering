#!/usr/bin/env bash
# Copy the canonical shared templates in ./assets into each skill's own assets/ folder,
# so a skill still works when it is installed on its own (npx skills add, ~/.claude/skills,
# .agents/skills, ...) without the rest of the plugin.
#
# Usage: scripts/sync-skill-assets.sh          # write copies
#        scripts/sync-skill-assets.sh --check  # exit 1 if any copy is missing or stale (used in CI)
set -euo pipefail
cd "$(dirname "$0")/.."

MODE="write"
[ "${1:-}" = "--check" ] && MODE="check"

# Skills that bundle templates, mapping skill -> items under assets/ that its
# SKILL.md reads. A case statement (not an associative array) keeps this running
# on Bash 3.2, which is what macOS ships; install.sh targets the same baseline.
SKILLS="adopt-project spec-grill create-plan implement review-code ticket-sync fix-issues design-principles"
NO_ASSETS=""

needs() {
  case "$1" in
    # phase-state.md: layout.md migration creates it when a legacy phase has no ledger
    adopt-project)     echo "layout.md phases.md phase-state.md AGENTS.md spec/extra.md adopt-section.md state.md ticket.md config.md ticket-backends.md" ;;
    spec-grill)        echo "layout.md phase-state.md AGENTS.md spec config.md ticket-backends.md" ;;
    create-plan)       echo "layout.md phases.md phase-state.md state.md ticket.md config.md ticket-backends.md" ;;
    implement)         echo "layout.md phases.md phase-state.md config.md ticket-backends.md" ;;
    review-code)       echo "layout.md phases.md phase-state.md config.md ticket-backends.md" ;;
    ticket-sync)       echo "layout.md phase-state.md state.md config.md ticket-backends.md" ;;
    fix-issues)        echo "layout.md phases.md phase-state.md state.md ticket.md config.md ticket-backends.md" ;;
    design-principles) echo "layout.md phase-state.md" ;;
    *)                 echo "" ;;
  esac
}

status=0
for skill in $SKILLS; do
  for item in $(needs "$skill"); do
    src="assets/$item"
    dst="skills/$skill/assets/$item"
    if [ "$MODE" = check ]; then
      if ! diff -rq "$src" "$dst" >/dev/null 2>&1; then
        echo "STALE or missing: $dst (run scripts/sync-skill-assets.sh)"; status=1
      fi
    else
      mkdir -p "$(dirname "$dst")"
      rm -rf "$dst"
      cp -R "$src" "$dst"
    fi
  done
done

# A skill folder that is in neither list would silently keep stale copies, so
# call it out instead of passing.
for dir in skills/*/; do
  [ -d "$dir" ] || continue
  name="$(basename "$dir")"
  case " $SKILLS $NO_ASSETS " in
    *" $name "*) ;;
    *) echo "skill not covered by SKILLS or NO_ASSETS: $name" >&2; status=1 ;;
  esac
done

[ "$MODE" = check ] && [ $status -eq 0 ] && echo "skill assets are in sync"
exit $status
