#!/usr/bin/env bash
# Nahrá web na VPS (PETRIK FITNESS CHALLENGE — fitness.petrixon.com).
# Po zmrazení vorkaut.com NESMIE cieľ smerovať na /var/www/vorkaut.
set -euo pipefail

cd "$(dirname "$0")"

REMOTE_ROOT="${FITNESS_WEB_ROOT:-/var/www/fitness-petrixon}"
REMOTE_HOST="${FITNESS_DEPLOY_HOST:-root@72.61.158.103}"

if [[ "$REMOTE_ROOT" == *vorkaut* ]]; then
  echo "Zamietnuté: $REMOTE_ROOT vyzerá ako zmrazený Vorkaut web. Nastav FITNESS_WEB_ROOT=/var/www/fitness-petrixon" >&2
  exit 1
fi

echo "Skladám styles.css"
npx --yes tailwindcss@3.4.17 -c tailwind.config.js -i input.css -o styles.css --minify

echo "Nahrávam na server ($REMOTE_ROOT)"
rsync -az \
  --exclude 'photos/' \
  --exclude 'media/' \
  --exclude 'deploy.sh' \
  --exclude 'input.css' \
  --exclude 'tailwind.config.js' \
  --exclude 'img/stitch-*' \
  --exclude '.DS_Store' \
  ./ "$REMOTE_HOST:$REMOTE_ROOT/"

ssh -o BatchMode=yes "$REMOTE_HOST" "chown -R www-data:www-data $REMOTE_ROOT"
echo "Hotovo: https://fitness.petrixon.com (súbory v $REMOTE_ROOT)"