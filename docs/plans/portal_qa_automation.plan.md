---
name: Portal QA Automation
overview: "End-to-end QA for the Workspace Auth + Chat portal: shared Gherkin features for every screen and RBAC path, Newman API smoke, Java Selenium+TestNG+Cucumber, TypeScript Playwright mirroring the same scenarios, one consolidated HTML report per run."
todos:
  - id: gherkin-features
    content: Add features/**/*.feature as full manual-style test cases (IDs, preconditions, steps, explicit Then expected results) + docs/qa/test-plan.md + docs/qa/gherkin-style-guide.md
    status: completed
  - id: postman-newman
    content: Create postman collection + environments with Smoke folder, variable chaining, RBAC negatives; wire newman reporters to docs/qa/reports/
    status: completed
  - id: playwright-e2e
    content: Add playwright.config.ts, auth fixtures, e2e specs mirroring every Gherkin file (chat in default smoke)
    status: completed
  - id: selenium-testng
    content: "Scaffold tests/selenium-java Maven module: Cucumber+TestNG, POM pages, step defs, smoke/regression runners, cucumber HTML reports"
    status: completed
  - id: consolidated-report
    content: scripts/run-qa.sh + build-qa-report.mjs + Makefile test-qa targets + gitignore for run artifacts
    status: completed
  - id: ci-qa-workflow
    content: Optional .github/workflows/qa.yml after local make test-qa is green
    status: completed
isProject: false
---

# Portal QA: Gherkin, Newman, Selenium, Playwright

## Context

- **App scope** ([README.md](../../README.md)): JWT auth, multi-workspace, `admin` / `member` RBAC, Dashboard, Users, Workspace (join code), Chat on `/chat` (OpenAI) and `/langgraph` (LangGraph), seeded `admin@example.com` / `user@example.com` / `Test@1234`, demo code `ACME2024`.
- **UI routes** ([frontend/src/App.tsx](../../frontend/src/App.tsx)): `/login`, `/register`, `/dashboard`, `/users`, `/workspace` (admin-gated via [AdminRoute.tsx](../../frontend/src/components/AdminRoute.tsx)), `/chat`, `/langgraph`.
- **Today**: no committed tests, no Postman collection, no Playwright in [frontend/package.json](../../frontend/package.json). This plan supersedes the earlier QA Gherkin draft (TestNG, consolidated report, full portal + chat in default smoke).

## Architecture

```mermaid
flowchart TB
  Features["features/*.feature\nsingle Gherkin source"]
  Newman["Newman\npostman/"]
  Selenium["Selenium Java\nTestNG + Cucumber"]
  Playwright["Playwright TS\nsame scenarios"]
  Report["docs/qa/reports/run-{timestamp}/\nindex.html"]

  Features --> Selenium
  Features --> Playwright
  Newman --> Report
  Selenium --> Report
  Playwright --> Report
```

| Layer | Tool | Validates |
| ----- | ---- | --------- |
| API | **Newman** | All REST folders; RBAC negatives; workspace header |
| UI (portfolio) | **Selenium 4 + Cucumber 7 + TestNG** | Same `.feature` files, `@selenium` or all UI tags |
| UI (primary) | **Playwright** | Same behaviors (specs aligned 1:1 with Gherkin; optional `playwright-bdd` later) |

**Prerequisites for `make test-qa`**

- `make infra migrate` (fresh Postgres + seed)
- API on `http://127.0.0.1:8000`, UI on `http://127.0.0.1:5173` (started by Makefile or `webServer` in Playwright config)
- Root `.env`: `JWT_SECRET`, **`OPENAI_API_KEY`** (chat in default smoke), `MCP_ENABLED=false` for predictable API smoke unless chat needs tools (then `true` with longer timeouts for MCP warmup)
- Node **Newman** + **newman-reporter-htmlextra** + **newman-reporter-junit** (devDependency at repo root or `scripts/qa/package.json`)

---

## Phase 1 — Gherkin catalog (every screen)

**Location:** [`features/`](../../features/) at repo root (copied into Selenium `src/test/resources/features` via Maven resource or `features.dir` property).

Gherkin files double as **manual test cases** and automation specs: enough detail that QA can execute by hand without reading step-definition code. Automation (Cucumber / Playwright comments) implements the same `Given/When/Then` lines.

### Authoring standard (manual + automated)

