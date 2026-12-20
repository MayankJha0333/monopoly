#!/usr/bin/env bash
# Move the VM to a new version of the game and restart it.
#   bash deploy/update.sh            # latest main from GitHub
#   bash deploy/update.sh <commit>   # a specific commit (used by GitHub Actions; also a rollback)
# The old version keeps running until the new one has built.
set -euo pipefail
cd "$(dirname "$0")/.."

REF="${1:-origin/main}"
COMPOSE="sudo docker compose -f docker-compose.prod.yml"
DOMAIN=$(grep -s '^DOMAIN=' .env | cut -d= -f2- || true)
DOMAIN="${DOMAIN:-rentrush.in}"

echo "==> Fetching $REF"
git fetch --prune --quiet origin
git reset --hard --quiet "$REF"
git log -1 --format='    %h %s (%an, %ar)'

echo "==> Building"
$COMPOSE build app

echo "==> Restarting"
$COMPOSE up -d --remove-orphans
bash deploy/proxy.sh

# The page may live on Vercel, so ask the game server itself: api.<domain> first,
# then <domain> (before the move). Only the server's own JSON counts as an answer.
healthy() {
  for host in "api.$DOMAIN" "$DOMAIN"; do
    curl -fsS --max-time 5 "https://$host/healthz" 2>/dev/null | grep -q '"ok":true' && return 0
  done
  return 1
}

echo "==> Waiting for the game to answer"
for _ in $(seq 1 30); do
  if healthy; then
    sudo docker image prune -f >/dev/null
    $COMPOSE ps
    echo "Updated: the game server is live on $(git rev-parse --short HEAD)."
    exit 0
  fi
  sleep 3
done
$COMPOSE ps
$COMPOSE logs app --tail 40
echo "!! /healthz on api.$DOMAIN and $DOMAIN did not answer after the update."
exit 1
