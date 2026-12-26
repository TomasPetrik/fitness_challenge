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
#   ./scripts/export_golden.sh low_end --lang=ar
#   ./scripts/export_golden.sh all --lang=all
#
# Every state of the training ring on small and large displays, with a report
# of the texts that do not fit. All languages unless --lang names one:
#
#   ./scripts/export_golden.sh ring
#   ./scripts/export_golden.sh ring --lang=ru

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET="all"
FULL_HEIGHT=false
LANGUAGE=""

for arg in "$@"; do
  case "$arg" in
    --full-height) FULL_HEIGHT=true ;;
    --lang=sk | --lang=en | --lang=ru | --lang=ar | --lang=all) LANGUAGE="${arg#--lang=}" ;;
    all | samsung_a14 | iphone_14_pro | iphone_18_pro_max | low_end | high_end | ring)
      TARGET="$arg"
      ;;
    "")
      ;;
    *)
      echo "Unknown argument '$arg'." >&2
      echo "Use a device (all, samsung_a14, iphone_14_pro, iphone_18_pro_max, low_end, high_end) or ring, and optionally --full-height and --lang=sk|en|ru|ar|all." >&2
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

if [[ "$TARGET" == ring ]]; then
  OUT="$EXPORT_ROOT/${STAMP}_ring"
  mkdir -p "$OUT"
  FILES=(test/golden/golden_ring_{sk,en,ru,ar}_test.dart)
  if [[ -n "$LANGUAGE" && "$LANGUAGE" != all ]]; then
    FILES=("test/golden/golden_ring_${LANGUAGE}_test.dart")
  fi
  echo "Drawing the training ring (${LANGUAGE:-all languages}) into $OUT"
  "$FLUTTER" test "${FILES[@]}" -j 4 \
    --dart-define="GOLDEN_RING_ROOT=$OUT" \
    --reporter expanded
  exit 0
fi

echo "Checking local golden fixtures..."
"$FLUTTER" test test/golden/golden_training_data_test.dart

DEFINES=(
  --dart-define="APP_ENV=prod"
  --dart-define="GOLDEN_DEVICE=$TARGET"
  --dart-define="GOLDEN_EXPORT_ROOT=$EXPORT_ROOT"
  --dart-define="GOLDEN_STAMP=$STAMP"
)
if [[ "$FULL_HEIGHT" == true ]]; then
  DEFINES+=(--dart-define=GOLDEN_FULL_HEIGHT=true)
fi

LANGUAGES=("${LANGUAGE:-sk}")
if [[ "$LANGUAGE" == all ]]; then
  LANGUAGES=(sk en ru ar)
fi

for language in "${LANGUAGES[@]}"; do
  echo "Exporting screenshots ($TARGET, $language) into $EXPORT_ROOT/${STAMP}_*"
  "$FLUTTER" test test/golden/golden_export_test.dart \
    "${DEFINES[@]}" \
    --dart-define="GOLDEN_LANGUAGE=$language" \
    --reporter expanded
done

echo
echo "Export folders:"
find "$EXPORT_ROOT" -maxdepth 1 -type d -name "${STAMP}_*" | sort
