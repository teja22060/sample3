# Workspace Auth — QA test plan

Architecture and delivery checklist: [docs/plans/full_qa_automation.plan.md](../plans/full_qa_automation.plan.md).

## Objectives

Verify the multi-tenant workspace portal ([README.md](../../README.md)): JWT auth, RBAC (`admin` / `member`), dashboard, admin users/workspace management, and dual chat engines (`openai`, `langgraph`), aligned with [workspace_auth_app.plan.md](../plans/workspace_auth_app.plan.md).

## Test pyramid

| Layer | Tool | Scope |
|-------|------|--------|
| API | Newman (Postman) | All REST groups, 401/403 negatives, chat CRUD |
| UI (fast) | Playwright + Cucumber | Same Gherkin as Selenium; smoke on PR |
| UI (portfolio) | Selenium + TestNG + Cucumber | Same features; regression |
| Manual | Exploratory | MCP/`uvx`, OpenAI streaming with live key |

## Environments

| | Local | CI |
|---|--------|-----|
| API | `http://localhost:8000` | service container + migrate |
| UI | `http://localhost:5173` | Playwright against dev server |
| DB | Docker Postgres `:5433` | GitHub Actions postgres |
| Data | Seeded users (see below) | Same seed via migrations |

**Seeded personas:** `admin@example.com` / `user@example.com` / password `Test@1234`, workspace **Acme Inc**.

**Entry criteria:** Postgres healthy, migrations applied, API + UI reachable, `MCP_ENABLED=false` acceptable for automation.

## Traceability matrix

| Requirement | Gherkin | Newman folder | UI tag |
|-------------|---------|---------------|--------|
| Login / register | `auth/*.feature` | Auth | `@smoke` |
| RBAC nav & admin pages | `shell/navigation.feature`, `rbac/*` | Members, Workspaces | `@admin` `@member` |
| Dashboard stats | `dashboard/dashboard.feature` | Dashboard | `@smoke` |
| Member management | `users/member-management.feature` | Members | `@admin` |
| Join code | `workspace/join-code.feature` | Workspaces | `@admin` |
| Chat CRUD | `chat/*.feature` | Chat | `@chat` |
| Live streaming | `@requires-openai` | optional folder | skipped without key |
| Security headers | `api/security.feature` | Security | API-only |

## Execution

```powershell
# App must be running: .\make.cmd dev
powershell -ExecutionPolicy Bypass -File scripts/run-qa-suite.ps1
# Report: tests/reports/consolidated/index.html
```

## Pass / fail

- Any failed assertion in Newman, Playwright, or Selenium fails the orchestrator (non-zero exit).
- Consolidated HTML + `junit-merged.xml` published under `tests/reports/consolidated/`.