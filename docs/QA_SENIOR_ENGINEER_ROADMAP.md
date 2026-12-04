# Senior QA Engineer roadmap (6+ years, return after career gap)

A **step-by-step** plan to refresh manual QA, automation (Java/Selenium heritage → **Python + JavaScript**), TDD/BDD, API/UI testing, **CI/CD**, test reporting, and **GenAI-assisted** QA — using this repository as the **practice application**.

**Application under test:** [README](../README.md) — FastAPI + PostgreSQL + React (auth, multi-tenant workspaces, RBAC, AI chat with SSE).

**Seeded credentials:** `admin@example.com` / `Test@1234`, `user@example.com` / `Test@1234`, join code `ACME2024`.

**Companion doc:** [QA test types (smoke, sanity, UAT)](./QA_TEST_TYPES_REFERENCE.md).

---

## Part 0 — Positioning your profile (gap + 6 years Selenium/Java)

### Resume narrative (honest, strong)

- Lead with **years of relevant experience** and domains (web, API, CI).
- One line on career pause: *“Planned career break for family; maintained skills through [courses, open-source lab, certifications].”*
- Show **recent proof**: GitHub repo with pytest + Playwright + GitHub Actions on this project.
- Target title: **Senior QA Engineer / SDET** — emphasize automation architecture, CI gates, mentoring, risk-based testing.

### Skills map (what “senior” implies)

| Area | Junior–mid | Senior |
|------|------------|--------|
| Test design | Writes cases from stories | Risk-based strategy, test pyramid ownership |
| Automation | Record/script | Page objects, fixtures, stable selectors, flaky triage |
| APIs | Postman manual | pytest + contracts, auth flows, negative security cases |
| CI/CD | Runs jobs | Designs stages: smoke → regression → reports → artifacts |
| Collaboration | Files bugs | Defines DoD, quality gates, coaches devs on TDD |
| GenAI | Curious | LLM test data, eval harnesses for AI features, guardrails |

### Weekly time budget (realistic with kids)

| Hours/week | Focus |
|------------|--------|
| 5–7 | Core skill block (one topic below) |
| 2–3 | Hands-on lab in **sample3** |
| 1 | Interview prep (STAR stories + one mock question set) |

**Total refresh:** ~12–16 weeks to interview-ready; ~6 months to deep comfort in JS + Python stacks.

---

## Part 1 — Foundations refresh (Weeks 1–2)

### 1.1 Software testing fundamentals

