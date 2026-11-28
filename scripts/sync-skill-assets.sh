#!/usr/bin/env bash
# Copy the canonical shared templates in ./assets into each skill's own assets/ folder,
# so a skill still works when it is installed on its own (npx skills add, ~/.claude/skills,
# .agents/skills, ...) without the rest of the plugin.
#
# Usage: scripts/sync-skill-assets.sh          # write copies
#        scripts/sync-skill-assets.sh --check  # exit 1 if any copy is missing or stale (used in CI)
set -euo pipefail
cd "$(dirname "$0")/.."

MODE=write
[ "${1:-}" = "--check" ] && MODE=check

# skill -> files/dirs under assets/ that the skill's SKILL.md reads
declare -A NEEDS=(
  [adopt-project]="AGENTS.md adopt-section.md state.md ticket.md config.md ticket-backends.md"
  [spec-grill]="AGENTS.md spec config.md ticket-backends.md"
  [create-plan]="state.md ticket.md config.md ticket-backends.md"
  [implement]="config.md ticket-backends.md"
  [review-code]="config.md ticket-backends.md"
  [ticket-sync]="state.md config.md ticket-backends.md"
)

status=0
for skill in "${!NEEDS[@]}"; do
  for item in ${NEEDS[$skill]}; do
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
[ "$MODE" = check ] && [ $status -eq 0 ] && echo "skill assets are in sync"
exit $status
