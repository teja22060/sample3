#!/usr/bin/env bash
# CI entry: Postgres + migrate + API/UI + Selenium @smoke (headless) + reports under docs/qa/reports/ci/
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

export CI=true
TIMESTAMP="$(date +%Y%m%d-%H%M%S)"
export SELENIUM_REPORT_DIR="${SELENIUM_REPORT_DIR:-$ROOT/docs/qa/reports/ci-$TIMESTAMP}"

if [[ -f "$ROOT/.env" ]]; then
  set -a
  # shellcheck disable=SC1091
  source "$ROOT/.env"
  set +a
fi

export JWT_SECRET="${JWT_SECRET:-ci-test-secret}"

echo "==> Setup dependencies"
make setup

echo "==> Postgres + migrations"
make infra migrate

echo "==> Start API and UI"
trap 'kill $(jobs -p) 2>/dev/null || true' EXIT
make backend >/tmp/sample3-selenium-ci-api.log 2>&1 &
make frontend >/tmp/sample3-selenium-ci-ui.log 2>&1 &

for i in $(seq 1 90); do
  if curl -sf "http://127.0.0.1:8000/api/health" >/dev/null && curl -sf "http://127.0.0.1:5173/" >/dev/null; then
    echo "Apps ready."
    break
  fi
  if [[ "$i" -eq 90 ]]; then
    echo "API/UI did not become ready in time."
    tail -30 /tmp/sample3-selenium-ci-api.log || true
    tail -30 /tmp/sample3-selenium-ci-ui.log || true
    exit 1
  fi
  sleep 2
done

echo "==> Selenium Cucumber @smoke (headless)"
bash "$ROOT/scripts/run-selenium-smoke.sh"

echo "Report: $SELENIUM_REPORT_DIR/selenium/selenium-report.html"