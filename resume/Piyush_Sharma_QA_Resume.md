# Piyush Sharma

Senior Automation QA Engineer · Selenium · Playwright · API · GenAI-assisted CI

New Delhi, India | +91-9818269894 | sharmapiyush.shab@gmail.com

---

## Professional Summary

**Senior Automation QA Engineer** with **9+ years**, starting as a **manual tester** on **U.S. supplemental insurance (AFLAC)** at **Coforge**, then **two years building Selenium WebDriver automation** on web products before moving to **Citi** at **IRIS Software**, where work is **primarily automation**: UI regression, **backend/API scripts**, **mobile app testing**, and **CI/CD** quality gates.

Domain depth in **insurance** (policy lifecycle, mainframe, premium/claims) and **banking compliance** (regulatory change, surveillance, intake workflows). Practices the **test pyramid**: many **API/backend** checks (**Postman**, **Newman**, **pytest**), fewer **browser** journeys (**Selenium** historically; **Playwright** from **April 2025**), **Gherkin** scenarios derived from **user stories**, plus targeted **manual/UAT** and exploratory testing on new regulation.

**From April 2025**, leads a **GenAI-assisted** automation path: **Playwright MCP**, **Copilot**, and **ChatGPT** to draft **Gherkin** and locators with **human review** before merge; runs scalable suites on **BrowserStack** and **LambdaTest**; stabilizes PR pipelines with **WireMock**, **Postman mocks**, and **OpenAPI-driven stubs** so compliance APIs and third-party dependencies do not block parallel CI. **ISTQB** Foundation (v4.0) and **Agile Tester** certified.

---

## Career arc

| Phase | Period | Focus |
|-------|--------|--------|
| Manual QA | Oct 2016 – ~Dec 2019 | AFLAC insurance — functional, integration, mainframe, UAT, RTM, JIRA/ALM |
| Manual → **Selenium automation** | ~Jan 2020 – Dec 2021 | **~2 years** at Coforge — Java, TestNG, POM, Jenkins, Postman on AFLAC web |
| **Automation-first QA** | Jan 2022 – Mar 2025 | Citi compliance — Selenium regression, backend/API automation, **Appium** mobile, Jenkins |
| **Modern stack + GenAI** | Apr 2025 – Present | Python **pytest**, **Playwright**, **Gherkin/BDD**, cloud grids, **mocking**, Newman in CI |

---

## Technical skills

| Area | Technologies & practices |
|------|---------------------------|
| **Test strategy** | Test pyramid, smoke / sanity / regression / UAT, risk-based testing, RTM, shift-left, flaky-test triage |
| **Manual QA** | Functional, integration, exploratory, boundary and equivalence analysis, BRD/FRD/user stories, workshops |
| **Selenium (Coforge + early Citi)** | WebDriver 4, **Java**, **TestNG**, **Page Object Model**, data-driven/hybrid frameworks, **Maven**, relative locators, Selenium Manager |
| **Playwright (Apr 2025+)** | TypeScript/Python, `getByRole` / accessibility-first locators, traces, parallel workers, CI reporting |
| **BDD** | **Gherkin** (`Given` / `When` / `Then`), **Cucumber** (Java), **pytest-bdd** style steps, scenarios from user stories |
| **API / backend automation** | **Postman**, **Newman** (CLI + JUnit in Jenkins), **pytest**, **httpx**-style requests, JSON/schema assertions, auth headers |
| **Mocking & service virtualization** | **WireMock**, **Postman Mock Server**, **OpenAPI/Prism**-style stubs, isolated test data for parallel CI |
| **Mobile** | **Appium** (iOS/Android), device and emulator testing, compliance app smoke on real devices via cloud grid |
| **CI/CD** | **Jenkins**, **Git**, **GitHub Actions** (exposure), smoke gates, regression stages, **JUnit XML**, **Allure**, Playwright HTML artifacts |
| **Cloud browsers & devices** | **BrowserStack**, **LambdaTest** — parallel Web + mobile matrix, local tunnels to staging, session video/replay |
| **GenAI for QA** | **Playwright MCP**, **GitHub Copilot**, **ChatGPT**, **Friday.AI** — draft Gherkin, Postman tests, defects; review before JIRA/Git |
| **Frontend awareness (React)** | **Vitest**, **React Testing Library** (read/extend component tests), **MSW** for API intercept in UI tests |
| **Quality & compliance** | **axe** accessibility scans in automation, audit-friendly test evidence, onshore–offshore coordination |
| **ALM** | **JIRA**, **ALM**, **VersionOne**, **SQL** for validation and test data |
| **Domains** | Supplemental **insurance** (AFLAC products), **Citi** regulatory compliance and surveillance |

