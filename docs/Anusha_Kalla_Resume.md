# Kalla VVNSSLM Anusha

**Senior QA Engineer**  
Selenium · Java · BDD · Verification engineering

Phone: +91-9381849828 · Email: kallaanusha16@gmail.com  
[LinkedIn](https://linkedin.com/in/anusha-kalla-b84108302) · [GitHub](https://github.com/kallaanusha16)

---

## Summary

**QA experience — 5 years and 3 months total**

| Role focus | Employer | Duration |
|------------|----------|----------|
| Manual → automation QA | Amaravathi Infotech | **3 years, 9 months** (June 2015 – March 2019) |
| Automation QA (onboarding, KYC, gateways) | Girmiti Software | **11 months** (May 2024 – April 2025) |
| **Verification engineering** | Inglodia | **7 months** (May 2026 – present) |

*Tenure total includes the roles above only.* Before **Girmiti**, I did a **7-month DevOps internship** at **CuriousBee Innovations (Solvio)**, an EdTech startup — light build, deployment, and release-support work to get back into delivery rhythm; not added to the total above.

I began in **manual testing** (requirements, smoke, sanity, regression, **UAT** support) and moved to **automation** after the first **two years**.

**Amaravathi Infotech (2017–2019 automation):** **Java**, **Gherkin**, **Cucumber-JVM**, **Selenium WebDriver** (POM), **TestNG**, **Maven**, **Jenkins** nightlies, and **Postman** for API smoke — including **India First Life Insurance** and **Infinity Learn** E2E suites run on **TestNG**.

**Girmiti Software (2024–2025):** Same **Java** BDD stack; added **Postman** / **Newman** in **Jenkins** for onboarding, **KYC**, and **payment gateway** APIs before UI regression.

**Inglodia (2026–present):** **Verification engineering** — **LangSmith** traces, datasets, and **confidence scores**; **AI gateway** testing (**token save**, auth); **GitHub Actions**, **Docker Compose**, **WireMock** / **Postman mocks**; **basic Python** helpers where the stack is **FastAPI**; **Cursor** / **MCP** (including **Playwright MCP**) to speed exploration, with the same sign-off discipline as any other verification work.

---

## What I bring

- **Manual foundation, then automation.** Two years of structured manual QA before I committed scripts; I still design cases before I automate.
- **Java + Selenium first (2017 onward).** **Gherkin**, **Cucumber**, **TestNG**, **Maven**, and **Jenkins** on client delivery; **Newman** from the **Girmiti** era onward.
- **Python where it helps.** Basic scripts for data setup, pipeline glue, and light API checks — not my primary UI framework.
- **API safety net.** **Postman** and **Newman** for auth, status codes, and negative paths before UI deep dives.
- **Verification engineering (current focus).** Criteria for correct AI-mediated behavior; **LangSmith** traces, datasets, evaluators, and **confidence scores** — reject high scores that still break policy or grounding.
- **CI/CD integration.** Wire **smoke**, API packs, and browser suites into **Jenkins** and **GitHub Actions** with clear gates, JUnit/Newman reports, and artifacts on failure.
- **Mocks and Docker test beds.** **Docker Compose** for databases and services in CI; **WireMock**, **Postman mocks**, and contract stubs so parallel jobs do not depend on flaky third parties.
- **Engineering toolchain.** **Cursor**, **MCP**, and **Playwright MCP** to speed exploration and smoke design; outcomes still gated by verification criteria, not tool output alone.
- **Defect discipline in JIRA.** Reproducible bugs, severity/priority, story linkage, and retest evidence through closure.
- **Release discipline.** Smoke on every build, sanity on the changed module, regression on tagged suites.

---

## Skills

**Domains** — Insurance portals (life insurance), **Infinity Learn** education platform, payments — **customer onboarding**, **KYC**, and payment gateways

**Manual QA** — Functional testing, requirements and traceability, equivalence partitioning and boundary cases, defect triage, smoke, sanity, regression, retest, **UAT** support

**Defect & test management** — **JIRA** (defect lifecycle, severity/priority, linking to stories), test execution status, sprint/release tracking; clear reproduction steps and environment detail for dev handoff

**UI automation (primary)** — **Selenium WebDriver**, **Java**, **TestNG**, **Maven**, Page Object Model, data-driven packs; **Cucumber** for BDD

**UI automation (2024+)** — **Playwright** for selective smoke where a squad adopts it (not the Amaravathi-era stack)

**Python automation (basic)** — Short **Python** scripts for test data, Jenkins job wiring, and occasional **pytest** / **httpx** API checks alongside **Postman**

**BDD** — **Gherkin**, **Cucumber** (Java), scenarios tied to user stories

**API and data** — **Postman**, **Newman**, SQL checks, JSON and schema-style assertions, negative auth cases

**Verification engineering** — Acceptance criteria for AI-mediated systems; **LangSmith** tracing, datasets, evaluators, and **confidence score** review; AI **gateway** testing (token save, auth); evidence, grounding, and policy failures

**CI/CD** — **Jenkins** and **GitHub Actions** running **Selenium**/**TestNG** (JUnit reports), **Newman**, and optional **Playwright**; smoke gates and nightly regression

**Test infrastructure** — **Docker** and **Docker Compose** for Postgres and service containers in local and CI runs; Linux test environments; basic AWS awareness from earlier delivery work

**Mocking** — **WireMock**, **Postman Mock Server**, OpenAPI-driven stubs for downstream APIs in PR pipelines

**Version control** — Git, branching for test code alongside application repos

**Engineering environment** — **Cursor IDE**, **MCP servers**, **Playwright MCP** (accessibility-driven exploration, faster smoke without selector churn), AI-drafted **Gherkin** and **Postman** with review before merge

**Quality practice** — Integration and API testing alongside UI; exploratory testing on new features; defects logged and tracked in **JIRA** through closure

---

## Experience

### QA Engineer — Verification engineering

**Inglodia** · **May 2026 – Present** *(7 months)*

**Verification engineering** is my primary mandate here: prove that AI-mediated features meet defined behavior, evidence, and control rules — not only that the UI or API returns 200. Work spans an **AI gateway** (routing, tokens, tools) and the assistants behind it.

- **Verification criteria.** Define pass/fail for model and assistant output before release: required evidence, refusal when data is missing, role-appropriate responses, and cases where readable text still violates policy.
- **LangSmith in practice.** Each run is a **trace** (prompts, tool calls, latency, token usage). I maintain **datasets**, run **evaluations** with custom evaluators, compare **experiments** across prompt/model changes, and review **confidence scores** with the answer — a high score is not a pass if grounding, citation, or policy rules fail.
- **AI gateway (functional QA).** Test **token save**, refresh, and storage — keys and session tokens persist correctly, invalid or expired tokens fail safely, secrets never leak to logs or clients; auth handoff from web apps through the gateway into **LangChain** / **LangGraph** flows.
- Attach **feedback** in LangSmith when product or compliance disagrees with an automated evaluator; use traces to route defects (retrieval, tool, or generation) — same root-cause discipline as a failed API test.
- Write **functional** and **regression** cases for web apps (auth, RBAC, API contracts); draft **Gherkin** and **Postman** checks; run **smoke** after deploys and **sanity** on the changed module (**Selenium**/Java regression where UI is automated; **basic Python** scripts for API smoke when the stack is **FastAPI**).
- Maintain **CI/CD** jobs that bring up **Docker** dependencies (for example **PostgreSQL** via compose), run API and UI smoke, and use **mocks** where external LLM or payment sandboxes are not required for every commit.

