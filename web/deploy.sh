#!/usr/bin/env bash
# Nahrá web na VPS. Spustenie: ./web/deploy.sh
set -euo pipefail

cd "$(dirname "$0")"

echo "Skladám styles.css"
npx --yes tailwindcss@3.4.17 -c tailwind.config.js -i input.css -o styles.css --minify

echo "Nahrávam na server"
rsync -az \
  --exclude 'photos/' \
  --exclude 'media/' \
  --exclude 'deploy.sh' \
  --exclude 'input.css' \
  --exclude 'tailwind.config.js' \
  --exclude 'img/stitch-*' \
  --exclude '.DS_Store' \
  ./ root@72.61.158.103:/var/www/vorkaut/

ssh -o BatchMode=yes root@72.61.158.103 'chown -R www-data:www-data /var/www/vorkaut'
echo "Hotovo: https://vorkaut.com"
