#!/bin/sh
set -eu

# 1. Sync Render injected PORT -> Sub2API SERVER_PORT
export SERVER_HOST="${SERVER_HOST:-0.0.0.0}"
export SERVER_PORT="${PORT:-${SERVER_PORT:-10000}}"
export REDIS_HOST="${REDIS_HOST:-127.0.0.1}"
export REDIS_PORT="${REDIS_PORT:-6379}"

# 2. Start lightweight embedded Redis inside container (memory-only, capped at 48MB)
echo "[entrypoint] Starting embedded redis-server on 127.0.0.1:${REDIS_PORT}..."
redis-server \
  --bind 127.0.0.1 \
  --port "${REDIS_PORT}" \
  --protected-mode yes \
  --daemonize yes \
  --save "" \
  --appendonly no \
  --maxmemory 48mb \
  --maxmemory-policy allkeys-lru \
  --loglevel warning

# Wait until Redis responds to PING
i=0
while [ "$i" -lt 20 ]; do
  if redis-cli -h 127.0.0.1 -p "${REDIS_PORT}" ping >/dev/null 2>&1; then
    echo "[entrypoint] Embedded Redis is ready."
    break
  fi
  i=$((i + 1))
  sleep 0.5
done

if ! redis-cli -h 127.0.0.1 -p "${REDIS_PORT}" ping >/dev/null 2>&1; then
  echo "[entrypoint] ERROR: Embedded Redis failed to start." >&2
  exit 1
fi

# 3. Hand off to upstream Sub2API entrypoint (drops privileges to sub2api user)
echo "[entrypoint] Starting Sub2API on ${SERVER_HOST}:${SERVER_PORT}..."
exec /app/docker-entrypoint.sh /app/sub2api