### QA Automation Engineer

**Girmiti Software Pvt Ltd** — Bengaluru · **May 2024 – April 2025** *(11 months)*

Payments industry software (clients including **Geidea Payments LLC**, Verifone, Pine Labs). I joined as an **automation-focused QA** on **customer onboarding**, the **KYC platform**, and **payment gateway** integration.

- Tested **customer onboarding** end to end — applications, document capture, status transitions, and handoff into merchant or payment profiles; **manual** and **automated** regression on critical paths.
- Validated **KYC** workflows — identity checks, verification states, reject and rework paths, and audit-friendly status fields in test environments.
- Tested **payment gateway** behavior alongside onboarding and KYC — authorization, capture, failures, timeouts, and reconciliation-style API responses; **Postman** / **Newman** before UI suites.
- Turned onboarding, KYC, and gateway stories into **Gherkin** features and automated them end to end with **Cucumber**, **Java**, **Selenium WebDriver**, and **TestNG** (Page Object Model, **Maven** project layout).
- Ran **TestNG** groups for **smoke** (login, happy-path onboarding) and **regression** (KYC reject/rework, gateway errors) in **Jenkins**; Cucumber reports and TestNG HTML for release evidence.
- Kept a parallel **Postman** / **Newman** pack for payment and onboarding APIs so failed contracts surface before the UI suite runs.
- Logged automation and functional defects in **JIRA** with logs, screenshots, and build IDs; worked with dev through reproduce, fix, and retest.
- Partnered with developers on **PCI DSS**-sensitive areas — no live card data in tests; validate controls and error handling in sandboxes only.

