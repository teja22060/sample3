#!/usr/bin/env bash
# Usage: ci-wait-http.sh <url> [timeout_seconds]
set -euo pipefail
url="${1:?URL required}"
timeout="${2:-120}"
deadline=$((SECONDS + timeout))
until curl -sf -o /dev/null "$url"; do
  if (( SECONDS >= deadline )); then
    echo "Timeout waiting for $url" >&2
    exit 1
  fi
  sleep 1
done
echo "OK $url"