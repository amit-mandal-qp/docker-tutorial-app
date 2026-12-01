#!/usr/bin/env bash
# Runs on the office server. Pulls :latest and recreates the container if the image changed.
set -euo pipefail

IMAGE="amitmandalo07/docker-tutorial-app:latest"
NAME="tutorial"

docker pull -q "$IMAGE" >/dev/null
NEW_ID=$(docker image inspect -f '{{.Id}}' "$IMAGE")
CUR_ID=$(docker inspect -f '{{.Image}}' "$NAME" 2>/dev/null || echo none)

if [ "$NEW_ID" = "$CUR_ID" ]; then
  exit 0
fi

echo "$(date -Is) new image $NEW_ID (was $CUR_ID), redeploying"
docker rm -f "$NAME" >/dev/null 2>&1 || true
docker run -d --name "$NAME" --restart unless-stopped \
  -p 127.0.0.1:3000:3000 "$IMAGE" >/dev/null

sleep 3
if curl -fsS http://127.0.0.1:3000/health >/dev/null; then
  echo "$(date -Is) deploy OK"
else
  echo "$(date -Is) deploy FAILED health check" >&2
  exit 1
fi
docker image prune -f >/dev/null
