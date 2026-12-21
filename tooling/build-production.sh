#!/usr/bin/env bash
# Produkčný Flutter build (APP_ENV=prod). Predvolene Android App Bundle pre Google Play.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
ROOT="$REPO_ROOT/apps/mobile"
cd "$ROOT"

PLATFORM="${PLATFORM:-android}"
SETUP_SIGNING=0
BUILD_APK=0

usage() {
  cat <<'EOF'
Použitie: ./build-production.sh [možnosti]

Možnosti:
  --android         AAB pre Google Play (predvolené)
  --apk             Release APK namiesto AAB (test / sideload)
  --ios             IPA (vyžaduje Xcode a podpis v Apple Developer)
  --all             Android AAB + iOS IPA
  --setup-signing   Pred buildom spustí android/setup-key-properties.sh (macOS)
  -h, --help        Táto nápoveda

Príklady:
  ./build-production.sh
  ./build-production.sh --setup-signing
  ./build-production.sh --ios
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --android) PLATFORM=android ;;
    --apk) PLATFORM=android; BUILD_APK=1 ;;
    --ios) PLATFORM=ios ;;
    --all) PLATFORM=all ;;
    --setup-signing) SETUP_SIGNING=1 ;;
    -h | --help)
      usage
      exit 0
      ;;
    *)
      echo "Neznámy argument: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
  shift
done

DART_DEFINES=(--dart-define=APP_ENV=prod)

FLUTTER="$REPO_ROOT/.fvm/flutter_sdk/bin/flutter"

require_flutter() {
  if [[ ! -x "$FLUTTER" ]]; then
    echo "Chýba Flutter z FVM. V koreni repozitára spusti: fvm use 3.44.6 --force" >&2
    exit 1
  fi
}

app_version() {
  sed -n 's/^version:[[:space:]]*//p' pubspec.yaml | head -1
}

ensure_android_signing() {
  local prop="$ROOT/android/key.properties"
  if [[ -f "$prop" ]]; then
    return 0
  fi
  if [[ "$SETUP_SIGNING" == 1 ]] && [[ "$(uname -s)" == Darwin ]]; then
    "$ROOT/android/setup-key-properties.sh"
    return 0
  fi
  echo "Chýba android/key.properties — Play nesmie dostať debug podpis." >&2
  echo "Na macOS: ./build-production.sh --setup-signing" >&2
  echo "Alebo: ./android/setup-key-properties.sh" >&2
  exit 1
}

warn_if_debug_signed_aab() {
  local aab="$1"
  if ! command -v keytool >/dev/null; then
    return 0
  fi
  if keytool -printcert -jarfile "$aab" 2>/dev/null | grep -q 'CN=Android Debug'; then
    echo "VAROVANIE: AAB je podpísaný Android Debug certifikátom." >&2
    exit 1
  fi
}

build_android() {
  ensure_android_signing
  if [[ "$BUILD_APK" == 1 ]]; then
    "$FLUTTER" build apk --release "${DART_DEFINES[@]}"
    echo ""
    echo "APK: $ROOT/build/app/outputs/flutter-apk/app-release.apk"
    return 0
  fi

  "$FLUTTER" build appbundle --release "${DART_DEFINES[@]}"
  local aab="$ROOT/build/app/outputs/bundle/release/app-release.aab"
  warn_if_debug_signed_aab "$aab"
  if command -v jarsigner >/dev/null; then
    jarsigner -verify "$aab" >/dev/null
    echo "Podpis: jarsigner verify OK"
  fi
  echo ""
  echo "AAB: $aab"
}

build_ios() {
  "$FLUTTER" build ipa --release "${DART_DEFINES[@]}"
  echo ""
  echo "IPA: pozri výstup vyššie (build/ios/ipa/)"
}

require_flutter
echo "Produkčný build — APP_ENV=prod, verzia $(app_version)"
echo ""

"$FLUTTER" pub get

case "$PLATFORM" in
  android) build_android ;;
  ios) build_ios ;;
  all)
    build_android
    build_ios
    ;;
  *)
    echo "Neplatná platforma: $PLATFORM" >&2
    exit 1
    ;;
esac

echo ""
echo "Hotovo."