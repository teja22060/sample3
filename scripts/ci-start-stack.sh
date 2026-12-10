#!/usr/bin/env bash
# Start Postgres (Docker), migrate, API + Vite for CI. Idempotent env from .env.example.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

if [[ ! -f .env ]]; then
  cp .env.example .env
  echo "MCP_ENABLED=false" >> .env
fi
grep -q '^MCP_ENABLED=' .env || echo "MCP_ENABLED=false" >> .env

docker compose up -d
for _ in $(seq 1 60); do
  if docker compose exec -T postgres pg_isready -U workspace -d workspace_auth >/dev/null 2>&1; then
    break
  fi
  sleep 1
done

python3 -m venv backend/.venv
backend/.venv/bin/pip install -q -r backend/requirements.txt
(cd backend && ../backend/.venv/bin/alembic upgrade head)

mkdir -p tests/reports/raw/{newman,playwright,selenium}

(cd backend && nohup ../backend/.venv/bin/uvicorn app.main:app --host 0.0.0.0 --port 8000 \
  >"$ROOT/tests/reports/raw/api.log" 2>&1 & echo $! >"$ROOT/tests/reports/raw/api.pid")

(cd frontend && npm ci && nohup npm run dev -- --host 0.0.0.0 --port 5173 \
  >"$ROOT/tests/reports/raw/ui.log" 2>&1 & echo $! >"$ROOT/tests/reports/raw/ui.pid")

bash "$ROOT/scripts/ci-wait-http.sh" "http://127.0.0.1:8000/api/health" 120
bash "$ROOT/scripts/ci-wait-http.sh" "http://127.0.0.1:5173/login" 120
echo "Stack ready."