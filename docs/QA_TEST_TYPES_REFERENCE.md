# QA test types: QA testing, UAT, smoke, sanity, and related levels

Reference for interviews and day-to-day planning. This project (**Workspace Auth + AI Chat**) is used as examples throughout.

---

## Quick comparison

| Type | Who runs it | When | Scope | Goal | Typical duration |
|------|-------------|------|-------|------|------------------|
| **Unit testing** | Developers | Every commit / PR | Single function/class, mocked I/O | Prove code logic | Seconds |
| **Integration / API testing** | Dev / QA | PR, nightly | Services, DB, HTTP contracts | Prove components work together | Minutes |
| **QA / functional testing** | QA (often SDET-supported) | Feature complete, before release | Requirements, user stories, edge cases | Prove product meets spec | Hours–days |
| **Regression testing** | QA + automation | Each release / sprint | Prior critical + changed areas | Nothing old broke | Hours (auto: minutes) |
| **Smoke testing** | QA or CI | After deploy / build | **Thin** happy path only | Build is **testable**, not deeply correct | 5–15 min |
| **Sanity testing** | QA | After small fix / patch | **Narrow** area related to the change | **That fix** works; adjacent basics OK | 15–60 min |
| **UAT (User Acceptance Testing)** | Business users / product / SMEs | Pre-prod or prod-like | Real workflows & data (sanitized) | Product is **acceptable for use** | Days–weeks |
| **E2E / UI automation** | SDET / QA automation | CI + nightly | Browser or mobile full stack | Repeat critical journeys fast | Minutes in CI |

**Mnemonic**

- **Smoke** = “Is there fire?” — can we log in and open chat at all?
- **Sanity** = “Is this **specific** fix sane?” — e.g. after JWT expiry change, login + token refresh only.
- **QA functional** = “Does the whole feature match the story?” — RBAC, workspaces, chat engines, MCP tools.
- **UAT** = “Can **I** run my business on this?” — product owner accepts release.

---

## QA testing (functional / system testing)

**Definition:** Structured verification that the application behaves according to requirements, test cases, and known risks — usually by a dedicated QA role (manual, automated, or both).

**Characteristics**

- Based on **requirements**, user stories, acceptance criteria.
- Includes **positive and negative** cases, boundaries, permissions, data states.
- Often uses **test design techniques**: equivalence partitioning, boundary values, decision tables, state transitions.
- May combine manual exploration with **automation** for stable checks.
- Happens in **test/staging** environments with controlled data.

**Example on this project**

| Area | QA focus |
|------|----------|
| Auth | Register creates user + workspace + admin role; duplicate email 400; weak password rules if any |
| RBAC | Member cannot list users; admin can demote (except last admin) |
| Multi-tenancy | User A cannot read workspace B with wrong `X-Workspace-Id` |
| Chat | SSE events (`token`, `tool_call`, `done`); both `openai` and `langgraph` engines |
| Config | `MCP_ENABLED=false` still allows chat without tools |

**Deliverables:** Test plan, test cases, test execution results, defect reports, traceability (story ↔ case ↔ result).

---

## UAT (User Acceptance Testing)

**Definition:** Validation by **representatives of the business or end users** that the system supports real-world needs before go-live (or before a major rollout).

**Characteristics**

- **Not** the same as “QA signed off.” UAT answers: “Will we **use** this?”
- Uses **production-like** process, roles, and scenarios (often with anonymized data).
- Criteria are **acceptance criteria** from product, contracts, or compliance — not exhaustive technical edge cases.
- Failures may be “wrong workflow” or “missing report,” not “500 on obscure API.”
- Often **sign-off** document from product owner or customer.

**QA vs UAT**

| | QA testing | UAT |
|---|------------|-----|
| Owner | QA team | Business / product / customer |
| Depth | Broad edge cases, security, regression | Critical business paths |
| Environment | QA/stage | Stage or prod-like |
| Pass criteria | Test cases + defect triage | Acceptance + sign-off |

**Example UAT scenarios (this app)**

1. New employee registers, joins workspace via join code, uses chat for research (MCP search).
2. Workspace admin invites team, manages roles, regenerates join code after leak.
3. Member uses dashboard stats for standup; cannot access admin-only join code.

