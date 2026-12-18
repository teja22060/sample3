.PHONY: help setup infra migrate backend frontend dev stop-dev stop logs openapi postman

ROOT := $(abspath $(dir $(lastword $(MAKEFILE_LIST))))
BACKEND := $(ROOT)/backend
FRONTEND := $(ROOT)/frontend
VENV := $(BACKEND)/.venv
PYTHON := $(shell command -v python3.13 || command -v python3)
UVICORN := $(VENV)/bin/uvicorn
ALEMBIC := $(VENV)/bin/alembic
PIP := $(VENV)/bin/pip

SELENIUM := $(ROOT)/tests/selenium-java
HDFC_MOTOR_SELENIUM := $(ROOT)/tests/selenium-java-hdfc-ergo-motor
SELENIUM_BASE_URL ?= http://127.0.0.1:5173
SELENIUM_API_URL ?= http://127.0.0.1:8000
API_URL ?= http://localhost:8000
HDFC_MOTOR_URL ?= https://motor.hdfcergo.com
BACKEND_PORT ?= 8000
FRONTEND_PORT ?= 5173

help:
	@echo "Targets:"
	@echo "  make setup    Create venv, install Python + npm deps"
	@echo "  make infra    Start Postgres (docker compose)"
	@echo "  make migrate  Run Alembic migrations"
	@echo "  make backend  Run FastAPI (uvicorn)"
	@echo "  make frontend Run Vite dev server"
	@echo "  make dev      Infra + migrate + backend + frontend in this console"
	@echo "  make stop-dev Kill sample3 API/UI processes on ports $(BACKEND_PORT)/$(FRONTEND_PORT)"
	@echo "  make stop     Stop Docker infra"
	@echo "  make logs     Tail Postgres container logs"
	@echo "  make openapi  Export OpenAPI JSON + HTML + Postman to docs/api/"
	@echo "  make postman  Export Postman collection only (needs OpenAPI JSON)"
	@echo "  make test-api-smoke-auth  Newman smoke: health + login + me (needs make dev)"
	@echo "  make test-e2e-selenium      All @selenium Cucumber scenarios (needs dev stack)"
	@echo "  make test-e2e-selenium-smoke  @smoke @selenium only"
	@echo "  make test-e2e-selenium-fast @smoke @selenium excluding @chat"
	@echo "  make test-e2e-hdfc-motor-smoke  HDFC ERGO motor @smoke (external site)"
	@echo "  make test-e2e-hdfc-motor-calc    HDFC ERGO premium/IDV @calc only"

setup:
	@test -n "$(PYTHON)" || (echo "Python 3.13+ required"; exit 1)
	@if [ ! -x "$(UVICORN)" ]; then \
		$(PYTHON) -m venv "$(VENV)"; \
		"$(PIP)" install -r "$(BACKEND)/requirements.txt"; \
	fi
	@cd "$(FRONTEND)" && npm install

# Shell POSTGRES_PORT (e.g. from another docker stack) overrides compose's .env file unless we source .env here.
define load_project_env
set -a && [ -f "$(ROOT)/.env" ] && . "$(ROOT)/.env" && set +a
endef

# Release dev server ports held by a previous make dev (or backend/frontend) in this repo.
define free_dev_port
port="$(1)"; \
pids=$$(lsof -tiTCP:$$port -sTCP:LISTEN 2>/dev/null || true); \
if [ -n "$$pids" ]; then \
  for pid in $$pids; do \
    cmd=$$(ps -p $$pid -o command= 2>/dev/null || true); \
    if echo "$$cmd" | grep -qE 'sample3|app\.main:app'; then \
      echo "  Stopping dev process $$pid on port $$port"; \
      kill -TERM $$pid 2>/dev/null || true; \
    else \
      echo "ERROR: port $$port is in use by PID $$pid (not sample3)."; \
      echo "       $$cmd"; \
      echo "       Stop that process or run: make dev BACKEND_PORT=8001 FRONTEND_PORT=5174"; \
      exit 1; \
    fi; \
  done; \
  sleep 0.5; \
  pids=$$(lsof -tiTCP:$$port -sTCP:LISTEN 2>/dev/null || true); \
  for pid in $$pids; do \
    kill -KILL $$pid 2>/dev/null || true; \
  done; \
  sleep 0.2; \
fi
endef

