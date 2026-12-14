#!/usr/bin/env bash
# skills-ref 0.1.1 rejects the invocation extension. validate.py checks its type.
set -euo pipefail
cd "$(dirname "$0")/.."

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

status=0
for skill in skills/*/; do
  name="$(basename "$skill")"
  copy="$tmp/$name"
  cp -R "$skill" "$copy"

  awk '
    NR == 1 && /^---\r?$/ { frontmatter = 1; print; next }
    frontmatter && /^---\r?$/ { frontmatter = 0 }
    frontmatter && /^disable-model-invocation:/ { next }
    { print }
  ' "$skill/SKILL.md" > "$copy/SKILL.md"

  if ! agentskills validate "$copy"; then
    echo "Reference validation failed for $skill" >&2
    status=1
  fi
done

exit "$status"
