#!/usr/bin/env bash
# Tests 1–12 from AI Control System spec (automated where possible).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$ROOT"

echo "=== Test 1: New context bootstrap files ==="
./tools/ai-control/validate.sh

echo "=== Test 2–3,5–8,10–12: structure, modules, ai-change (go + guard) ==="
./tools/ai-control/structure_guard_test.sh
cd apps/backend && go test ./internal/catalog/ -run 'AIChange|BuildPlanViewProfessional' -count=1

echo "=== Test 9: Graphify availability ==="
if [[ -f "$ROOT/graphify-out/graph.json" ]]; then
  echo "PASS: graphify-out/graph.json exists"
else
  echo "WARNING: graphify-out/graph.json missing (document limitation)"
fi

echo "=== All automated tests finished ==="