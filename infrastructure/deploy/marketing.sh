#!/usr/bin/env bash
# Nahrá marketing web na VPS (PETRIK FITNESS CHALLENGE — fitness.petrixon.com).
# Po zmrazení vorkaut.com NESMIE cieľ smerovať na /var/www/vorkaut.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
SITE="$REPO_ROOT/apps/marketing"
cd "$SITE"

REMOTE_ROOT="${FITNESS_WEB_ROOT:-/var/www/fitness-petrixon}"
REMOTE_HOST="${FITNESS_DEPLOY_HOST:-root@72.61.158.103}"

if [[ "$REMOTE_ROOT" == *vorkaut* ]]; then
  echo "Zamietnuté: $REMOTE_ROOT vyzerá ako zmrazený Vorkaut web. Nastav FITNESS_WEB_ROOT=/var/www/fitness-petrixon" >&2
  exit 1
fi

echo "Skladám styles.css"
npx --yes tailwindcss@3.4.17 -c tailwind.config.js -i input.css -o styles.css --minify

# Celý program je platený obsah. Na web ide len ukážka s rovnakou adresou.
PREVIEW="$(mktemp -d)"
trap 'rm -rf "$PREVIEW"' EXIT
chmod 755 "$PREVIEW"
echo "Skladám ukážku programu"
node "$REPO_ROOT/tools/marketing/build-plan-preview.mjs" "$PREVIEW"

echo "Nahrávam na server ($REMOTE_ROOT)"
rsync -az \
  --exclude 'photos/' \
  --exclude 'media/' \
  --exclude 'input.css' \
  --exclude 'tailwind.config.js' \
  --exclude 'img/stitch-*' \
  --exclude '.DS_Store' \
  --exclude '*.md' \
  --exclude '/plan-profesional-2.html' \
  --exclude '/ru/plan-profesional-2.html' \
  ./ "$REMOTE_HOST:$REMOTE_ROOT/"
rsync -rlz "$PREVIEW/" "$REMOTE_HOST:$REMOTE_ROOT/"

ssh -o BatchMode=yes "$REMOTE_HOST" bash -s -- "$REMOTE_ROOT" <<'REMOTE'
set -euo pipefail
root="$1"
# Verejné kópie plného textu a interné poznámky z minulých nasadení.
rm -f "$root/plan-profesional.html" "$root/plan-profesional-2.structure.md" "$root/plan-scheduler.md"
chown -R www-data:www-data "$root"
if id fchapi >/dev/null 2>&1; then usermod -aG www-data fchapi; fi
chown www-data:www-data "$root"
chmod 2775 "$root"
REMOTE
echo "Hotovo: https://fitness.petrixon.com (súbory v $REMOTE_ROOT)"