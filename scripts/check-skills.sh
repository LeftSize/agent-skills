#!/usr/bin/env bash
# Validates every skills/*/SKILL.md: YAML frontmatter with name + description,
# name matches the folder, and relative markdown links resolve.
set -euo pipefail
fail=0
for f in skills/*/SKILL.md; do
  dir=$(basename "$(dirname "$f")")
  [ "$(head -n1 "$f")" = "---" ] || { echo "$f: missing frontmatter"; fail=1; continue; }
  awk 'NR>1 && /^---$/{f=1; exit} END{exit !f}' "$f" || { echo "$f: frontmatter not closed"; fail=1; continue; }
  fm=$(awk 'NR>1 && /^---$/{exit} NR>1{print}' "$f")
  name=$(printf '%s\n' "$fm" | sed -n 's/^name: *//p' | head -n1)
  printf '%s\n' "$fm" | grep -q '^description:' || { echo "$f: missing description"; fail=1; }
  [ "$name" = "$dir" ] || { echo "$f: name '$name' != folder '$dir'"; fail=1; }
  while IFS= read -r link; do
    case "$link" in http*|\#*|mailto:*) continue ;; esac
    target="$(dirname "$f")/${link%%#*}"
    [ -e "$target" ] || { echo "$f: broken link $link"; fail=1; }
  done < <(grep -oE '\]\([^)]+\)' "$f" | sed -E 's/^\]\(//; s/\)$//; s/ +".*$//')
done
[ "$fail" = 0 ] && echo "skills OK"
exit "$fail"