---

## Professional experience

### Senior Test Engineer (Automation-focused)

**IRIS Software** — Noida, India  
*Client: **Citi** (global investment bank) · Jan 2022 – Present*

Compliance and **regulatory-change** portfolio: **Regulatory Change BAU**, **Reg Change DO BAU**, **Reg Change DO Workflow**, **CARAM**, **RAIRA**, **Reg Intake**, **MX Surveillance**, and related web and **mobile** applications.

#### Automation & delivery (primary responsibility)

- Own **end-to-end automation strategy** for assigned streams: what runs on every PR (smoke), nightly (regression), and pre-release (full matrix on cloud).
- Maintain **Selenium WebDriver + TestNG + Java** regression for legacy compliance UIs (**POM**, data-driven suites); integrate with **Jenkins**, **Maven**, and **Git**; publish **Allure** / JUnit results to stakeholders.
- Build and maintain **backend/API automation**: **Postman** collections with test scripts, **Newman** in CI; extend coverage with **Python pytest** for service endpoints, negative auth, and regulatory payload validation.
- Execute **mobile application testing** — functional and regression on **Android/iOS** via **Appium**, including smoke packs on **BrowserStack** / **LambdaTest** real devices for field-style compliance workflows.
- Partner with BAs and devs in refinement: turn **user stories** and acceptance criteria into **Gherkin** features, then automate with **Cucumber** (Java) or **pytest-bdd**-style bindings; keep step definitions thin and reusable.
- Support **UAT** with automated data setup scripts and smoke packs; manual exploratory on new regulatory rules where automation lags one sprint.

#### Apr 2025 – Present — Playwright, GenAI, cloud execution, mocking

- Introduce **Playwright** for P0 web journeys (login, intake, approval paths) with role-based locators; retire overlapping Selenium cases gradually to reduce flake and runtime.
- Use **Playwright MCP**, **Copilot**, and **ChatGPT** to explore pages and **draft Gherkin** from stories/OpenAPI; **QA reviews and edits** every script before source control — no unreviewed AI tests in production suites.
- Scale execution on **BrowserStack** and **LambdaTest**: parallel browsers, **Safari** coverage, mobile WebView checks, **secure tunnel** to Citi staging from Jenkins agents.
- Introduce **WireMock** and **Postman mock servers** (and contract examples from OpenAPI) so PR builds hit **stable stubs** for downstream case-management and feed APIs; full integrated runs remain on scheduled staging jobs.
- CI pipeline order: **API smoke (Newman/pytest)** → **Playwright smoke** → tagged regression; **sanity** job scoped to module under fix; fail-fast on smoke.

#### Recognition

- Repeated recognition from **Scrum Master** and **Citi** stakeholders for regulatory-delivery quality.
- **Young Achiever** award from IRIS and Citi engagement manager.

---

### Senior Test Engineer / Business Analyst

**Coforge (NIIT Technologies)** — Greater Noida, India  
*Client: **AFLAC** (Fortune 500 supplemental insurance) · Oct 2016 – Dec 2021*

**Life and non-life** products on web, desktop, and mainframe-backed systems: Hospital Choice, Cancer, LIFE, Short Term Disability, Lump Sum Critical Illness, Juvenile Life, Accident, Agent Assist Direct LIFE, Worksite LIFE, and related modules.

#### Manual QA (approx. Oct 2016 – Dec 2019)

