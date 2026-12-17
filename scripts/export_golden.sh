#!/usr/bin/env bash
# Exports PNG screenshots of the Flutter app into golden_exports/.
# Each run creates a new timestamped folder per device and leaves older runs in place.
#
#   ./scripts/export_golden.sh all
#   ./scripts/export_golden.sh samsung_a14
#   ./scripts/export_golden.sh iphone_14_pro
#   ./scripts/export_golden.sh iphone_18_pro_max
#   ./scripts/export_golden.sh low_end
#   ./scripts/export_golden.sh high_end

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET="${1:-all}"

case "$TARGET" in
  all | samsung_a14 | iphone_14_pro | iphone_18_pro_max | low_end | high_end) ;;
  *)
    echo "Unknown device '$TARGET'." >&2
    echo "Use: all, samsung_a14, iphone_14_pro, iphone_18_pro_max, low_end, high_end" >&2
    exit 2
    ;;
esac

STAMP="$(date +%Y-%m-%d_%H-%M-%S)"
EXPORT_ROOT="$ROOT/golden_exports"
mkdir -p "$EXPORT_ROOT"

cd "$ROOT/apps/mobile"

echo "Checking local golden fixtures..."
flutter test test/golden/golden_training_data_test.dart

echo "Exporting screenshots ($TARGET) into $EXPORT_ROOT/${STAMP}_*"
flutter test test/golden/golden_export_test.dart \
  --dart-define="APP_ENV=prod" \
  --dart-define="GOLDEN_DEVICE=$TARGET" \
  --dart-define="GOLDEN_EXPORT_ROOT=$EXPORT_ROOT" \
  --dart-define="GOLDEN_STAMP=$STAMP" \
  --reporter expanded

echo
echo "Export folders:"
find "$EXPORT_ROOT" -maxdepth 1 -type d -name "${STAMP}_*" | sort
