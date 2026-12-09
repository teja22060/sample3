# QA test plan — sample3

Traceability from Gherkin → HTTP API → UI. Seeded credentials: `admin@example.com` / `user@example.com`, password `Test@1234`, workspace **Acme Inc**, join code **ACME2024**.

| Feature / tags | API route(s) | UI route / page |
|----------------|--------------|-----------------|
| `auth/login.feature` `@smoke` | `POST /api/auth/login`, `GET /api/auth/me` | `/login` → `/dashboard` |
| `workspaces/join.feature` `@regression` | `POST /api/auth/register`, `POST /api/workspaces/join` | Sidebar join form → `/dashboard` |
| `rbac/users.feature` `@smoke @rbac` | `GET /api/members` (403 member, 200 admin) | `/users` (admin only) |
| `dashboard/stats.feature` `@smoke` | `GET /api/dashboard/stats` + `X-Workspace-Id` | `/dashboard` |
| `chat/conversation_smoke.feature` `@smoke @chat` | `POST /api/chat/conversations` | `/chat` — create/list only in smoke |

## Automation mapping

| Layer | Location | Smoke command |
|-------|----------|---------------|
| Gherkin (source) | `features/` | — |
| pytest API | `backend/tests/` | `make test-api` |
| Postman/Newman | `postman/` | `make test-newman` |
| Playwright | `frontend/tests/e2e/` | `make test-e2e-js` |
| Selenium + Cucumber | `tests/selenium-java/` | `make test-e2e-java` |
| Full smoke | Makefile | `make qa-smoke` |

**CI policy:** `MCP_ENABLED=false`; chat smoke does not POST messages that call OpenAI. API checks (pytest + Newman) run before browser suites.

## WireMock demo

Optional contract stub at `tests/wiremock/` (port **8080** when `docker compose -f docker-compose.qa.yml up -d`). Not on the app critical path.