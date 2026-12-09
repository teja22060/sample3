#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

TIMESTAMP="$(date +%Y%m%d-%H%M%S)"
OUT="$ROOT/docs/qa/reports/run-$TIMESTAMP"
mkdir -p "$OUT/playwright" "$OUT/selenium"

if [[ -f "$ROOT/.env" ]]; then
  set -a
  # shellcheck disable=SC1091
  source "$ROOT/.env"
  set +a
fi

export QA_REPORT_DIR="$OUT"
export PW_REPORT_DIR="$OUT/playwright"
export PW_JUNIT="$OUT/playwright/playwright-junit.xml"
export PW_SKIP_WEBSERVER=1

echo "==> Postgres + migrations"
make infra migrate >/dev/null

echo "==> Starting backend and frontend"
trap 'kill $(jobs -p) 2>/dev/null || true' EXIT
make backend >/tmp/sample3-qa-api.log 2>&1 &
make frontend >/tmp/sample3-qa-ui.log 2>&1 &

for i in $(seq 1 60); do
  if curl -sf "http://127.0.0.1:8000/api/health" >/dev/null && curl -sf "http://127.0.0.1:5173/" >/dev/null; then
    break
  fi
  sleep 1
done

echo "==> Newman"
if [[ ! -d "$ROOT/node_modules" ]]; then npm install --prefix "$ROOT"; fi
QA_REPORT_DIR="$OUT" node "$ROOT/scripts/run-newman.mjs"

echo "==> Playwright"
if [[ ! -d "$ROOT/frontend/node_modules/@playwright" ]]; then
  npm install --prefix "$ROOT/frontend"
  npx --prefix "$ROOT/frontend" playwright install chromium
fi
npm run test:e2e:smoke --prefix "$ROOT/frontend"

echo "==> Selenium (Maven @smoke)"
SELENIUM_REPORT_DIR="$OUT" SELENIUM_BASE_URL=http://127.0.0.1:5173 bash "$ROOT/scripts/run-selenium-smoke.sh" || SELENIUM_FAIL=1
SELENIUM_FAIL="${SELENIUM_FAIL:-0}"

echo "==> Consolidated index"
node "$ROOT/scripts/build-qa-report.mjs" "$OUT"
ln -sfn "$OUT" "$ROOT/docs/qa/reports/latest"

if [[ "${SELENIUM_FAIL:-0}" -ne 0 ]]; then
  echo "Selenium tests had failures (see $OUT/selenium/selenium-report.html)"
  exit 1
fi
echo "Done: $OUT/index.html (single consolidated QA page)"