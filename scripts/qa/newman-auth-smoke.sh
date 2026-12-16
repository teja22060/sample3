#!/usr/bin/env bash
# Run auth API smoke checks with Newman (Postman CLI).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
COLLECTION="$ROOT/docs/api/workspace-auth.postman_collection.json"
ENV_FILE="$ROOT/docs/api/workspace-auth.postman_environment.json"
REPORT_DIR="$ROOT/docs/qa/reports/local"
BASE_URL="${API_URL:-http://localhost:8000}"

if [[ ! -f "$COLLECTION" ]]; then
  echo "Missing $COLLECTION — run: make postman"
  exit 1
fi

if ! curl -sf "${BASE_URL}/api/health" >/dev/null; then
  echo "API not reachable at ${BASE_URL} — start with: make dev"
  exit 1
fi

mkdir -p "$REPORT_DIR"

exec npx --yes newman run "$COLLECTION" \
  -e "$ENV_FILE" \
  --env-var "baseUrl=${BASE_URL}" \
  --folder health \
  --folder login \
  --folder me \
  --reporters cli,junit \
  --reporter-junit-export "$REPORT_DIR/newman-auth.junit.xml" \
  "$@"