| Element | Purpose |
| ------- | ------- |
| **Feature narrative** | Multi-line description under `Feature:` — scope, business rules, link to screen (`/login`) |
| **Test case ID** | Comment `# TC-AREA-NNN` + tag `@TC-AUTH-001` for traceability in [`docs/qa/test-plan.md`](../qa/test-plan.md) |
| **Preconditions** | `Background:` or first `Given` steps (seeded DB, role, active workspace, `OPENAI_API_KEY` for `@chat`) |
| **Test data** | Inline quotes, or `Scenario Outline` + `Examples` table (emails, join codes, roles) |
| **Actions** | `When` / `And` — one user action per step (navigate, fill field, click), same wording manual testers would use |
| **Expected results** | One **`Then` per observable outcome** — URL, visible text, nav items present/absent, HTTP/status via API helper steps, error messages, counts on dashboard cards, SSE/chat completion — not a single vague “should work” |
| **Negative cases** | Separate scenarios with explicit expected errors (403 message, redirect target, masked join code `***`) |
| **Priority** | `@smoke`, `@regression`, `@manual-only` (skip in CI if not automatable yet) |

**Style guide:** [`docs/qa/gherkin-style-guide.md`](../qa/gherkin-style-guide.md) — naming, ID format, when to use `Rule:` (group related scenarios), doc comments vs executable steps.

**Reporting:** Cucumber HTML shows feature descriptions and all `Then` lines; consolidated report links scenario name + `@TC-*` tag.

### Example (login — full test case)

```gherkin
@smoke @admin @TC-AUTH-001
Feature: Sign in
  Workspace users authenticate with email and password.
  Successful login stores a JWT and lands on the dashboard for the active workspace.
  Routes: /login → /dashboard

  Background:
    Given the API and UI are available
    And the database is seeded with workspace "Acme Inc"

  # TC-AUTH-001 | Priority: P0 | Type: Positive
  # Objective: Admin can sign in with valid credentials
  # Preconditions: Not logged in; admin@example.com exists with password Test@1234
  Scenario: Admin signs in with valid credentials
    Given I am on "/login" with no active session
    When I enter "admin@example.com" in the "Email" field
    And I enter "Test@1234" in the "Password" field
    And I click the "Sign in" button
    Then the browser URL should be "/dashboard"
    And I should see the heading "Dashboard"
    And the sidebar should show workspace name "Acme Inc"
    And the navigation link "Users" should be visible
    And the navigation link "Workspace" should be visible
    And local storage should contain key "token" with a non-empty value

  # TC-AUTH-002 | Priority: P0 | Type: Negative
  Scenario: Invalid password shows error and stays on login
    Given I am on "/login" with no active session
    When I enter "admin@example.com" in the "Email" field
    And I enter "wrong-password" in the "Password" field
    And I click the "Sign in" button
    Then the browser URL should be "/login"
    And I should see an error message containing "Invalid"
    And local storage should not contain key "token"
```

**Each screen** gets multiple scenarios (happy path, validation, RBAC, edge cases) with the same level of explicit `Then` expectations. Chat scenarios add outcomes such as “assistant message area is non-empty”, “streaming indicator disappears”, “at least one tool badge visible” when using the time prompt.

**Tags**

| Tag | Meaning |
| --- | ------- |
| `@smoke` | Default `make test-qa` |
| `@admin` / `@member` | Role background |
| `@api` | Document-only: covered by Newman, not browser |
| `@chat` | LLM + SSE (included in default smoke) |
| `@selenium` | Java runner filter (can equal all UI scenarios) |

**Feature files and scenarios** (map to pages in [frontend/src/pages/](../../frontend/src/pages/))

| File | Screen / behavior |
| ---- | ----------------- |
| `features/auth/login.feature` | Valid/invalid login; redirect when already authed; link to register |
| `features/auth/register.feature` | New user + workspace; validation errors; unique email (`qa+{runId}@example.com`) |
| `features/auth/logout.feature` | Profile menu → Logout → `/login`; protected routes redirect |
| `features/dashboard/stats.feature` | Cards: Total members, Admins, Members, My workspaces; Recent members table |
| `features/workspace/shell.feature` | Workspace switcher; Quick create `+`; Join with code; navigate to dashboard |
| `features/workspace/join_code.feature` | Admin: view code, Copy, Regenerate; member blocked from `/workspace` |
| `features/users/members.feature` | Table columns; role changes; Remove; last-admin guard errors |
| `features/rbac/navigation.feature` | Member vs admin sidebar and deep links |
| `features/chat/openai.feature` | `/chat`: new conversation, send, SSE completes, time MCP tool |
| `features/chat/langgraph.feature` | `/langgraph`: separate history; engine tabs; rename/delete own thread |
| `features/chat/conversation_admin.feature` | Admin deletes another user's conversation |

