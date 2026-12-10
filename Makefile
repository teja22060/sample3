.PHONY: help setup infra migrate backend frontend dev dev-qa stop logs test-qa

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
	@echo "  make dev-qa   Stack + headless QA (CI-like), then teardown app processes"
	@echo "  make stop     Stop Docker infra"
	@echo "  make logs     Tail Postgres container logs"
	@echo "  make test-qa  Headless QA only (requires make dev in another terminal)"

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

ifeq ($(OS),Windows_NT)
# Windows: use dev.ps1 (headless QA integrated with same stack as `make dev`).
dev-qa:
	@powershell -NoProfile -ExecutionPolicy Bypass -File "$(ROOT)/dev.ps1" -Target dev-qa

test-qa:
	@powershell -NoProfile -ExecutionPolicy Bypass -File "$(ROOT)/scripts/run-qa-suite.ps1"
else
dev-qa:
	@chmod +x scripts/ci-*.sh
	@bash -c 'set -e; trap "bash scripts/ci-stop-stack.sh" EXIT; bash scripts/ci-start-stack.sh; bash scripts/ci-run-qa.sh'

test-qa:
	@chmod +x scripts/ci-run-qa.sh
	@bash scripts/ci-run-qa.sh
endif
