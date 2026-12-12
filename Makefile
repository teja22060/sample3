.PHONY: help setup infra migrate backend frontend dev stop logs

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
HDFC_MOTOR_URL ?= https://motor.hdfcergo.com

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