1. **Test pyramid** — see [§1.1.1](#111-test-pyramid) below (definition + diagram + this repo).
2. **STLC:** requirements → plan → design → execute → report → closure.
3. **Defect lifecycle:** New → Assigned → Fixed → Retest → Closed; severity vs priority.
4. **Techniques:** equivalence classes, boundaries, decision tables, state diagrams (auth: logged out → logged in → workspace selected).

#### 1.1.1 Test pyramid

The **test pyramid** (Mike Cohn) is a model for **how many tests** you run at each layer and **where failures are cheapest to fix**. The base is wide (lots of fast tests); the top is narrow (few slow, full-stack tests).

| Layer | Typical count | Speed | Scope | Who often writes | Catches |
|-------|-----------------|-------|-------|------------------|---------|
| **Unit** | Many | Milliseconds | One function/class; mocks at boundaries | Developers (+ QA for examples) | Logic bugs, regressions in pure code |
| **Integration / API** | Some | Seconds | Real HTTP, DB, auth, service wiring | QA automation / dev | Contract breaks, RBAC, SQL, migrations |
| **E2E / UI** | Few | Minutes | Browser + backend + DB like a user | QA (Playwright/Selenium) | Broken journeys, routing, real cookies/JWT in UI |
| **Manual exploratory & UAT** | Planned, not “infinite automation” | Human time | New features, usability, acceptance | QA + business | Wrong workflow, missing requirements |

**Rules of thumb for seniors**

- **Push down:** If an E2E test only checks an API status code, move it to API layer.
- **E2E is expensive:** Flaky selectors, data setup, CI time — reserve for **P0 user paths** (login, pay, submit).
- **Not everything is automatable:** Exploratory testing and UAT sit **beside** the pyramid, not as a fourth automated tier you try to run on every commit.
- **Anti-pattern — ice cream cone / inverted pyramid:** Mostly UI automation, almost no unit/API tests → slow CI, flaky suite, hard to pinpoint failures.

```mermaid
flowchart TB
  subgraph pyramid["Test pyramid — count vs cost"]
    direction TB
    E2E["Top · E2E / UI<br/><b>Few</b> tests · slow · highest env cost<br/>Playwright: login, RBAC nav, chat smoke"]
    API["Middle · Integration / API<br/><b>Some</b> tests · seconds<br/>pytest + httpx: auth, X-Workspace-Id, dashboard, members 403"]
    UNIT["Base · Unit<br/><b>Many</b> tests · milliseconds<br/>join code, password verify, schema validation"]
  end
  E2E --- API
  API --- UNIT
```

**Example mapped to this project (`sample3`)**

```mermaid
flowchart LR
  subgraph unit_ex["Unit — backend/tests/unit/"]
    U1["generate_join_code uniqueness"]
    U2["verify_password / hash_password"]
    U3["Pydantic schema edge inputs"]
  end
  subgraph api_ex["API — backend/tests/integration/"]
    A1["POST /api/auth/login 401 vs 200"]
    A2["Member GET /api/members → 403"]
    A3["Dashboard without X-Workspace-Id → 4xx"]
    A4["Chat create conversation + headers"]
  end
  subgraph e2e_ex["E2E — frontend/tests/e2e/"]
    P1["Admin login → dashboard stats visible"]
    P2["Member cannot open Users admin page"]
    P3["Start chat → message area accepts input"]
  end
  subgraph human_ex["Beside the pyramid"]
    H1["Exploratory: workspace isolation charter"]
    H2["UAT: business sign-off on chat + workspaces"]
  end
  unit_ex --> api_ex --> e2e_ex
```

**Where smoke and regression fit**

- **Smoke** = thin slice across layers after deploy (e.g. one API login test + one Playwright login) — not a separate pyramid level.
- **Regression** = re-running a **selected set** from unit + API + E2E; the pyramid tells you **most** regressions should pass at unit/API without opening a browser.

**Interview one-liner:** “We automate many fast tests at the base for feedback in every PR, API tests for auth and contracts, and a small Playwright suite for journeys only users care about in the UI.”

**Lab (manual):** Open `http://localhost:5173/docs` API docs in parallel with UI.

- Write **10 manual test cases** for login + workspace selection (use template in §1.3).
- Execute; log defects in a simple markdown file `docs/qa/defects.md` (create when you start).

### 1.2 npm / JavaScript essentials for QA (not full dev)

You need this for **Playwright (TypeScript)** and many CI scripts.

```bash
cd frontend
node -v    # LTS
npm -v
npm install
npm run dev
```

| Concept | Why QA cares |
|---------|----------------|
| `package.json` scripts | `npm test`, `npm run test:e2e` |
| `node_modules` | CI caches dependencies |
| `devDependencies` | Playwright, Vitest |
| ES modules vs CommonJS | import in test files |
| `npx playwright test` | Run without global install |

**Exercise:** Read `frontend/package.json` and list scripts you will add: `test`, `test:e2e`, `lint`.

### 1.3 Python essentials for QA

```bash
cd backend
source .venv/bin/activate   # after make setup
python -m pytest --version  # install when you reach Week 3
```

| Concept | Use in testing |
|---------|----------------|
| venv | Isolated pytest + httpx |
| `pip install -r requirements.txt` | CI setup |
| fixtures | DB, auth token, workspace id |
| `requests` / `httpx` | API tests |

### 1.4 Test case template (copy for every feature)

```markdown
### TC-XXX-NNN: Title
- **Type:** functional | smoke | sanity | regression
- **Priority:** P0 / P1 / P2
- **Preconditions:** App running (`make dev`), user admin@example.com exists
- **Steps:**
  1. ...
- **Expected:**
  - ...
- **Automated:** no | yes (path/to/test)
```

---

## Part 2 — Manual + test design on sample3 (Weeks 2–3)

### 2.1 Feature-based manual suites

| Feature | P0 cases to write |
|---------|-------------------|
| Register | New user, duplicate email, default workspace |
| Login / logout | Valid, invalid, 401 clears UI session |
| Join workspace | Valid code `ACME2024`, invalid code |
| RBAC | Member vs admin on Users page, join code visibility |
| Dashboard | Stats with valid `X-Workspace-Id`, missing header 403 |
| Chat | New conversation per engine; message streams; tool_call visible |
| Multi-tenant | Wrong workspace id → forbidden |

### 2.2 Exploratory testing charter (90 minutes)

**Charter:** *Explore workspace isolation and JWT handling while switching users and workspaces.*

- Mission: find authZ/authN bugs.
- Notes: hypotheses, anomalies, questions for dev.
- Debrief: what to automate first (usually login + API authZ).

### 2.3 Test plan (one-page for interviews)

Sections: **scope, out of scope, environments, entry/exit criteria, risks, tools, schedule.**

**Exit criteria example:** All P0/P1 passed; no open Sev-1/2; smoke green in CI; UAT sign-off if applicable.

---

## Part 3 — TDD (Test-Driven Development) for QA awareness (Week 3)

TDD is **developer-led**: Red → Green → Refactor.

**QA role**

- Align on **acceptance tests** before implementation when possible.
- Ask for **unit tests** on pure logic (e.g. join code generation, password rules).
- Pair on **one** TDD example in backend if you learn Python deeper (optional).

**Exercise (read-only for QA):** Pick `backend/app/utils.py` (`generate_join_code`) — write **expected behaviors** as pytest cases *before* reading implementation; then compare.

**Interview answer:** “TDD gives fast feedback on logic; QA still owns exploratory, E2E, and system-level risks TDD doesn’t cover.”

---

## Part 4 — BDD (Behaviour-Driven Development) (Weeks 3–4)

BDD = shared language between business, dev, QA using **Given / When / Then**.

### Style A — Gherkin + pytest-bdd (Python)

```gherkin
Feature: Workspace login
  Scenario: Admin logs in and sees dashboard
    Given the API is running
    And a user "admin@example.com" with password "Test@1234" exists
    When I login via the API
    Then I receive a valid access token
    And I can fetch dashboard stats for my workspace
```

### Style B — BDD naming without Gherkin (start here)

```python
def test_admin_login_receives_token_and_can_load_dashboard():
    ...
```

**Recommendation for this repo:** Start **Style B** in pytest; add **one** `.feature` file later for portfolio demonstration.

**Cucumber + Selenium (Java):** You already know this — map 1:1 to **Playwright + Cucumber** if employers require Java; otherwise prefer Playwright native for speed.

---

## Part 5 — API testing (Weeks 4–6)

### 5.1 Postman / Newman (manual → CI)

1. Import OpenAPI: `http://localhost:8000/openapi.json`.
2. Collection folders: Auth, Workspaces, Members, Dashboard, Chat.
3. Collection variables: `baseUrl`, `token`, `workspaceId`.
4. **Tests tab (JavaScript):**

```javascript
pm.test("Status is 200", () => pm.response.to.have.status(200));
pm.test("Has access_token", () => {
  const json = pm.response.json();
  pm.expect(json.access_token).to.be.a("string");
});
```

5. **Newman** (CLI): `newman run collection.json -e env.json --reporters cli,junit`.

**Lab:** Chain requests: Login → save token → GET `/api/auth/me` → save workspace_id → GET `/api/dashboard/stats` with headers.

### 5.2 pytest + httpx (preferred for this backend)

Target layout (you will add in a later session):

```
backend/tests/
  conftest.py          # client, auth fixtures
  integration/
    test_auth.py
    test_workspaces_rbac.py
    test_chat_smoke.py
  unit/
    test_join_code.py
```

**Patterns**

- `httpx.AsyncClient` + FastAPI `ASGITransport` OR live server against `localhost:8000`.
- Fixture: `admin_token`, `member_token`, `workspace_id`.
- Markers: `@pytest.mark.integration`, `@pytest.mark.smoke`.

**Example assertions**

- Login wrong password → 401.
- Member calling `GET /api/members` → 403.
- Chat without `X-Workspace-Id` → 4xx.

### 5.3 Contract / schema

- Compare responses to OpenAPI schemas or Pydantic models.
- On breaking API changes, tests fail in PR — **shift-left**.

---

## Part 6 — UI browser automation (Weeks 6–10)

### 6.1 Why Playwright first (JavaScript/TypeScript)

- Auto-wait, traces, video, parallel workers, codegen.
- **Default for new UI automation** in this roadmap.

### 6.2 Selenium (Java / Python) — leverage your background

| | Selenium | Playwright |
|---|----------|------------|
| Waits | Often explicit | Built-in auto-wait |
| Speed | Slower | Faster, parallel |
| CI | Grid optional | Native headless |
| Resume | Your 6 years | Show you learned modern stack |

**Portfolio strategy:** Mention Selenium expertise; demo **Playwright** in this repo; optional `tests/selenium-java` module if targeting Java shops.

### 6.3 Playwright setup (planned in repo)

```bash
cd frontend
npm init playwright@latest
# tests/e2e/auth.spec.ts, dashboard.spec.ts, chat-smoke.spec.ts
npx playwright test
npx playwright show-report
```

**Locator priority:** `getByRole`, `getByLabel`, `getByText` — avoid brittle CSS.

**P0 E2E flows**

1. Login as admin → dashboard visible.
2. Member login → Users nav hidden or blocked.
3. Open chat → send message → wait for assistant content (may skip LLM assertion in CI with mock).

### 6.4 Page Object Model (interview favorite)

```typescript
// pages/LoginPage.ts
export class LoginPage {
  constructor(private page: Page) {}
  async login(email: string, password: string) {
    await this.page.getByLabel("Email").fill(email);
    await this.page.getByLabel("Password").fill(password);
    await this.page.getByRole("button", { name: "Sign in" }).click();
  }
}
```

### 6.5 Flake management

- No `sleep`; use `expect(locator).toBeVisible()`.
- Isolate test data (register unique email per run).
- Retry only in CI with policy; fix root cause first.

---

## Part 7 — CI/CD integration (Weeks 10–12)

### 7.1 Pipeline stages (GitHub Actions — to add under `.github/workflows/`)

```yaml
# Conceptual stages
jobs:
  lint:          # optional: ruff, oxlint
  unit:          # pytest tests/unit -m "not integration"
  integration:   # pytest tests/integration (needs postgres service)
  api-smoke:     # pytest -m smoke OR newman
  e2e:           # playwright (against docker compose stack)
  publish:       # junit + html + playwright report artifacts
```

### 7.2 Quality gates

- PR cannot merge if **smoke** fails.
- Nightly **full regression** (longer suite).
- Store artifacts 14–30 days: `pytest --junitxml`, Playwright HTML report.

### 7.3 Docker in CI

- Use `docker compose up -d postgres`; run migrations; start API + seed.
- Or test against FastAPI TestClient without Docker for speed (integration): hybrid approach.

### 7.4 Test results publishing

| Tool | Format |
|------|--------|
| GitHub Actions | Upload artifact; optional [publish-unit-test-result-action] |
| Allure | pytest-allure adaptor + Allure report |
| Playwright | `blob-report` merge for sharded runs |

**Interview:** Explain **fail fast** (smoke first), **parallelization**, and **separating** integration needing DB from unit tests.

---

## Part 8 — GenAI and LLMs in QA (Weeks 12–14)

This app is ideal: **chat**, **SSE**, **tool calls**, two engines.

### 8.1 Where GenAI helps QA (practical, not hype)

| Use case | Tooling |
|----------|---------|
| Generate test ideas from user story | ChatGPT / Cursor with story + OpenAPI |
| Generate **draft** test cases | Prompt + human review (never blind trust) |
| Synthetic test data | Faker + LLM for names (validate PII rules) |
| Exploratory **charter** expansion | LLM suggests edge cases; you execute |
| **Eval** for AI features | Golden questions + expected properties |

### 8.2 Testing AI chat (this project)

**Do not** only assert exact LLM text (non-deterministic).

**Do assert:**

- HTTP 200 / SSE stream completes with `done`.
- Events include expected types (`token` or `error` handled).
- Tool calls recorded when MCP enabled.
- `CHAT_MAX_TOOL_ROUNDS` respected (no infinite loop).
- Auth: chat requires workspace header.

**Optional eval harness (Python):**

- Dataset: `tests/chat_eval/questions.jsonl`
- Metrics: latency, `done` received, forbidden strings, citation present when tool used.
- Run nightly with budget cap on OpenAI.

### 8.3 GenAI in automation (cautious)

- Self-healing locators (commercial tools or experimental plugins).
- Generate Playwright from recorded flows → **review** before commit.
- Policy: human approval for generated tests entering main.

Read also: [GENAI_FRAMEWORKS_GUIDE.md](./GENAI_FRAMEWORKS_GUIDE.md) for product context.

---

## Part 9 — Interview preparation (ongoing)

### 9.1 STAR stories (prepare 5)

1. Built or maintained **Selenium framework** (page objects, grid, reporting).
2. **Reduced regression** time via CI parallelization.
3. **Production incident** you helped prevent or mitigate.
4. **Cross-team** conflict on quality vs deadline — resolution.
5. **Return to work:** concrete learning plan and this repo.

### 9.2 Common senior QA questions + outline answers

| Question | Angle |
|----------|-------|
| Smoke vs sanity vs regression | See [QA_TEST_TYPES_REFERENCE](./QA_TEST_TYPES_REFERENCE.md) |
| How do you decide what to automate? | Risk, stability, ROI, pyramid |
| Flaky test strategy | Trace, quarantine, fix data/waits, no blind retry |
| API vs UI coverage | API for logic/authZ; UI for critical journeys |
| How test microservices? | Contract tests, trace IDs, testcontainers |
| Shift-left | PR gates, dev-owned unit tests, shared fixtures |
| Measure quality? | Escape rate, cycle time, coverage (careful), MTTR |
| CI/CD experience | Stages, artifacts, secrets, environments |
| SQL for QA | Joins for test data validation; count members by role |
| Security basics | OWASP top 10, IDOR on `X-Workspace-Id` |
| Gap in resume | Brief, positive, skills proof |

### 9.3 Live technical exercises (practice)

- Write test cases for “forgot password” (feature not built — tests **design** skill).
- Debug failing Playwright trace.
- Read API OpenAPI and list **10 negative** tests.
- Whiteboard CI pipeline for this monorepo.

### 9.4 Questions to ask employer

- Definition of done for stories?
- Current automation pyramid shape?
- Flake policy and on-call for CI?
- AI features testing / responsible AI practices?

---

## Part 10 — 16-week schedule (checkpoint table)

| Week | Topic | Deliverable in sample3 |
|------|--------|-------------------------|
| 1 | Fundamentals + npm/py CLI | 10 manual cases; run `make dev` |
| 2 | Manual RBAC + exploratory | Test plan v1; defects.md |
| 3 | TDD awareness + unit test design | List of unit cases for utils |
| 4 | BDD + pytest setup | `backend/tests/conftest.py`, first auth test |
| 5 | API integration | RBAC + dashboard tests |
| 6 | Postman + Newman | Exported collection + env |
| 7 | Playwright intro | Login E2E |
| 8 | Playwright POM | Admin vs member flows |
| 9 | Selenium refresh (optional) | One Java or Python script equivalents |
| 10 | CI skeleton | GitHub Action: pytest smoke |
| 11 | CI E2E | Playwright in Actions + postgres service |
| 12 | Reports | JUnit + HTML artifacts |
| 13 | GenAI eval design | Chat smoke + eval doc |
| 14 | Regression suite | Tag smoke/regression |
| 15 | Mock interviews | STAR + technical |
| 16 | Portfolio polish | README qa section, resume bullet |

---

## Part 11 — Repo structure we will grow together

```
sample3/
├── docs/
│   ├── QA_TEST_TYPES_REFERENCE.md      # smoke, sanity, UAT
│   ├── QA_SENIOR_ENGINEER_ROADMAP.md   # this file
│   └── qa/
│       ├── test-plan.md                # you maintain
│       ├── manual-test-cases.md
│       └── defects.md
├── backend/tests/                      # pytest
├── frontend/tests/e2e/                   # Playwright
├── postman/                            # collection + Newman
└── .github/workflows/qa.yml            # CI
```

---

## Part 12 — Commands cheat sheet

```bash
# Run app
make dev

# API docs
open http://localhost:8000/docs

# Backend tests (after setup)
cd backend && .venv/bin/pytest -m smoke -v

# Frontend E2E (after Playwright install)
cd frontend && npx playwright test

# Newman
newman run postman/workspace-auth.postman_collection.json -e postman/local.postman_environment.json
```

---

## Next session with your AI pair programmer

Pick **one** starter implementation (say which in chat):

1. **Week 4 lab:** scaffold `backend/tests` + login smoke + Makefile `make test-api`.
2. **Week 6 lab:** Postman collection committed under `postman/`.
3. **Week 7 lab:** Playwright login test + trace on failure.
4. **Week 10 lab:** GitHub Actions workflow with Postgres service + pytest smoke.

You already have `make dev` running — we can execute manual cases from §2.1 together and turn the highest-value P0 paths into automation first.