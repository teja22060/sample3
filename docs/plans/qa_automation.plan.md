---
name: QA automation plan
overview: "Implement a full test pyramid on sample3 (Workspace Auth + AI Chat): Gherkin/Cucumber-JVM, Selenium/TestNG/Java, Postman/Newman, pytest API, Playwright smoke, WireMock/MCP-off mocks, Docker Compose in CI, and README/Makefile entry points."
todos:
  - id: gherkin-features
    content: Add features/*.feature (auth, workspace, RBAC, dashboard, chat tags) + docs/qa/test-plan.md
    status: completed
  - id: postman-newman
    content: Create postman/ collection + local/ci environments with login→token→workspace chaining
    status: completed
  - id: pytest-api
    content: Scaffold backend/tests (conftest, smoke integration tests for auth/RBAC/dashboard)
    status: completed
  - id: selenium-java
    content: "Add tests/selenium-java Maven module: Cucumber glue, POM pages, TestNG smoke/regression suites"
    status: completed
  - id: playwright-e2e
    content: Add frontend Playwright config + @smoke e2e specs mirroring Gherkin
    status: completed
  - id: mocks-ci
    content: WireMock demo + CI env MCP_ENABLED=false; .github/workflows/qa.yml + Makefile test targets
    status: completed
  - id: readme-qa
    content: Document test commands and pyramid in README.md Testing section
    status: completed
isProject: false
---

# QA automation plan

Aligned with [README.md](../../README.md) and [QA_SENIOR_ENGINEER_ROADMAP.md](../QA_SENIOR_ENGINEER_ROADMAP.md).

## Goal

Turn README flows (auth, workspaces, RBAC, dashboard, chat) into **documented + automated** evidence for:

| Stack / skill                           | Repo artifact                                                                         |
| --------------------------------------- | ------------------------------------------------------------------------------------- |
| Gherkin + Cucumber-JVM                  | `features/*.feature` + Java step defs                                                 |
| Selenium + TestNG + Maven + POM         | [`tests/selenium-java/`](../../tests/selenium-java/)                                |
| Postman/Newman (API before UI)          | [`postman/`](../../postman/) + CI job                                                 |
| Mocking (WireMock / no flaky externals) | WireMock stub jar or Newman mock env; `MCP_ENABLED=false`, no live OpenAI in CI smoke |
| pytest (basic Python API)               | [`backend/tests/`](../../backend/tests/)                                              |
| Playwright (2024+ selective smoke)      | [`frontend/tests/e2e/`](../../frontend/tests/e2e/)                                     |
| CI/CD (GitHub Actions + Compose)        | [`.github/workflows/qa.yml`](../../.github/workflows/qa.yml) + Makefile targets       |

README already states there is **no test suite yet** — this plan adds one and documents commands in README.

## Test pyramid (what runs where)

```mermaid
flowchart TB
  subgraph ci [GitHub Actions qa.yml]
    PG[Postgres service]
    API[pytest smoke/regression]
    NM[Newman collection]
    PW[Playwright smoke]
    JV["Maven TestNG smoke group"]
  end
  subgraph local [make test / make qa-smoke]
    DEV[make dev or compose stack]
    API
    NM
    PW
    JV
  end
  PG --> API
  DEV --> API
  DEV --> NM
  DEV --> PW
  DEV --> JV
```

**CI policy:** Newman + pytest **smoke** first; Selenium/Playwright smoke against `localhost:5173` + `localhost:8000`; **no OpenAI/MCP** in default smoke (`MCP_ENABLED=false`, skip chat message SSE assertions or only check UI shell).

## Layer 1 — Shared contract (Gherkin + docs)

Create [`features/`](../../features/) at repo root (single source for BDD language):

| Feature file                      | Tags           | Maps to README                                                       |
| --------------------------------- | -------------- | -------------------------------------------------------------------- |
| `auth/login.feature`              | `@smoke`       | Seeded admin/member login                                            |
| `workspaces/join.feature`         | `@regression`  | Join code `ACME2024` / create workspace                              |
| `rbac/users.feature`              | `@smoke @rbac` | Member cannot manage users; admin can                                |
| `dashboard/stats.feature`         | `@smoke`       | Dashboard stats with `X-Workspace-Id`                                |
| `chat/conversation_smoke.feature` | `@smoke @chat` | Create conversation; optional message only in manual/full regression |

Add [`docs/qa/test-plan.md`](../qa/test-plan.md): traceability table (feature → API route → UI page from README API reference).

Java Cucumber binds to these files via `classpath:features` in Maven; optionally add `pytest-bdd` or Playwright comment headers later — **one Gherkin tree** avoids drift.

## Layer 2 — API: Postman/Newman + pytest

### Postman ([`postman/`](../../postman/))

- Import OpenAPI from `http://localhost:8000/openapi.json`.
- Folders: **Auth**, **Workspaces**, **Members**, **Dashboard**, **Chat** (mirror README API reference).
- Variables: `baseUrl`, `adminToken`, `memberToken`, `workspaceId` — chain Login → `GET /api/auth/me` → set workspace id → downstream requests.
- Tests: status codes, `access_token` type, member `GET /api/members` → **403**, admin → **200**.
- Environments: `local.postman_environment.json`, `ci.postman_environment.json` (URLs for Actions).

### pytest ([`backend/tests/`](../../backend/tests/))

Align with [QA_SENIOR_ENGINEER_ROADMAP.md](../QA_SENIOR_ENGINEER_ROADMAP.md) Part 5.2:

```
backend/tests/
  conftest.py              # httpx ASGITransport or base_url fixture; admin/member tokens
  integration/test_auth.py
  integration/test_workspaces_rbac.py
  integration/test_dashboard_smoke.py
  integration/test_chat_smoke.py   # create conversation only; no LLM if MCP off
  unit/test_join_code.py           # optional: utils join code
```

Markers: `@pytest.mark.smoke`, `@pytest.mark.integration`.

## Layer 3 — Java: Selenium + Cucumber + TestNG

New Maven module [`tests/selenium-java/pom.xml`](../../tests/selenium-java/pom.xml):

- **Dependencies:** Selenium 4.x, Cucumber-JVM 7.x, TestNG 7.x, WebDriverManager (local Chrome), AssertJ optional.
- **Runner:** `AbstractTestNGCucumberTests` with `@CucumberOptions(features = "classpath:../../features", glue = "com.sample3.qa.steps", tags = "@smoke and not @wip")`.
- **TestNG suite:** `testng-smoke.xml` / `testng-regression.xml`; groups `smoke` | `regression`.
- **POM pages** (under `com.sample3.qa.pages`): `LoginPage`, `DashboardPage`, `UsersPage`, `ChatPage` — locators: `getByLabel` / role-first where possible (match Playwright style).
- **Steps:** `AuthSteps`, `RbacSteps`, `DashboardSteps` — read `baseUrl` from env `E2E_BASE_URL` default `http://localhost:5173`.
- **Hooks:** `@Before` start driver headless in CI; screenshot on failure.

Point `features` path to repo-root `features/` (relative path in pom or copy via resource plugin).

## Layer 4 — Playwright (TypeScript)

Under [`frontend/`](../../frontend/):

- `npm init playwright@latest` → `tests/e2e/auth.spec.ts`, `dashboard.spec.ts`, `rbac-users.spec.ts`, `chat-smoke.spec.ts`.
- Reuse seeded credentials from README; mirror `@smoke` scenarios.
- `playwright.config.ts`: baseURL `http://localhost:5173`, trace on first retry.

## Layer 5 — Mocking

| Risk                      | Mock strategy                                                                                                                                                                                                           |
| ------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| OpenAI / chat SSE         | CI smoke: **do not** POST chat messages requiring API key; UI test stops at conversation list/create. Full regression: manual/staging with key.                                                                         |
| MCP / `uvx`               | `MCP_ENABLED=false` in CI `.env` for API/UI smoke.                                                                                                                                                                      |
| External HTTP (portfolio) | [`tests/wiremock/`](../../tests/wiremock/) or `docker-compose.qa.yml` service on `:8080` with one stub mapping; Newman or pytest hits stub for **contract demo**, separate from app critical path. |

## Layer 6 — Makefile + CI

Extend [`Makefile`](../../Makefile):

| Target               | Action                                                               |
| -------------------- | -------------------------------------------------------------------- |
| `make test-api`      | `pytest -m smoke` in backend venv                                    |
| `make test-newman`   | `npx newman run postman/... -e postman/ci...`                        |
| `make test-e2e-js`   | `cd frontend && npx playwright test --grep @smoke`                   |
| `make test-e2e-java` | `cd tests/selenium-java && mvn -Dgroups=smoke test`                  |
| `make qa-smoke`      | infra up, migrate, run api + newman + one UI runner (document order) |

[`.github/workflows/qa.yml`](../../.github/workflows/qa.yml):

1. Services: `postgres:16` (match docker-compose credentials).
2. Install backend + frontend deps; `alembic upgrade head`; seed runs via app lifespan or explicit step.
3. Start API (uvicorn) + `npm run preview` or `vite` for E2E.
4. Jobs: `pytest-smoke`, `newman`, `playwright-smoke`, `maven-selenium-smoke` (matrix or sequential with fail-fast on pytest+newman).
5. Upload JUnit (pytest, Newman, TestNG surefire), Playwright HTML.

## Layer 7 — README update

Add **Testing / QA** section to README after Quick start:

- Prerequisites: Java 17+, Maven, Newman (`npm` or `npx`), Playwright browsers.
- One-command smoke vs full regression.
- Link to `docs/qa/test-plan.md` and `features/`.
- Explicit note: smoke runs **API before UI** (Newman/pytest, then browser suites).

## Suggested implementation order

1. Gherkin features + `docs/qa/test-plan.md`
2. Postman collection + Newman local pass
3. `backend/tests` conftest + auth/RBAC smoke
4. `tests/selenium-java` scaffold + login `@smoke` green
5. Playwright login + dashboard smoke
6. WireMock demo stub (optional small compose file)
7. Makefile targets + `qa.yml`
8. README Testing section

## Out of scope (unless you expand later)

- Jenkinsfile (GitHub Actions only unless you add Jenkins later)
- LangSmith eval harness (optional — separate `docs/qa/chat-eval.md` later)
- Full chat SSE + tool-call assertions with live OpenAI in CI

## Verification (definition of done)

```bash
make dev   # separate terminal or CI services
make qa-smoke   # after implementation
```

All smoke paths green: pytest `-m smoke`, Newman, Playwright **and** Maven TestNG `smoke` group.