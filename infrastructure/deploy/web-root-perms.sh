#!/usr/bin/env bash
# Lets fch-api (user fchapi) publish plan *.html under WEB_ROOT while nginx serves as www-data.
# Safe to run after marketing rsync or on a fresh server.
set -euo pipefail

WEB_ROOT="${1:-/var/www/fitness-petrixon}"

if [[ ! -d "$WEB_ROOT" ]]; then
  echo "Missing directory: $WEB_ROOT" >&2
  exit 1
fi

if id fchapi >/dev/null 2>&1; then
  usermod -aG www-data fchapi
fi

chown www-data:www-data "$WEB_ROOT"
chmod 2775 "$WEB_ROOT"

echo "WEB_ROOT $WEB_ROOT: group www-data, mode 2775; fchapi in www-data (if user exists)."