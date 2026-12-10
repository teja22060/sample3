#!/usr/bin/env bash
# Full smoke QA: Newman + Playwright + Selenium + merged reports (headless). Linux/macOS CI.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

TAGS="${CUCUMBER_TAGS:-@smoke and not @requires-openai and not @api-only}"

echo "== Newman =="
npx --yes newman run postman/workspace-auth.postman_collection.json \
  -e postman/ci.postman_environment.json \
  --reporters cli,junit \
  --reporter-junit-export tests/reports/raw/newman/junit.xml

echo "== Playwright =="
cd tests/playwright
npm ci
npx playwright install chromium
export CUCUMBER_TAGS="$TAGS"
export UI_BASE_URL="${UI_BASE_URL:-http://localhost:5173}"
npm run test:smoke
cd "$ROOT"

echo "== Selenium =="
cd tests/selenium-java
mvn -q test -Dcucumber.filter.tags="$TAGS"
cd "$ROOT"

echo "== Reports =="
node scripts/merge-test-reports.mjs
node scripts/generate-playwright-gallery.mjs
echo "Artifacts: tests/reports/consolidated/ tests/reports/playwright-gallery/"