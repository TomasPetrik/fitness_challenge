#!/usr/bin/env bash
# Build Flutter web admin plan preview into the Go embed folder.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP="$ROOT/apps/admin_plan_preview"
OUT="$ROOT/backend/internal/admin/static/plan_preview"
cd "$APP"
flutter pub get
rm -rf "$OUT"
flutter build web \
  --base-href=/admin/plan-preview/ \
  --output="$OUT"
echo "Built admin plan preview → $OUT ($(du -sh "$OUT" | cut -f1))"