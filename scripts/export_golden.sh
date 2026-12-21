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
#   ./scripts/export_golden.sh high_end --full-height
#   ./scripts/export_golden.sh --full-height low_end

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET="all"
FULL_HEIGHT=false

for arg in "$@"; do
  case "$arg" in
    --full-height) FULL_HEIGHT=true ;;
    all | samsung_a14 | iphone_14_pro | iphone_18_pro_max | low_end | high_end)
      TARGET="$arg"
      ;;
    "")
      ;;
    *)
      echo "Unknown argument '$arg'." >&2
      echo "Use a device (all, samsung_a14, iphone_14_pro, iphone_18_pro_max, low_end, high_end) and optionally --full-height." >&2
      exit 2
      ;;
  esac
done

STAMP="$(date +%Y-%m-%d_%H-%M-%S)"
EXPORT_ROOT="$ROOT/golden_exports"
mkdir -p "$EXPORT_ROOT"

FLUTTER="$ROOT/.fvm/flutter_sdk/bin/flutter"
if [[ ! -x "$FLUTTER" ]]; then
  echo "Chýba Flutter z FVM. V koreni repozitára spusti: fvm use 3.44.6 --force" >&2
  exit 1
fi

cd "$ROOT/apps/mobile"

echo "Checking local golden fixtures..."
"$FLUTTER" test test/golden/golden_training_data_test.dart

EXTRA_DEFINES=()
if [[ "$FULL_HEIGHT" == true ]]; then
  EXTRA_DEFINES+=(--dart-define=GOLDEN_FULL_HEIGHT=true)
  echo "Exporting screenshots ($TARGET, full scroll height) into $EXPORT_ROOT/${STAMP}_*"
else
  echo "Exporting screenshots ($TARGET) into $EXPORT_ROOT/${STAMP}_*"
fi

"$FLUTTER" test test/golden/golden_export_test.dart \
  --dart-define="APP_ENV=prod" \
  --dart-define="GOLDEN_DEVICE=$TARGET" \
  --dart-define="GOLDEN_EXPORT_ROOT=$EXPORT_ROOT" \
  --dart-define="GOLDEN_STAMP=$STAMP" \
  "${EXTRA_DEFINES[@]}" \
  --reporter expanded

echo
echo "Export folders:"
find "$EXPORT_ROOT" -maxdepth 1 -type d -name "${STAMP}_*" | sort