#!/usr/bin/env bash
# Run Selenium @smoke, copy artifacts, emit single-page selenium-report.html
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SELENIUM="$ROOT/tests/selenium-java"
REPORT_DIR="${SELENIUM_REPORT_DIR:-$ROOT/docs/qa/reports/local}"
BASE_URL="${SELENIUM_BASE_URL:-http://127.0.0.1:5173}"
API_URL="${SELENIUM_API_URL:-http://127.0.0.1:8000}"

mkdir -p "$REPORT_DIR/selenium"

EXTRA_TAGS="${SELENIUM_TAGS:-}"
MVN_TAGS=()
if [[ -n "$EXTRA_TAGS" ]]; then
  MVN_TAGS=(-Dcucumber.filter.tags="$EXTRA_TAGS")
fi

set +e
HEADLESS_PROP=()
if [[ -n "${CI:-}" ]]; then
  HEADLESS_PROP=(-Dheadless=true)
else
  HEADLESS_PROP=(-Dheadless=false)
fi
mvn -q -f "$SELENIUM" test -Dtest=RunSmokeTest -DbaseUrl="$BASE_URL" -DapiBaseUrl="$API_URL" \
  "${HEADLESS_PROP[@]}" "${MVN_TAGS[@]}"
MVN_EXIT=$?
set -e

cp -f "$SELENIUM/target/cucumber-reports/cucumber.html" "$REPORT_DIR/selenium/" 2>/dev/null || true
cp -f "$SELENIUM/target/cucumber-reports/cucumber.json" "$REPORT_DIR/selenium/" 2>/dev/null || true
cp -f "$SELENIUM/target/cucumber-reports/cucumber.junit.xml" "$REPORT_DIR/selenium/" 2>/dev/null || true
if [[ -d "$SELENIUM/target/screenshots" ]]; then
  mkdir -p "$REPORT_DIR/selenium/screenshots"
  cp -f "$SELENIUM/target/screenshots/"*.png "$REPORT_DIR/selenium/screenshots/" 2>/dev/null || true
fi

node "$ROOT/scripts/build-selenium-report.mjs" \
  "$REPORT_DIR/selenium/cucumber.json" \
  "$REPORT_DIR/selenium/selenium-report.html" \
  --screenshots screenshots

echo "Selenium report: $REPORT_DIR/selenium/selenium-report.html"
exit "$MVN_EXIT"