**Traceability doc:** [`docs/qa/test-plan.md`](../qa/test-plan.md) — Feature → Route → API → Newman → Playwright → Selenium.

**Selectors:** Prefer accessible queries (`getByRole`, `#email`, headings). Add minimal `data-testid` only where flaky.

---

## Phase 2 — Postman + Newman (backend)

**Files**

- `postman/Workspace_Auth_API.postman_collection.json`
- `postman/local.postman_environment.json`
- `postman/ci.postman_environment.json`

**Collection folders** (mirror [README API reference](../../README.md))

1. Health — `GET /api/health`
2. Auth — register, login admin/member, `GET /me`
3. Workspaces — list, create, join, current, regenerate join code (admin)
4. Members — list / PUT / DELETE (admin); **403** with member token
5. Dashboard — `GET /stats` with `X-Workspace-Id`
6. Chat — CRUD conversations (both engines); `GET /tools`; SSE covered in UI runners

**Run**

```bash
newman run postman/Workspace_Auth_API.postman_collection.json \
  -e postman/local.postman_environment.json \
  --folder Smoke \
  -r cli,htmlextra,junit \
  --reporter-htmlextra-export docs/qa/reports/run-XXX/newman.html \
  --reporter-junit-export docs/qa/reports/run-XXX/newman.junit.xml
```

---

## Phase 3 — Selenium + TestNG + Cucumber (Java)

**Location:** [`tests/selenium-java/`](../../tests/selenium-java/)

**Stack:** Maven, Selenium 4, Cucumber-JVM 7, **cucumber-testng**, WebDriverManager, Headless Chrome.

**Layout**

```
tests/selenium-java/
  pom.xml
  src/test/java/com/sample3/qa/
    RunSmokeTest.java
    RunRegressionTest.java
    steps/, hooks/, pages/
  src/test/resources/
    features/   # copy or symlink from repo features/
```

**Run:** `mvn -f tests/selenium-java test -Dcucumber.filter.tags="@smoke" -DbaseUrl=http://127.0.0.1:5173`

---

## Phase 4 — Playwright (TypeScript)

**Location:** [`frontend/`](../../frontend/) — `@playwright/test`, `playwright.config.ts`, `tests/e2e/*.spec.ts` mirroring Gherkin (chat in default smoke, 120s timeouts when MCP enabled).

---

## Phase 5 — Consolidated report + execution

**Orchestrator:** `scripts/run-qa.sh` or `make test-qa`

1. `OUT=docs/qa/reports/run-{timestamp}`
2. Newman → Playwright → Selenium
3. `scripts/build-qa-report.mjs` → `$OUT/index.html` (summary + links)
4. Symlink `docs/qa/reports/latest` → `$OUT`

| Target | Action |
| ------ | ------ |
| `make test-api` | Newman |
| `make test-e2e-playwright` | Playwright |
| `make test-e2e-selenium` | Maven `@smoke` |
| `make test-qa` | Full pipeline + consolidated report |

**`.gitignore`:** `docs/qa/reports/run-*`

---

## Phase 6 — CI (optional)

`.github/workflows/qa.yml` after local `make test-qa` is green.

---

## Risks and mitigations

| Risk | Mitigation |
| ---- | ---------- |
| Chat flakiness / cost | Retries, long timeouts, time-tool prompt |
| MCP cold start | `GET /api/chat/tools` in setup |
| Register collision | Timestamped emails |
| Last-admin tests | API setup for secondary member |
| DuckDuckGo throttle | Prefer time MCP for tool smoke |

---

## Execution order (implementation)

1. Gherkin + `docs/qa/test-plan.md`
2. Postman + Newman
3. Playwright `@smoke`
4. Selenium Cucumber
5. Consolidated report + Makefile
6. CI workflow

---

## Out of scope (v1)

- pytest duplicate of Newman
- Full SSE assertions in Newman
- LLM eval judges
- BrowserStack / sharding