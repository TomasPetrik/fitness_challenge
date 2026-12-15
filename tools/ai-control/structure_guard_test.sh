#!/usr/bin/env bash
# Ensures main section ids in HTML (if present) match structure registry.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
STRUCTURE="$ROOT/apps/marketing/plan-profesional-2.structure.md"
PLAN="$ROOT/apps/marketing/plan-profesional-2.html"

IDS=(ucel piliere cviky rozvoj subezne dlzka pred treningy regeneracia vyziva vybavenie protokoly)

for id in "${IDS[@]}"; do
  grep -q "\`${id}\`" "$STRUCTURE" || { echo "FAIL: structure missing $id"; exit 1; }
done

# If sections exist in HTML, each must be listed in structure (no rogue top-level sections).
while read -r id; do
  [[ -z "$id" ]] && continue
  found=0
  for allowed in "${IDS[@]}"; do
    [[ "$id" == "$allowed" ]] && found=1 && break
  done
  if [[ "$found" -eq 0 ]]; then
    echo "FAIL: rogue section id in plan HTML: $id"
    exit 1
  fi
done < <(grep -oE '<section id="[a-z-]+"' "$PLAN" 2>/dev/null | sed 's/.*id="//;s/"//' || true)

echo "PASS: structure_guard"