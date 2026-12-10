#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
for pidfile in "$ROOT/tests/reports/raw/api.pid" "$ROOT/tests/reports/raw/ui.pid"; do
  if [[ -f "$pidfile" ]]; then
    kill "$(cat "$pidfile")" 2>/dev/null || true
    rm -f "$pidfile"
  fi
done
cd "$ROOT"
docker compose down -v 2>/dev/null || docker compose down || true