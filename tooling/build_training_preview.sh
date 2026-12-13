#!/usr/bin/env bash
# Build Flutter web training preview into the Go admin embed folder.
set -euo pipefail
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP="$REPO_ROOT/apps/training_preview"
OUT="$REPO_ROOT/apps/backend/internal/admin/static/plan_preview"
cd "$APP"
flutter pub get
rm -rf "$OUT"
flutter build web \
  --base-href=/admin/plan-preview/ \
  --output="$OUT"
echo "Built training preview → $OUT ($(du -sh "$OUT" | cut -f1))"