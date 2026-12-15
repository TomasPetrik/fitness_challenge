#!/usr/bin/env bash
# Deterministic checks for AI Control System bootstrap.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$ROOT"

fail() { echo "FAIL: $*" >&2; exit 1; }
pass() { echo "PASS: $*"; }

STRUCTURE="docs/training-program/structure.md"
LEGACY_STRUCTURE="apps/marketing/plan-profesional-2.structure.md"
PLAN_HTML="apps/marketing/plan-profesional-2.html"
REGISTRY="docs/ai-control-system/MODULE_REGISTRY.md"
ARCH="docs/ai-control-system/CONTENT_ARCHITECTURE.md"

[[ -f AGENTS.md ]] || fail "missing AGENTS.md"
[[ -f .cursor/rules/ai-control-system.mdc ]] || fail "missing ai-control-system.mdc"
[[ -f "$STRUCTURE" ]] || fail "missing central structure: $STRUCTURE"
[[ -f "$LEGACY_STRUCTURE" ]] || fail "missing legacy plan v2 structure: $LEGACY_STRUCTURE"
[[ -f "$REGISTRY" ]] || fail "missing MODULE_REGISTRY"
[[ -f docs/ai-control-system/PLANNING.md ]] || fail "missing PLANNING.md"
[[ -f "$ARCH" ]] || fail "missing CONTENT_ARCHITECTURE.md"
[[ -f docs/ai-control-system/CONTENT_MAPPING.md ]] || fail "missing CONTENT_MAPPING.md"
[[ -f docs/ai-control-system/WORKFLOW_RULES.md ]] || fail "missing WORKFLOW_RULES.md"
[[ -f docs/ai-control-system/WORKFLOW.md ]] || fail "missing WORKFLOW.md"
[[ -f "$PLAN_HTML" ]] || fail "missing $PLAN_HTML"
[[ -f docs/training-program/TRAINING_PLAN_BUILDER.md ]] || fail "missing TRAINING_PLAN_BUILDER.md"
[[ -f docs/training-program/builder-session.schema.json ]] || fail "missing builder-session.schema.json"

pass "core files present"

grep -q 'jediný zdroj pravdy' "$STRUCTURE" || fail "structure.md missing SSOT marker"

PROGRAM_IDS=(uvod-filozofia system-preverovania-vykonnosti-sportovca zaklady-pripravy periodizacia silova-priprava
  dynamika-vybuchnost kondicna-priprava mobilita-prevencia rozcvička-priprava regeneracia-unava
  sportova-vyziva psychicka-priprava personalizovany-plan progres-vyhodnotenie sutazny-rezim zaverecne-testovanie)
for id in "${PROGRAM_IDS[@]}"; do
  grep -q "\`${id}\`" "$STRUCTURE" || fail "structure missing chapter id: $id"
done
pass "sixteen chapter ids in official structure"

LEGACY_IDS=(ucel piliere cviky rozvoj subezne dlzka pred treningy regeneracia vyziva vybavenie protokoly)
for id in "${LEGACY_IDS[@]}"; do
  grep -q "\`${id}\`" "$LEGACY_STRUCTURE" || fail "legacy plan v2 missing section id: $id"
done
pass "legacy plan-profesional-2 structure intact"

grep -q 'MASTER CONTROL.*ACTIVE' "$REGISTRY" || fail "MASTER not ACTIVE"
grep -q 'STRUCTURE CONTROL.*ACTIVE' "$REGISTRY" || fail "STRUCTURE not ACTIVE"
grep -q 'STYLE CONTROL.*DISABLED' "$REGISTRY" || fail "STYLE must be DISABLED"
grep -q 'CONTEXT CONTROL.*ACTIVE' "$REGISTRY" || fail "CONTEXT not ACTIVE"
grep -q 'SOURCE CONTROL.*ACTIVE' "$REGISTRY" || fail "SOURCE not ACTIVE"
grep -q 'QUALITY CONTROL.*DISABLED' "$REGISTRY" || fail "QUALITY must be DISABLED"
grep -q 'CHANGE CONTROL.*ACTIVE' "$REGISTRY" || fail "CHANGE not ACTIVE"
grep -q 'APPROVAL CONTROL.*DISABLED' "$REGISTRY" || fail "APPROVAL must be DISABLED"
pass "module registry states"

grep -q 'CONTENT MAPPING' docs/ai-control-system/WORKFLOW.md || fail "WORKFLOW must include CONTENT MAPPING"
grep -q 'PLANNING' docs/ai-control-system/WORKFLOW.md || fail "WORKFLOW must reference PLANNING"
pass "workflow phases documented"

grep -q 'training-program/structure' "$ARCH" || fail "CONTENT_ARCHITECTURE must reference official structure"
for n in $(seq 1 16); do
  grep -q "KAPITOLA ${n}" "$ARCH" || fail "CONTENT_ARCHITECTURE missing KAPITOLA ${n}"
done
pass "content architecture defines sixteen chapters"

if ! grep -q '\.ai-change' "$PLAN_HTML"; then
  fail "plan-profesional-2.html missing .ai-change CSS rule"
fi
pass "ai-change CSS in plan HTML shell"

if [[ -f graphify-out/graph.json ]]; then
  pass "graphify graph.json available (optional context)"
else
  echo "WARNING: graphify-out/graph.json missing — run graphify update ."
fi

echo "OK: AI Control System validation passed"
exit 0