.PHONY: help setup infra migrate backend frontend dev stop logs \
	test-api test-newman test-e2e-js test-e2e-java qa-smoke qa-wait-api

ROOT := $(abspath $(dir $(lastword $(MAKEFILE_LIST))))
BACKEND := $(ROOT)/backend
FRONTEND := $(ROOT)/frontend
SELENIUM := $(ROOT)/tests/selenium-java
VENV := $(BACKEND)/.venv
PYTHON := $(shell command -v python3.13 || command -v python3)
UVICORN := $(VENV)/bin/uvicorn
ALEMBIC := $(VENV)/bin/alembic
PIP := $(VENV)/bin/pip
PYTEST := $(VENV)/bin/pytest
NEWMAN := $(shell command -v newman 2>/dev/null)
API_URL ?= http://127.0.0.1:8000
UI_URL ?= http://127.0.0.1:5173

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
	@echo "  make test-api      pytest -m smoke (needs Postgres)"
	@echo "  make test-newman   Postman smoke (API must be up)"
	@echo "  make test-e2e-js   Playwright @smoke (UI must be up)"
	@echo "  make test-e2e-java Cucumber/Selenium @smoke (UI must be up)"
	@echo "  make qa-smoke      infra + migrate + stack + all smoke suites"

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
	@echo "Ctrl+C stops backend and frontend (Postgres keeps running; use make stop)."
	@trap 'kill 0' EXIT INT TERM; \
		( cd "$(BACKEND)" && "$(UVICORN)" app.main:app --reload --host 0.0.0.0 --port 8000 ) & \
		( cd "$(FRONTEND)" && npm run dev -- --host 127.0.0.1 --port 5173 ) & \
		wait

stop:
	@cd "$(ROOT)" && docker compose down

logs:
	@cd "$(ROOT)" && docker compose logs -f postgres

qa-wait-api:
	@for i in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30; do \
		if curl -sf "$(API_URL)/api/health" >/dev/null 2>&1; then exit 0; fi; \
		sleep 1; \
	done; \
	echo "API not reachable at $(API_URL)"; exit 1

test-api: setup infra migrate test-api-run

test-api-run:
	@cd "$(BACKEND)" && MCP_ENABLED=false "$(PYTEST)" -m smoke -q

test-newman: qa-wait-api
	@test -n "$(NEWMAN)" || (echo "Install Newman: npm install -g newman (after nvm use)"; exit 1)
	@newman run "$(ROOT)/postman/sample3.postman_collection.json" \
		-e "$(ROOT)/postman/local.postman_environment.json"

test-e2e-js: setup
	@cd "$(FRONTEND)" && npx playwright test --grep @smoke

test-e2e-java:
	@cd "$(SELENIUM)" && mvn -q -Dtest=RunSmokeTest test

# Starts API + UI, runs API-first smoke (pytest → Newman → Playwright → Selenium), then stops app processes.
qa-smoke: setup infra migrate
	@echo "Starting API $(API_URL) and UI $(UI_URL) for smoke..."
	@trap 'kill 0' EXIT INT TERM; \
		( cd "$(BACKEND)" && MCP_ENABLED=false "$(UVICORN)" app.main:app --host 127.0.0.1 --port 8000 ) & \
		( cd "$(FRONTEND)" && npm run dev -- --host 127.0.0.1 --port 5173 ) & \
		$(MAKE) qa-wait-api; \
		$(MAKE) test-api-run; \
		$(MAKE) test-newman; \
		$(MAKE) test-e2e-js E2E_BASE_URL="$(UI_URL)"; \
		CI=true E2E_BASE_URL="$(UI_URL)" $(MAKE) test-e2e-java; \
		wait
