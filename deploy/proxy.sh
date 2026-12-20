#!/usr/bin/env bash
# Restart Caddy when deploy/Caddyfile changed since Caddy last started.
# Caddy reads the Caddyfile through a file mount, which keeps showing the old
# copy after `git reset`, so a plain reload is not enough.
set -euo pipefail
cd "$(dirname "$0")/.."

STAMP=.caddyfile.sha
NEW=$(sha256sum deploy/Caddyfile | cut -d' ' -f1)
OLD=$(cat "$STAMP" 2>/dev/null || true)
if [ "$NEW" != "$OLD" ]; then
  echo "==> Caddyfile changed: restarting Caddy"
  sudo docker compose -f docker-compose.prod.yml up -d --force-recreate caddy
  echo "$NEW" > "$STAMP"
fi
