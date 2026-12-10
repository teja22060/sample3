---
name: Full QA automation
overview: Single BDD source (Gherkin), Newman API tests, Playwright and Selenium TestNG/Cucumber UI tests, and a consolidated JUnit/HTML report — aligned with README and workspace_auth_app.plan.md.
status: implemented
---

# Workspace Auth — end-to-end QA automation plan

> **Status:** Implemented in this repo. Operational runbook: [docs/qa/test-plan.md](../qa/test-plan.md). Run with `.\make.cmd test-qa` after `.\make.cmd dev`.

## Application scope (what we test)

Portal map from [frontend/src/App.tsx](../../frontend/src/App.tsx) and RBAC from [README.md](../../README.md):

| Screen / area | Route | Roles | Key behaviors |
|---------------|-------|-------|----------------|
| Login | `/login` | public | Valid/invalid login, redirect when token present |
| Register | `/register` | public | New user + default workspace + admin role; validation errors |
| Dashboard | `/dashboard` | member, admin | Stats cards from `GET /api/dashboard/stats` |
| App shell | layout | member, admin | Workspace switcher, create workspace, join by code, logout |
| Chat (OpenAI) | `/chat`, `/chat/:id` | member, admin | Conversations CRUD, engine=openai; **streaming only `@requires-openai`** |
| Chat (LangGraph) | `/langgraph`, `/langgraph/:id` | member, admin | Same as OpenAI route family; engine=langgraph |
| Users | `/users` | **admin only** | List members, promote/demote, remove; last-admin guards |
| Workspace | `/workspace` | **admin only** | View/copy join code, regenerate |
| RBAC redirect | `/users`, `/workspace` | member | Client redirect to `/dashboard` |

**Test personas (seeded):** `admin@example.com` / `user@example.com` / `Test@1234`, workspace **Acme Inc**.

**API surface (Newman):** Auth, workspaces, members, dashboard, chat, plus 401/403 negatives.

```mermaid
flowchart TB
  subgraph bdd [Single Gherkin source]
    Features["tests/bdd/features"]
  end
  subgraph api [API layer]
    Postman["postman/collection + env"]
    Newman["newman to junit.xml"]
  end
  subgraph ui [UI layers same scenarios]
    PW["Playwright + Cucumber"]
    Se["Selenium Java TestNG + Cucumber"]
  end
  subgraph run [Orchestration]
    Orchestrator["scripts/run-qa-suite.ps1"]
    Report["reports/consolidated/index.html"]
  end
  Features --> PW
  Features --> Se
  Postman --> Newman
  Orchestrator --> Newman
  Orchestrator --> PW
  Orchestrator --> Se
  Newman --> Report
  PW --> Report
  Se --> Report
```

## Repo layout

```
tests/
  bdd/features/              # Gherkin (shared)
  bdd/support/test-data.env
  playwright/                # Playwright + Cucumber
  selenium-java/             # Maven Selenium TestNG
  reports/raw/               # gitignored
  reports/consolidated/      # merged HTML + JUnit
postman/
docs/qa/
  test-plan.md
  gherkin-catalog.md
scripts/
  run-qa-suite.ps1
  merge-test-reports.mjs
.github/workflows/qa.yml
```

## Gherkin tags

`@smoke`, `@regression`, `@admin`, `@member`, `@chat`, `@requires-openai` (skip without `OPENAI_API_KEY`), `@api-only` (Newman-only).

See [docs/qa/gherkin-catalog.md](../qa/gherkin-catalog.md) for the feature file index.

## Newman

Collection: [postman/workspace-auth.postman_collection.json](../../postman/workspace-auth.postman_collection.json) (regenerate: `node postman/generate-collection.mjs`).

```bash
npx newman run postman/workspace-auth.postman_collection.json \
  -e postman/local.postman_environment.json \
  --reporters cli,junit \
  --reporter-junit-export tests/reports/raw/newman/junit.xml
```

Chat message assertion accepts **200 or 503** when `OPENAI_API_KEY` is unset.

## Playwright + Cucumber

- Package: [tests/playwright/](../../tests/playwright/)
- Smoke: `cd tests/playwright && npm run test:smoke`

## Selenium + TestNG + Cucumber

- Module: [tests/selenium-java/](../../tests/selenium-java/)
- Requires Maven: `mvn test` (skipped by orchestrator if `mvn` not on PATH)

## Consolidated report

[scripts/merge-test-reports.mjs](../../scripts/merge-test-reports.mjs) → `tests/reports/consolidated/index.html` and `junit-merged.xml`.

## Local execution

1. `.\make.cmd dev`
2. `.\make.cmd test-qa`
3. Open `tests/reports/consolidated/index.html`

## Implementation checklist

| Item | Location |
|------|----------|
| Test plan | [docs/qa/test-plan.md](../qa/test-plan.md) |
| Gherkin features | [tests/bdd/features/](../../tests/bdd/features/) |
| UI test ids | frontend pages + AppLayout |
| Postman / Newman | [postman/](../../postman/) |
| Playwright | [tests/playwright/](../../tests/playwright/) |
| Selenium | [tests/selenium-java/](../../tests/selenium-java/) |
| Orchestrator | [scripts/run-qa-suite.ps1](../../scripts/run-qa-suite.ps1) |
| CI | [.github/workflows/qa.yml](../../.github/workflows/qa.yml) |

## Success criteria

- All portal screens and role rules covered in Gherkin.
- Newman covers REST groups with positive and representative 401/403 cases.
- Playwright and Selenium share the same feature files.
- One command produces a consolidated report and non-zero exit on failure.

## Risks and mitigations

| Risk | Mitigation |
|------|------------|
| Flaky chat/SSE | `@requires-openai` only for live streaming |
| Dual UI drift | One Gherkin source + shared `data-testid` |
| Windows PATH | `run-qa-suite.ps1` + `dev.ps1` PATH helpers |
| Selenium optional locally | Install Maven; CI can add Selenium nightly later |