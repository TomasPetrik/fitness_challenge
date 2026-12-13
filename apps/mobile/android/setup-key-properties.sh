#!/usr/bin/env bash
# Creates android/key.properties after verifying the upload keystore password.
# Uses a macOS dialog so the password is not echoed in the terminal.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
KEYSTORE="${KEYSTORE:-$HOME/.android-signing/fch/upload-keystore.jks}"
PROP="$ROOT/key.properties"
ALIAS="${ALIAS:-upload}"

if [[ ! -f "$KEYSTORE" ]]; then
  echo "Missing keystore: $KEYSTORE" >&2
  exit 1
fi

read_password() {
  /usr/bin/osascript <<'APPLESCRIPT'
set theAnswer to text returned of (display dialog "Heslo pre upload keystore (~/.android-signing/fch/upload-keystore.jks):" default answer "" with hidden answer buttons {"Zrušiť", "OK"} default button "OK")
return theAnswer
APPLESCRIPT
}

STORE_PASS="$(read_password)"
if [[ -z "$STORE_PASS" ]]; then
  echo "Empty password." >&2
  exit 1
fi

if ! keytool -list -keystore "$KEYSTORE" -alias "$ALIAS" -storepass "$STORE_PASS" -keypass "$STORE_PASS" >/dev/null 2>&1; then
  if ! keytool -list -keystore "$KEYSTORE" -storepass "$STORE_PASS" >/dev/null 2>&1; then
    echo "Heslo nesedí s keystore (alebo iný alias ako $ALIAS)." >&2
    exit 1
  fi
  KEY_PASS="$STORE_PASS"
else
  KEY_PASS="$STORE_PASS"
fi

umask 077
cat > "$PROP" <<EOF
storePassword=${STORE_PASS}
keyPassword=${KEY_PASS}
keyAlias=${ALIAS}
storeFile=${KEYSTORE}
EOF

echo "OK: $PROP (chmod 600)"
chmod 600 "$PROP"