### DevOps Intern

**CuriousBee Innovations (Solvio)** — *August 2023 – February 2024* *(7 months)* · EdTech startup

Short **DevOps internship** between earlier full-time QA and **Girmiti**: light CI/build and deployment support on a SaaS teacher platform and coordination with dev releases — a stepping stone back to full-time delivery, not a separate career track.

### QA Engineer

**Amaravathi Infotech Private Ltd** — Hyderabad · **June 2015 – March 2019** *(3 years, 9 months)*

IT services for **India First Life Insurance** and **Infinity Learn**.

**Manual testing, 2015–2017 (first two years).** Test cases from requirements, execution packs for releases, **smoke**, **sanity**, **regression**, and **UAT** support on insurance and education portals. **JIRA** for defects — no automation framework yet.

**Automation testing, 2017–2019.** Introduced **BDD** on Java web apps: **Gherkin**, **Cucumber-JVM**, **Selenium WebDriver** (POM), **TestNG** suites, **Maven**, **Jenkins** scheduled runs, **Postman** for API smoke behind new screens. (**TestNG** + **Selenium** were the standard Java stack in that period.)

**India First Life Insurance (from 2017).** E2E automation on policy and customer portal flows — enrollment and servicing — **Cucumber + Selenium + TestNG + Maven**.

**Infinity Learn (from 2017).** E2E on course access, admin flows, and release regression — same stack; **Postman** API checks paired with UI suites.

Mentored juniors on Gherkin readability, stable locators in page objects, and what to keep manual versus automate.

---

## Selected work

**India First Life Insurance (Amaravathi).** Manual regression through 2017; from **2017–2019**, **Gherkin** / **Cucumber** / **Selenium** / **TestNG** E2E on enrollment and servicing; **Maven** + **Jenkins** nightly smoke.

**Infinity Learn (Amaravathi).** Manual functional packs for term releases; automation with **Java**, **Cucumber**, **Selenium WebDriver**, **TestNG** on critical student and admin journeys; **Postman** API smoke alongside UI.

**Geidea Payments (Girmiti).** **Customer onboarding**, **KYC platform**, and **payment gateway** — **Gherkin** scenarios, **Cucumber (JVM)**, **Selenium**, **TestNG** (`smoke` / `regression`), **Postman**/**Newman** for gateway APIs; Jenkins gate before QA sign-off.

**Verification engineering (Inglodia).** Criteria and sign-off for AI-mediated behavior; **AI gateway** regression (**token save**, auth); **LangSmith** traces, datasets, and evaluators; triage when **confidence scores** look green but grounding, citations, or policy still fail.

**CI/CD & test infrastructure (Inglodia).** **GitHub Actions** with **Docker Compose** for Postgres and app services; **Newman** and **Selenium**/Java smoke in the pipeline; **basic Python** helpers where needed; **WireMock** / **Postman mocks** so PR builds stay stable.

---

## Education

- **M.Tech**, Computers and Communication — JNTU Kakinada (2011–2013)
- **B.Tech**, Electronics and Communication Engineering — Pondicherry University (Regency Institute of Technology) (2007–2011)