- Elicited and documented requirements; maintained **RTM**; prepared and executed functional, integration, **smoke**, **sanity**, **regression**, and **retest** cycles.
- Validated **premium processing**, policy transactions, business rules, calculations, and reports on **Vantage/mainframe**; **mainframe testing** for policy create, maintain, and **claims**.
- Authored **UAT** scenarios; logged defects in **JIRA** and **ALM**; JAD sessions with client, dev, and QA; **VersionOne** in Agile delivery.
- Peer review (QR28), daily status, KT sessions, onshore–offshore coordination.

#### Automation transition (approx. Jan 2020 – Dec 2021, ~2 years)

- Transitioned from pure manual to **Selenium WebDriver** automation on **AFLAC web** applications — the only automation period at Coforge.
- Designed **hybrid framework** with **Page Object Model**, **TestNG**, **Maven**, and **Git**; data-driven tests for product variants (life, cancer, disability).
- Automated regression for high-volume policy UI flows; ran suites from **Jenkins**; introduced **Postman** for lightweight **API checks** behind new web features.
- Mentored manual QA peers on object identification, waits, and defect reproduction for automation candidates.

#### Recognition

- Client and team recognition for **critical defect** finds; mentoring and release closure; onshore–offshore coordination.
- **“KEEP IT UP”** ovation and **“PAT ON THE BACK”** from Delivery Manager.

---

## Selected projects — Citi (automation & quality engineering)

### Regulatory Change BAU & Reg Change DO Workflow

- Automated end-to-end **regulatory change** submission and approval paths: **Selenium** regression (2022–2025), **Playwright** smoke (2025+).
- **Gherkin** features from user stories for DO BAU and workflow modules; linked scenarios to JIRA/Xray-style traceability.
- **Postman/Newman** packs for intake APIs; **pytest** scripts for bulk status and audit-field validation.

### CARAM & RAIRA (compliance reporting / risk adjacency)

- Built API collections for report generation and case linkage endpoints; negative tests for unauthorized roles (**403** / **401** patterns).
- Regression UI packs for filter, export, and dashboard widgets; data setup via SQL and API fixtures.

### Reg Intake

- **Playwright** automation for intake forms and attachment upload flows; trace-on-failure for offshore triage.
- **WireMock** stubs for external validation services in CI; staging integration via **LambdaTest** tunnel.

### MX Surveillance — web & mobile

- **Web**: Selenium/Playwright coverage for alert queues and analyst actions.
- **Mobile**: **Appium** tests for notification and approval flows; executed on **BrowserStack** device farm for iOS and Android smoke.
- Coordinated with dev on `accessibility` labels to stabilize automation locators.

### GenAI-assisted test factory (2025)

- Standard workflow: story → AI-drafted **Gherkin** + **Postman** tests → QA edit → Jenkins smoke → cloud grid regression.
- **Playwright MCP** for exploratory capture of new React screens before codifying stable `getByRole` tests.

### CI/CD & reporting (cross-program)

- Jenkins pipelines with **smoke / sanity / regression** stages; **Newman JUnit** + **Playwright HTML** + **Allure** published per build.
- Parallel shards on **BrowserStack/LambdaTest** for release candidates; documented flake policy and quarantine process.

---

## Selected projects — Coforge / AFLAC

### AFLAC product web automation (2020–2021)

- Selenium **Java/TestNG** regression for Hospital Choice, LIFE, and Accident web enrollments; POM per product line.
- Jenkins nightly regression; reduced manual regression effort ahead of U.S. releases.

### AFLAC manual / mainframe (2016–2019)

- Policy lifecycle, claims, and premium validation on mainframe and desktop; UAT support for U.S. client releases.

---

## Education

| Degree | Year | Institute | Result |
|--------|------|-----------|--------|
| B.Tech, Computer Science | 2016 | Swami Vivekananda Group of Institute and Technologies, Banur, Chandigarh | 75% |
| XII (PSEB) | 2012 | Government Senior Secondary School, Patiala | 74% |
| X (CBSE) | 2010 | Police DAV Public School, Patiala | 6.4 CGPA |

## Certifications

- ISTQB Certified Tester Foundation Level **v4.0**
- ISTQB Certified Tester Foundation Level — **Agile Tester** (2014)

## Languages

English, Hindi, Punjabi