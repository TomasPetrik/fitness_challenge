#!/usr/bin/env bash
# Copy the binary that is currently running in dev onto prod and restart prod.
# Does not rebuild. Prod keeps /etc/fch-api/prod.env.
#
# Usage: ./infrastructure/deploy/backend/promote.sh
set -euo pipefail

SSH_TARGET="${FCH_SSH:-root@72.61.158.103}"
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"

echo "Promoting the dev binary to prod on ${SSH_TARGET}"
ssh -o BatchMode=yes "$SSH_TARGET" bash -s -- "$STAMP" <<'EOF'
set -euo pipefail
stamp="$1"
dev_bin="$(readlink -f /opt/fch-api/dev/current)"
if [[ ! -x "$dev_bin" ]]; then
  echo "Dev has no current binary. Deploy dev first." >&2
  exit 1
fi
if [[ ! -f /etc/fch-api/prod.env ]]; then
  echo "Missing /etc/fch-api/prod.env" >&2
  exit 2
fi
mkdir -p /opt/fch-api/prod/releases /var/lib/fch-api/prod
install -m 755 "$dev_bin" "/opt/fch-api/prod/releases/fch-api-${stamp}"
ln -sfn "/opt/fch-api/prod/releases/fch-api-${stamp}" /opt/fch-api/prod/current
chown fchapi:fchapi /var/lib/fch-api/prod
systemd-run --wait --pipe -p User=fchapi -p EnvironmentFile=/etc/fch-api/prod.env \
  /opt/fch-api/prod/current migrate up
systemctl enable fch-api-prod
systemctl restart fch-api-prod
systemctl is-active fch-api-prod
echo "Prod is now ${stamp}, copied from ${dev_bin}"
EOF