---

## Smoke testing

**Definition:** A **minimal** set of tests run immediately after a deployment or build to confirm the application **starts and core paths are reachable**.

**Characteristics**

- **Wide but shallow** — touch many modules lightly.
- **Blocking:** if smoke fails, deeper testing is postponed (“build is broken”).
- Often **automated** in CI/CD right after deploy.
- Not a substitute for regression or full QA.

**Typical smoke suite (this project)**

1. API health: `GET` OpenAPI `/docs` or a dedicated `/health` if added.
2. `POST /api/auth/login` with seeded `admin@example.com` → 200 + token.
3. `GET /api/auth/me` with Bearer token → 200.
4. `GET /api/dashboard/stats` with `X-Workspace-Id` → 200.
5. UI: load `http://localhost:5173`, login page renders, login succeeds → dashboard.

**When:** Every merge to main, every staging deploy, first thing after `make dev` for local smoke.

---

## Sanity testing

**Definition:** **Focused** verification on the module(s) changed by a defect fix or small enhancement — plus a quick check that nothing obviously adjacent broke.

**Characteristics**

- **Narrow and deep** on the change; not full regression.
- Run after **patch**, hotfix, or single-story deploy.
- Faster than regression; larger scope than a single unit test.
- Name is often confused with smoke; remember: smoke = whole app shallow, sanity = **one area** deeper.

**Examples**

| Change | Sanity scope |
|--------|----------------|
| JWT expiry fix | Login, wait/token refresh behavior, 401 logout in UI |
| Join code regeneration | Admin regenerates code; old code rejected; member still in workspace |
| Chat SSE bug | One conversation, one message, stream completes with `done` |
| Postgres migration | Migrations up; login + one chat message persist after restart |

---

## Other types you should know (senior interviews)

| Type | Purpose |
|------|---------|
| **Regression** | Re-run prior tests (often automated) to catch unintended side effects. |
| **Exploratory** | Simultaneous learning, design, and execution — charters, time-boxed. |
| **Compatibility** | Browsers, OS, mobile viewports (Playwright projects). |
| **Performance / load** | k6, Locust — chat streaming under concurrent users. |
| **Security** | OWASP basics, authZ bypass (`X-Workspace-Id`), JWT tampering. |
| **Accessibility** | axe-core in Playwright, keyboard nav on login/chat. |
| **Contract** | API schema vs OpenAPI / consumer-driven contracts. |
| **Shift-left** | Unit + API tests in PR before QA full pass. |

---

## How they fit in a release pipeline

```mermaid
flowchart LR
    subgraph dev [Developer PR]
        U[Unit tests]
        I[API integration tests]
    end
    subgraph ci [CI on merge]
        S[Smoke automated]
        R[Regression subset]
    end
    subgraph qa [QA cycle]
        F[Functional / QA testing]
        X[Exploratory]
    end
    subgraph release [Pre-release]
        SN[Sanity on hotfixes]
        UAT[UAT sign-off]
    end
    dev --> ci --> qa --> release
```

---

## Test case naming (use in this repo)

Use IDs for traceability:

```
TC-AUTH-001  Login with valid seeded admin → dashboard
TC-AUTH-002  Login invalid password → 401 + error message
TC-WS-010    Member cannot GET join code unmasked
TC-CHAT-020  Create conversation engine=langgraph → first message streams done
```

Fields: **ID, title, priority, preconditions, steps, expected result, automation status (Y/N), type (smoke/sanity/regression)**.

---

## Interview sound bites

1. **Smoke vs sanity:** “Smoke is a shallow health check across the app after deploy; sanity is a deep check on the area we just changed.”
2. **QA vs UAT:** “QA verifies against spec and risk; UAT verifies the business can accept the solution.”
3. **When to automate smoke:** “Stable, fast, high signal — login and one critical API per service.”
4. **Career gap:** “I stayed current with structured self-study, hands-on labs, and this portfolio project; I’m focusing on pytest, Playwright, and CI publishing.”

---

## Related docs in this repo

- [QA Senior Engineer Roadmap](./QA_SENIOR_ENGINEER_ROADMAP.md) — full learning path and hands-on labs on **sample3**.