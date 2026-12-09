---
name: QA Gherkin Automation
overview: "Add Gherkin scenarios mapped to the UI screenshots and README, restore the Workspace Auth Postman collection, and implement a three-layer automation stack: Newman/pytest for APIs, Playwright+Cucumber (TypeScript) for primary UI, and Java Selenium+Cucumber for portfolio parity—with CI hooks aligned to docs/QA_SENIOR_ENGINEER_ROADMAP.md."
todos:
  - id: gherkin-features
    content: Add features/*.feature covering auth, dashboard, workspace, users RBAC, chat (tagged @smoke/@chat/@selenium) + docs/qa/test-plan.md
    status: pending
  - id: postman-collection
    content: Recreate postman/Workspace_Auth_API.postman_collection.json + local/ci environments with login→me variable chaining and RBAC negative cases
    status: pending
  - id: pytest-api
    content: Scaffold backend/tests (conftest, smoke integration tests mirroring Postman folders)
    status: pending
  - id: playwright-cucumber
    content: Add frontend Playwright + Cucumber/playwright-bdd with page objects and @smoke scenarios
    status: pending
  - id: selenium-java
    content: Add tests/selenium-java Maven Cucumber+Selenium for @selenium-tagged scenarios
    status: pending
  - id: ci-makefile
    content: Makefile test targets + .github/workflows/qa.yml (postgres, pytest, newman, playwright)
    status: pending
---

# QA: Gherkin, Postman, Playwright, and Selenium

## Current state

- **No automated tests** in repo today ([README.md](../README.md) notes this explicitly).
- **Postman collection is missing** — it was created in a prior session as `postman/Workspace_Auth_API.postman_collection.json` but was never committed (only `postman/` with `.DS_Store` remained). The [QA roadmap](../QA_SENIOR_ENGINEER_ROADMAP.md) already names `postman/workspace-auth.postman_collection.json` + Newman.
- **Source of truth for behavior**: [README.md](../../README.md) (API, RBAC, seeded users), [workspace_auth_app.plan.md](workspace_auth_app.plan.md) (original scope), routes in `backend/app/routers/`, UI routes in `frontend/src/App.tsx`.

**Seeded data for all tests**

| User | Password | Role in Acme Inc |
|------|----------|------------------|
| `admin@example.com` | `Test@1234` | admin |
| `user@example.com` | `Test@1234` | member |
| Join code | `ACME2024` | (demo workspace) |

---

## Test pyramid (what runs where)

```mermaid
flowchart TB
  subgraph ci [CI_on_PR]
    Newman[Newman_Postman_smoke]
    Pytest[pytest_RBAC_and_contracts]
    PW[Playwright_Cucumber_smoke]
  end
  subgraph nightly [Nightly_optional]
    PWFull[Playwright_regression]
    Selenium[Selenium_Java_regression]
    ChatEval[Chat_SSE_smoke_with_API_key]
  end
  Newman --> Pytest
  Pytest --> PW
  PW --> PWFull
  PWFull --> Selenium
```

| Layer | Tool | Scope | Speed |
|-------|------|-------|-------|
| API contract + RBAC | **Postman + Newman** | All REST except SSE streaming assertions | PR smoke (~2 min) |
| API duplicate / depth | **pytest + httpx** | Same scenarios as Postman; easier CI with Postgres service | PR smoke |
| UI critical paths | **Playwright + Cucumber (TS)** | Login, dashboard, RBAC nav, workspace, users | PR smoke |
| UI legacy portfolio | **Selenium + Cucumber (Java)** | Same Gherkin, subset @selenium tag | Nightly / manual |

---

## Phase 1 — Gherkin feature files (documentation-first)

Create a **single shared features directory** so Java Selenium and Playwright can consume the same scenarios (tags distinguish runners).

**Location:** `features/` at repo root (not under `docs/` — Cucumber expects `.feature` on the classpath / Playwright config path).

| Feature file | Maps to screenshots / README |
|--------------|------------------------------|
| `features/auth/login.feature` | Sign in page; invalid credentials; redirect to `/dashboard` |
| `features/auth/register.feature` | Create account; optional workspace; link to Sign in |
| `features/auth/logout.feature` | Avatar dropdown → Logout → `/login` |
| `features/dashboard/stats.feature` | Total members, Admins, Members, My workspaces cards; Recent members table |
| `features/workspace/join_code.feature` | Admin sees `ACME2024`, Copy, Regenerate; member cannot open `/workspace` |
| `features/workspace/sidebar.feature` | Workspace switcher, Quick create “+”, Join with code flow |
| `features/users/member_management.feature` | Users table; Make admin / Make member / Remove; last-admin guards |
| `features/rbac/navigation.feature` | Member: no Users/Workspace nav; direct URL → redirect `/dashboard` |
| `features/chat/openai.feature` | `/chat`, OpenAI SDK badge, New chat, message input, tool chips @optional-api-key |
| `features/chat/langgraph.feature` | `/langgraph`, engine toggle, separate history @optional-api-key |

**Tag convention**

- `@smoke` — PR gate (login + dashboard + RBAC denial for member).
- `@admin` / `@member` — role fixtures.
- `@api` — scenarios that can run API-only via step definitions (no browser).
- `@selenium` — implemented in Java module only (optional overlap with Playwright).
- `@chat` — requires `OPENAI_API_KEY`; excluded from default PR smoke.

**Example scenario (RBAC — from Users screenshot)**

```gherkin
@smoke @member
Scenario: Member cannot access Users page
  Given I am logged in as "user@example.com" with password "Test@1234"
  When I open "/users"
  Then I should be on "/dashboard"
  And I should not see navigation link "Users"
```

**Companion doc:** `docs/qa/test-plan.md` — traceability table (feature → story → API → automation owner), aligned with [QA_TEST_TYPES_REFERENCE.md](../QA_TEST_TYPES_REFERENCE.md) smoke vs regression definitions.

---

## Phase 2 — Recreate Postman collection + environment

Restore the prior design (from Nov 25 session): collection-level Bearer auth, scripts that chain variables.

**Files to add**

| File | Purpose |
|------|---------|
| `postman/Workspace_Auth_API.postman_collection.json` | Full REST surface |
| `postman/local.postman_environment.json` | `baseUrl`, secrets empty |
| `postman/ci.postman_environment.json` | CI base URL + seeded creds |

**Folder structure (matches README API reference)**

1. **Health** — `GET /api/health`
2. **Auth** — `POST /register`, `POST /login` (admin + member), `GET /me`
3. **Workspaces** — `GET /`, `POST /`, `POST /join`, `GET /current`, `POST /current/regenerate-join-code`
4. **Members** (admin) — `GET /`, `PUT /{member_id}`, `DELETE /{member_id}`
5. **Dashboard** — `GET /stats`
6. **Chat** — list/create/get/patch/delete conversations; `GET /tools?engine=openai|langgraph`

**Negative / RBAC requests in collection**

- Member token → `GET /api/members` → expect **403**
- Missing `X-Workspace-Id` on workspace routes → **422/400**
- Wrong workspace UUID → **403/404**

---

## Phase 3 — Backend automation plan (Postman → Newman + pytest)

Postman is the **human-friendly catalog**; pytest is the **CI workhorse** (same assertions, versioned with backend).

**Layout**

```
backend/tests/
  conftest.py
  integration/
    test_auth.py
    test_workspaces_rbac.py
    test_members_rbac.py
    test_dashboard.py
    test_chat_contract.py
  unit/
    test_security.py
```

**Newman in CI:** run `--folder` smoke subset; JUnit reporter → GitHub Actions artifact.

---

## Phase 4 — Playwright + Cucumber (TypeScript, primary UI)

**Location:** `frontend/tests/e2e/` with `playwright.config.ts` at `baseURL` `http://127.0.0.1:5173`.

Implement **@smoke** scenarios first (5–8) before full chat coverage.

---

## Phase 5 — Selenium + Cucumber (Java)

**Location:** `tests/selenium-java/` (Maven). Implement **`@selenium`**-tagged scenarios only.

---

## Phase 6 — CI workflow sketch

**File:** `.github/workflows/qa.yml` — `api` (pytest + newman), `e2e-playwright`, optional nightly `e2e-selenium`.

Default smoke sets `MCP_ENABLED=false` for speed.

---

## Execution order (recommended)

1. Gherkin + `docs/qa/test-plan.md`
2. Postman collection
3. pytest integration tests
4. Playwright @smoke
5. Selenium Java @selenium subset
6. CI + Makefile `make test-api`, `make test-e2e`

---

## Out of scope for first iteration

- Full chat SSE streaming assertions in Newman
- GenAI eval / LLM judge — document as `@chat` follow-up
- BrowserStack/LambdaTest — after local CI is green