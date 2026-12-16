#!/usr/bin/env bash
# Install the API built from this checkout into dev or prod.
# Prod should normally get a binary already running on dev:
#   ./infrastructure/deploy/backend/promote.sh
#
# Usage: ./infrastructure/deploy/backend/deploy.sh dev|prod
set -euo pipefail

ENV_NAME="${1:-}"
if [[ "$ENV_NAME" != "dev" && "$ENV_NAME" != "prod" ]]; then
  echo "usage: $0 dev|prod" >&2
  exit 1
fi

REPO_ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
ROOT="$REPO_ROOT/apps/backend"
DEPLOY_DIR="$(cd "$(dirname "$0")" && pwd)"
SSH_TARGET="${FCH_SSH:-root@72.61.158.103}"
REMOTE_ROOT="/opt/fch-api/${ENV_NAME}"
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
UNIT="fch-api-${ENV_NAME}"

cd "$ROOT"
echo "Building linux/amd64 ${UNIT}"
GOOS=linux GOARCH=amd64 CGO_ENABLED=0 go build -o "/tmp/fch-api-${STAMP}" ./cmd/fch-api

echo "Uploading to ${SSH_TARGET}"
ssh -o BatchMode=yes "$SSH_TARGET" "mkdir -p ${REMOTE_ROOT}/releases /var/lib/fch-api/${ENV_NAME} /etc/fch-api"
scp -o BatchMode=yes "/tmp/fch-api-${STAMP}" "${SSH_TARGET}:${REMOTE_ROOT}/releases/fch-api-${STAMP}"
scp -o BatchMode=yes \
  "$DEPLOY_DIR/fch-api-dev.service" \
  "$DEPLOY_DIR/fch-api-prod.service" \
  "${SSH_TARGET}:/tmp/"

ssh -o BatchMode=yes "$SSH_TARGET" bash -s -- "$ENV_NAME" "$STAMP" <<'EOF'
set -euo pipefail
env_name="$1"
stamp="$2"
remote_root="/opt/fch-api/${env_name}"
chmod 755 "${remote_root}/releases/fch-api-${stamp}"
ln -sfn "${remote_root}/releases/fch-api-${stamp}" "${remote_root}/current"
install -m 644 /tmp/fch-api-dev.service /etc/systemd/system/fch-api-dev.service
install -m 644 /tmp/fch-api-prod.service /etc/systemd/system/fch-api-prod.service
rm -f /tmp/fch-api-dev.service /tmp/fch-api-prod.service
systemctl daemon-reload
if [[ ! -f "/etc/fch-api/${env_name}.env" ]]; then
  echo "Missing /etc/fch-api/${env_name}.env"
  echo "Copy infrastructure/deploy/backend/env.${env_name}.example there, set the secrets, then run this again."
  exit 2
fi
if ! id fchapi >/dev/null 2>&1; then
  echo "Create the fchapi user before deploying." >&2
  exit 1
fi
chown fchapi:fchapi "/var/lib/fch-api/${env_name}"
web_root="$(grep -E '^WEB_ROOT=' "/etc/fch-api/${env_name}.env" 2>/dev/null | cut -d= -f2- | tr -d '"' || true)"
if [[ -n "${web_root}" && -d "${web_root}" ]]; then
  if id fchapi >/dev/null 2>&1; then usermod -aG www-data fchapi; fi
  chown www-data:www-data "${web_root}"
  chmod 2775 "${web_root}"
fi
systemctl enable "fch-api-${env_name}"
systemctl restart "fch-api-${env_name}"
systemctl is-active "fch-api-${env_name}"
EOF

rm -f "/tmp/fch-api-${STAMP}"
echo "Deployed ${ENV_NAME} (${STAMP})"