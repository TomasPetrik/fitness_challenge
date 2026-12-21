#!/usr/bin/env bash
# Build Flutter web training preview into the Go admin embed folder.
set -euo pipefail
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP="$REPO_ROOT/apps/training_preview"
OUT="$REPO_ROOT/apps/backend/internal/admin/static/plan_preview"
FLUTTER="$REPO_ROOT/.fvm/flutter_sdk/bin/flutter"
if [[ ! -x "$FLUTTER" ]]; then
  echo "Chýba Flutter z FVM. V koreni repozitára spusti: fvm use 3.44.6 --force" >&2
  exit 1
fi
cd "$APP"
"$FLUTTER" pub get
rm -rf "$OUT"
"$FLUTTER" build web \
  --base-href=/admin/plan-preview/ \
  --output="$OUT"
echo "Built training preview → $OUT ($(du -sh "$OUT" | cut -f1))"