stop-dev:
	@echo "Freeing dev ports $(BACKEND_PORT) / $(FRONTEND_PORT)..."
	@pkill -f "$(ROOT)/backend/.venv/bin/uvicorn app.main:app" 2>/dev/null || true
	@pkill -f "$(ROOT)/backend.*uvicorn app.main:app" 2>/dev/null || true
	@pkill -f "$(ROOT)/frontend/node_modules/.bin/vite" 2>/dev/null || true
	@pkill -f "$(ROOT)/frontend.*vite --host 127.0.0.1 --port $(FRONTEND_PORT)" 2>/dev/null || true
	@$(call free_dev_port,$(BACKEND_PORT))
	@$(call free_dev_port,$(FRONTEND_PORT))

infra:
	@$(load_project_env) && cd "$(ROOT)" && docker compose up -d --remove-orphans
	@$(load_project_env) && echo "Postgres → localhost:$${POSTGRES_PORT:-5434}"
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
	@$(load_project_env) && cd "$(BACKEND)" && "$(ALEMBIC)" upgrade head

backend: setup stop-dev
	@$(load_project_env) && cd "$(BACKEND)" && "$(UVICORN)" app.main:app --reload --host 0.0.0.0 --port $(BACKEND_PORT)

frontend: setup stop-dev
	@cd "$(FRONTEND)" && npm run dev -- --host 127.0.0.1 --port $(FRONTEND_PORT) --strictPort

# Starts Postgres, migrates, then runs API + Vite together (Ctrl+C stops both app processes).
dev: setup stop-dev infra migrate stop-dev
	@echo "API  → http://localhost:$(BACKEND_PORT)"
	@echo "UI   → http://localhost:$(FRONTEND_PORT)"
	@echo "Ctrl+C stops backend and frontend (Postgres keeps running; use make stop)."
	@$(load_project_env) && trap 'kill 0' EXIT INT TERM; \
		( cd "$(BACKEND)" && "$(UVICORN)" app.main:app --reload --host 0.0.0.0 --port $(BACKEND_PORT) ) & \
		( cd "$(FRONTEND)" && npm run dev -- --host 127.0.0.1 --port $(FRONTEND_PORT) --strictPort ) & \
		wait

stop:
	@$(load_project_env) && cd "$(ROOT)" && docker compose down

logs:
	@$(load_project_env) && cd "$(ROOT)" && docker compose logs -f postgres

openapi: setup
	@$(VENV)/bin/python "$(ROOT)/scripts/export_openapi.py"

postman: setup
	@$(VENV)/bin/python "$(ROOT)/scripts/export_postman_collection.py"

.PHONY: test-api-smoke-auth
test-api-smoke-auth:
	@API_URL="$(API_URL)" "$(ROOT)/scripts/qa/newman-auth-smoke.sh"

.PHONY: test-e2e-selenium test-e2e-selenium-smoke test-e2e-selenium-fast test-e2e-hdfc-motor-smoke test-e2e-hdfc-motor-calc test-e2e-hdfc-motor

test-e2e-selenium:
	@cd "$(SELENIUM)" && mvn -q test -Dtest=RunAllTest \
		-DbaseUrl="$(SELENIUM_BASE_URL)" -DapiUrl="$(SELENIUM_API_URL)"

test-e2e-selenium-smoke:
	@cd "$(SELENIUM)" && mvn -q test -Dtest=RunSmokeTest \
		-DbaseUrl="$(SELENIUM_BASE_URL)" -DapiUrl="$(SELENIUM_API_URL)"

test-e2e-selenium-fast:
	@cd "$(SELENIUM)" && mvn -q test -Dtest=RunSmokeTest \
		-DbaseUrl="$(SELENIUM_BASE_URL)" -DapiUrl="$(SELENIUM_API_URL)" \
		-Dcucumber.filter.tags="@smoke and @selenium and not @chat"

test-e2e-hdfc-motor-smoke:
	@cd "$(HDFC_MOTOR_SELENIUM)" && mvn -q test -Dtest=RunHdfcErgoMotorSmokeTest \
		-DmotorBaseUrl="$(HDFC_MOTOR_URL)" -Dheadless=true

test-e2e-hdfc-motor-calc:
	@cd "$(HDFC_MOTOR_SELENIUM)" && mvn -q test -Dtest=RunHdfcErgoMotorTest \
		-DmotorBaseUrl="$(HDFC_MOTOR_URL)" \
		-Dcucumber.filter.tags="@hdfc_ergo and @calc and not @selenium"

test-e2e-hdfc-motor:
	@cd "$(HDFC_MOTOR_SELENIUM)" && mvn -q test -Dtest=RunHdfcErgoMotorTest \
		-DmotorBaseUrl="$(HDFC_MOTOR_URL)" -Dheadless=true
