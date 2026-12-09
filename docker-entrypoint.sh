#!/bin/sh
set -e

DATA_PATH="${DATA_DIR:-/app/data}"
mkdir -p "$DATA_PATH" 2>/dev/null || true

# Seed initial data files if the target directory/volume is empty
if [ -d /app/data-seed ]; then
  if [ ! -f "$DATA_PATH/price-history.jsonl" ] && [ -f /app/data-seed/price-history.jsonl ]; then
    cp /app/data-seed/price-history.jsonl "$DATA_PATH/price-history.jsonl" 2>/dev/null || true
  fi
  if [ ! -f "$DATA_PATH/subscriptions.json" ] && [ -f /app/data-seed/subscriptions.json ]; then
    cp /app/data-seed/subscriptions.json "$DATA_PATH/subscriptions.json" 2>/dev/null || true
  fi
fi

# Ensure mounted AWS EBS/EFS/host volumes are writable by the non-root node user
if [ "$(id -u)" = "0" ]; then
  chown -R node:node "$DATA_PATH" 2>/dev/null || true
  exec su-exec node "$@"
fi

exec "$@"

