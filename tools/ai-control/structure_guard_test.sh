#!/usr/bin/env bash
# Section ids in plan-profesional-2.html must match the official 9 chapters and appendices A–F.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
STRUCTURE="$ROOT/docs/training-program/structure.md"
PLAN="$ROOT/apps/marketing/plan-profesional-2.html"

SECTION_IDS=(
  uvod-filozofia
  system-preverovania-vykonnosti-sportovca
  referencne-cviky
  vstupna-diagnostika
  zaklady-pripravy
  styri-piliere
  regeneracia-unava
  personalizovany-plan
  progres-vyhodnotenie
  priloha-testy
  priloha-ifbb
  priloha-cviky
  priloha-vyziva
  priloha-slovnik
  priloha-zaznamy
)

METADATA_IDS=(
  podporna-priprava
  sportova-vyziva
)

for id in "${SECTION_IDS[@]}" "${METADATA_IDS[@]}"; do
  grep -q "\`${id}\`" "$STRUCTURE" || { echo "FAIL: structure missing $id"; exit 1; }
done

i=0
while IFS= read -r found; do
  expected="${SECTION_IDS[$i]}"
  if [[ "$found" != "$expected" ]]; then
    echo "FAIL: section $i is $found, expected $expected"
    exit 1
  fi
  i=$((i + 1))
done < <(grep -oE '<section id="[^"]+"' "$PLAN" | sed 's/.*id="//;s/"//')

if [[ "$i" -ne "${#SECTION_IDS[@]}" ]]; then
  echo "FAIL: expected ${#SECTION_IDS[@]} sections, found $i"
  exit 1
fi

grep -q 'id="podporna-priprava"' "$PLAN" || { echo "FAIL: HTML missing anchor podporna-priprava"; exit 1; }
grep -q 'id="sportova-vyziva"' "$PLAN" || { echo "FAIL: HTML missing anchor sportova-vyziva"; exit 1; }

echo "PASS: structure_guard"