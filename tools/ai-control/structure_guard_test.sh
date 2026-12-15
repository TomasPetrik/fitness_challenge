#!/usr/bin/env bash
# Section ids in plan-profesional-2.html must match the official 18-chapter order.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
STRUCTURE="$ROOT/docs/training-program/structure.md"
PLAN="$ROOT/apps/marketing/plan-profesional-2.html"

IDS=(
  uvod-filozofia
  system-preverovania-vykonnosti-sportovca
  referencne-cviky
  vstupna-diagnostika
  zaklady-pripravy
  silova-priprava
  silova-vytrvalost
  dynamika-vybuchnost
  kondicna-priprava
  mobilita-prevencia
  rozcvička-priprava
  regeneracia-unava
  sportova-vyziva
  psychicka-priprava
  periodizacia
  progres-vyhodnotenie
  sutazny-rezim
  zaverecne-testovanie
)

for id in "${IDS[@]}"; do
  grep -q "\`${id}\`" "$STRUCTURE" || { echo "FAIL: structure missing $id"; exit 1; }
done

i=0
while IFS= read -r found; do
  expected="${IDS[$i]}"
  if [[ "$found" != "$expected" ]]; then
    echo "FAIL: section $i is $found, expected $expected"
    exit 1
  fi
  i=$((i + 1))
done < <(grep -oE '<section id="[^"]+"' "$PLAN" | sed 's/.*id="//;s/"//')

if [[ "$i" -ne "${#IDS[@]}" ]]; then
  echo "FAIL: expected ${#IDS[@]} sections, found $i"
  exit 1
fi

echo "PASS: structure_guard"
