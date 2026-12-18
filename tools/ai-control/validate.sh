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

PROGRAM_IDS=(
  uvod-filozofia system-preverovania-vykonnosti-sportovca referencne-cviky zaklady-pripravy
  vstupna-diagnostika styri-piliere regeneracia-unava personalizovany-plan progres-vyhodnotenie
  priloha-testy priloha-ifbb priloha-cviky priloha-vyziva priloha-slovnik priloha-zaznamy
)
for id in "${PROGRAM_IDS[@]}"; do
  grep -q "\`${id}\`" "$STRUCTURE" || fail "structure missing chapter id: $id"
done
grep -q 'podporna-priprava' "$STRUCTURE" || fail "structure missing embedded podporna-priprava metadata"
grep -q 'sportova-vyziva' "$STRUCTURE" || fail "structure missing sportova-vyziva metadata in priloha D"
grep -qE '^\| 9 \|' "$STRUCTURE" || fail "structure must list exactly nine numbered main chapters"
grep -qE '^\| 10 \|' "$STRUCTURE" && fail "structure must not list chapter 10 in main table"
pass "nine chapters and six appendices in official structure"

grep -q "nie je" "$LEGACY_STRUCTURE" || fail "plan v2 structure file must say it is not the source of truth"
grep -q "structure.md" "$LEGACY_STRUCTURE" || fail "plan v2 structure file must point at structure.md"
pass "plan v2 structure file is a derived index"

python3 - "$STRUCTURE" "$PLAN_HTML" << 'PY' || fail "HTML is missing a structure id"
import re, sys
structure, html_path = sys.argv[1], sys.argv[2]
text = open(structure, encoding="utf-8").read()
html = open(html_path, encoding="utf-8").read()
ids = re.findall(r"\*\*id:\*\* `([^`]+)`", text)
missing = [i for i in ids if f'id="{i}"' not in html]
if missing:
    print("missing HTML ids:", ", ".join(missing[:12]), file=sys.stderr)
    sys.exit(1)
if len(ids) != len(set(ids)):
    print("duplicate ids in structure.md", file=sys.stderr)
    sys.exit(1)
print(f"PASS: {len(ids)} structure ids present in HTML")
PY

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
for n in $(seq 1 9); do
  grep -q "KAPITOLA ${n}" "$ARCH" || fail "CONTENT_ARCHITECTURE missing KAPITOLA ${n}"
done
for letter in A B C D E F; do
  grep -q "PRÍLOHA ${letter}" "$ARCH" || fail "CONTENT_ARCHITECTURE missing PRÍLOHA ${letter}"
done
grep -q "structure.md" "$ARCH" || fail "CONTENT_ARCHITECTURE must point at structure.md"
pass "content architecture indexes nine chapters and appendices"

if ! grep -q '\.ai-change' "$PLAN_HTML"; then
  fail "plan-profesional-2.html missing .ai-change CSS rule"
fi
pass "ai-change CSS in plan HTML shell"

if [[ -f graphify-out/graph.json ]]; then
  pass "graphify graph.json available (optional context)"
else
  echo "WARNING: graphify-out/graph.json missing — run graphify update ."
fi

if grep -q 'Podporná príprava je v kapitole 8' docs/ai-control-system/WORKFLOW.md; then
  fail "WORKFLOW still places unit structure in chapter 8"
fi
if grep -q '1–11' docs/training-program/TRAINING_PLAN_BUILDER.md; then
  fail "TRAINING_PLAN_BUILDER still says chapters 1–11"
fi
if grep -q 'kap\. \*\*11\*\*' .cursor/rules/training-plan-builder.mdc; then
  fail "training-plan-builder rule still points graphs at chapter 11"
fi
if grep -E '^\- \*\*Súvisiace:\*\*.*([^0-9]|^)11([^0-9]|$)' "$STRUCTURE" >/dev/null; then
  fail "structure.md related field still points at chapter 11"
fi
if grep -q 'v 10\.7' "$STRUCTURE"; then
  fail "structure.md still points at subsection 10.7"
fi
pass "active docs do not send the agent to chapter 11 or 10.7"

echo "OK: AI Control System validation passed"
exit 0