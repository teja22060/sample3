.PHONY: help setup infra migrate backend frontend dev dev-selenium ci-selenium stop logs test-api test-e2e-playwright test-e2e-selenium test-qa

ROOT := $(abspath $(dir $(lastword $(MAKEFILE_LIST))))
BACKEND := $(ROOT)/backend
FRONTEND := $(ROOT)/frontend
VENV := $(BACKEND)/.venv
PYTHON := $(shell command -v python3.13 || command -v python3)
UVICORN := $(VENV)/bin/uvicorn
ALEMBIC := $(VENV)/bin/alembic
PIP := $(VENV)/bin/pip

help:
	@echo "Targets:"
	@echo "  make setup    Create venv, install Python + npm deps"
	@echo "  make infra    Start Postgres (docker compose)"
	@echo "  make migrate  Run Alembic migrations"
	@echo "  make backend  Run FastAPI (uvicorn)"
	@echo "  make frontend Run Vite dev server"
	@echo "  make dev      Infra + migrate + backend + frontend in this console"
	@echo "  make stop     Stop Docker infra"
	@echo "  make logs     Tail Postgres container logs"
	@echo "  make test-api            Newman Postman smoke"
	@echo "  make test-e2e-playwright Playwright @smoke (apps must be running)"
	@echo "  make test-e2e-selenium       Selenium @smoke (headed locally, visible Chrome)"
	@echo "  make test-e2e-selenium-fast  Selenium @smoke without @chat"
	@echo "  make test-e2e-selenium-regression  Selenium @regression + report"
	@echo "  make test-qa             Full QA pipeline + consolidated report"
	@echo "  make dev-selenium        Selenium @smoke headless (while make dev is running)"
	@echo "  make ci-selenium         Full CI stack + Selenium headless (Jenkins/GHA parity)"

setup:
	@test -n "$(PYTHON)" || (echo "Python 3.13+ required"; exit 1)
	@if [ ! -x "$(UVICORN)" ]; then \
		$(PYTHON) -m venv "$(VENV)"; \
		"$(PIP)" install -r "$(BACKEND)/requirements.txt"; \
	fi
	@cd "$(FRONTEND)" && npm install

infra:
	@cd "$(ROOT)" && docker compose up -d
	@echo "Waiting for Postgres..."
	@for i in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20; do \
		if docker compose -f "$(ROOT)/docker-compose.yml" exec -T postgres pg_isready -U workspace -d workspace_auth >/dev/null 2>&1; then \
			echo "Postgres is ready."; \
			exit 0; \
		fi; \
		sleep 1; \
	done; \
	echo "Postgres did not become ready in time."; exit 1

migrate: setup
	@cd "$(BACKEND)" && "$(ALEMBIC)" upgrade head

backend: setup
	@cd "$(BACKEND)" && "$(UVICORN)" app.main:app --reload --host 0.0.0.0 --port 8000

frontend: setup
	@cd "$(FRONTEND)" && npm run dev -- --host 127.0.0.1 --port 5173

# Starts Postgres, migrates, then runs API + Vite together (Ctrl+C stops both app processes).
dev: setup infra migrate
	@echo "API  → http://localhost:8000"
	@echo "UI   → http://localhost:5173"
	@echo "In another terminal: make dev-selenium  (headless UI smoke against this stack)"
	@echo "Ctrl+C stops backend and frontend (Postgres keeps running; use make stop)."
	@trap 'kill 0' EXIT INT TERM; \
		( cd "$(BACKEND)" && "$(UVICORN)" app.main:app --reload --host 0.0.0.0 --port 8000 ) & \
		( cd "$(FRONTEND)" && npm run dev -- --host 127.0.0.1 --port 5173 ) & \
		wait

stop:
	@cd "$(ROOT)" && docker compose down

logs:
	@cd "$(ROOT)" && docker compose logs -f postgres

test-api: setup
	@cd "$(ROOT)" && npm install && QA_REPORT_DIR="$(ROOT)/docs/qa/reports/local" node scripts/run-newman.mjs

test-e2e-playwright: setup
	@cd "$(FRONTEND)" && npm install && npx playwright install chromium && PW_SKIP_WEBSERVER=1 npm run test:e2e:smoke

test-e2e-selenium:
	@bash "$(ROOT)/scripts/run-selenium-smoke.sh"

test-e2e-selenium-fast:
	@SELENIUM_TAGS="@smoke and @selenium and not @chat" bash "$(ROOT)/scripts/run-selenium-smoke.sh"

test-e2e-selenium-regression:
	@mvn -q -f "$(ROOT)/tests/selenium-java" test -Dtest=RunRegressionTest -DbaseUrl=http://127.0.0.1:5173
	@node "$(ROOT)/scripts/build-selenium-report.mjs" \
		"$(ROOT)/tests/selenium-java/target/cucumber-reports/cucumber-regression.json" \
		"$(ROOT)/docs/qa/reports/local/selenium-regression.html"

test-qa:
	@bash "$(ROOT)/scripts/run-qa.sh"

# Headless Selenium while API+UI from `make dev` are already up (local CI-style check).
dev-selenium:
	@for i in 1 2 3 4 5 6 7 8 9 10; do \
		curl -sf http://127.0.0.1:8000/api/health >/dev/null && curl -sf http://127.0.0.1:5173/ >/dev/null && break; \
		if [ $$i -eq 10 ]; then echo "Start make dev first (API :8000, UI :5173)."; exit 1; fi; \
		sleep 1; \
	done
	@CI=true bash "$(ROOT)/scripts/run-selenium-smoke.sh"

# One-shot: docker + migrate + apps + Selenium headless (same as Jenkins/GitHub Actions).
ci-selenium:
	@chmod +x "$(ROOT)/scripts/run-selenium-ci.sh" "$(ROOT)/scripts/run-selenium-smoke.sh"
	@bash "$(ROOT)/scripts/run-selenium-ci.sh"
