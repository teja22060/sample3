# Razorpay onboarding — automation & CI flow (reference)

How Selenium + Cucumber + TestNG runs in this repo, where artifacts go, and how the Jenkins quality gate fits in.

**Related paths**

| Area | Location |
|------|----------|
| Gherkin | `features/razorpay_onboarding/testcases/` |
| Mock data | `features/razorpay_onboarding/mock_data/` |
| Java automation | `tests/selenium-java-razorpay-onboarding/` |
| Jenkins pipeline | `Jenkinsfile` (repo root) |
| Pass-rate script | `scripts/jenkins/evaluate_cucumber_pass_rate.py` |

---

## 1. Big picture — who calls whom

```mermaid
flowchart TB
  subgraph you["You / CI"]
    MVN["mvn test -Dtest=RunRazorpayOnboardingSmokeTest"]
    JENKINS["Jenkinsfile pipeline"]
  end

  subgraph maven["Maven Surefire"]
    SF["Surefire plugin"]
  end

  subgraph testng["TestNG"]
    RUN["RunRazorpayOnboarding*Test\nextends AbstractTestNGCucumberTests"]
    DP["DataProvider: one row per Cucumber scenario"]
  end

  subgraph cucumber["Cucumber"]
    OPT["@CucumberOptions\nfeatures + tags + glue package"]
    FEAT[".feature files\n(Gherkin)"]
    GLUE["Step definition classes\n@Given @When @Then"]
    HOOKS["Hooks @Before / @After"]
  end

  subgraph runtime["Test runtime"]
    WM["WireMockSupport\nlocalhost:8089"]
    WD["Chrome WebDriver"]
    MOCK["mock_data JSON + files/*.pdf"]
  end

  subgraph outputs["Outputs"]
    REP["target/cucumber-reports/*.json, *.xml"]
    SS["target/screenshots/ on failure"]
    SURE["target/surefire-reports/"]
  end

  MVN --> SF --> RUN
  JENKINS --> MVN
  RUN --> OPT --> FEAT
  RUN --> DP
  DP -->|"each scenario"| HOOKS
  HOOKS --> GLUE
  GLUE --> WD
  GLUE --> WM
  GLUE --> MOCK
  RUN --> REP
  HOOKS --> SS
  SF --> SURE
```

**One-liner:** Maven → TestNG runner → Cucumber loads tagged features → per scenario: Hooks → steps in order → Hooks → next scenario.

---

## 2. Single scenario — execution order

```mermaid
sequenceDiagram
  participant M as Maven
  participant T as TestNG Runner
  participant C as Cucumber
  participant H as Hooks
  participant S as Step defs
  participant W as WireMock + Browser

  M->>T: run RunRazorpayOnboarding*Test
  T->>C: load features + glue (com.sample3.qa.razorpay)
  loop Each matching scenario
    C->>H: @Before order 0 start WireMock
    C->>H: @Before order 1 start Chrome
    C->>H: @Before order 2 clear TestContext
    C->>S: Given ...
    S->>W: navigate / upload / read mock JSON
    C->>S: When ...
    C->>S: Then ...
    C->>H: @After screenshot if failed, quit browser
  end
  C->>T: write cucumber-reports (json + junit xml)
```

---

## 3. Gherkin → Java (Given / When / Then)

Gherkin lines are **not** three different engines. Cucumber matches each line to **one Java method** (in order):

| Keyword | Typical role in this project |
|---------|------------------------------|
| **Given** | Setup: load mock data, open a route, “I reached … step” |
| **When** | Actions: click Continue, upload file, enter PAN/GST |
| **Then** | Assertions: headings, errors, URL, upload rejected |
| **And / But** | Same as the step type they follow |

**Example**

```gherkin
Given Razorpay onboarding test data is loaded from "..."
When I upload placeholder file "moa" from mock documents
Then Razorpay should reject upload exceeding 15 MB for MOA
```

→ `MockDataSteps` → `UploadSteps` → `UploadSteps.rejectMoa(...)`

**Glue package:** `com.sample3.qa.razorpay` (all `steps/**` subpackages).

**Background** blocks in a `.feature` file run before **every** scenario in that file, same matching rules.

---

## 4. Repository map (what lives where)

```mermaid
flowchart LR
  subgraph specs["Specifications"]
    TC["testcases/**/*.feature"]
    MD["mock_data/**"]
  end

  subgraph auto["Automation"]
    RUN["RunRazorpay*Test.java"]
    HK["hooks/Hooks.java"]
    ST["steps/**"]
    PG["pages/OnboardingMockPage.java"]
    SUP["support/WireMock, MockDataLoader"]
  end

  subgraph wire["WireMock UI"]
    HTML["src/test/resources/wiremock/__files/onboarding/"]
  end

  TC -->|"Cucumber reads"| RUN
  RUN --> ST
  ST --> PG
  ST --> SUP
  ST --> MD
  PG --> HTML
```

Selenium does **not** read `.feature` files; only Cucumber does, then calls your step methods.

---

## 5. TestNG’s role

| Piece | Role |
|-------|------|
| **TestNG** | Test runner Maven invokes; one “test” = entire Cucumber suite in a runner class |
| **AbstractTestNGCucumberTests** | Bridges TestNG ↔ Cucumber |
| **@CucumberOptions** | Features path, tags filter, glue package, report plugins |
| **@DataProvider scenarios()** | Feeds each Gherkin scenario as a TestNG test case |

You usually **do not** write `@Test` per scenario; the runner classes are the entry points.

---

## 6. Where outputs are saved

After `mvn test` from `tests/selenium-java-razorpay-onboarding/`:

| Output | Path |
|--------|------|
| Cucumber JSON / JUnit XML | `target/cucumber-reports/` (`razorpay-smoke.json`, `razorpay-negative.junit.xml`, …) |
| Surefire summary | `target/surefire-reports/` |
| Failure screenshots | `target/screenshots/` (from `Hooks.java` on failed scenario) |
| Console | Colored step list (`pretty` plugin) |

**Local runs**

```bash
cd tests/selenium-java-razorpay-onboarding
mvn test -Dtest=RunRazorpayOnboardingSmokeTest \
  -Dheadless=false \
  -Drazorpay.mockDataRoot=../../features/razorpay_onboarding/mock_data
```

Default in code: `headless=true` unless `-Dheadless=false`.

---

## 7. Jenkins pipeline (post-deploy quality gate)

```mermaid
flowchart TD
  A[Checkout] --> B{SKIP_DEPLOY?}
  B -->|no| C[Deploy frontend + backend parallel]
  C --> D[Health check curl FRONTEND_URL + BACKEND_URL]
  B -->|yes| E[Prepare mock PDFs if missing]
  D --> E
  E --> F[mvn test all RunRazorpay*Test runners]
  F --> G[evaluate_cucumber_pass_rate.py]
  G --> H{pass_rate >= QA_PASS_RATE_MIN default 95%?}
  H -->|yes| I[Pipeline SUCCESS]
  H -->|no| J[Pipeline FAIL]
  F --> K[Archive reports + screenshots]
  G --> K
```

**Pass rate formula:** `passed / (passed + failed) × 100` — **skipped** scenarios are not in the denominator.

**Parameters:** `SKIP_DEPLOY`, `FRONTEND_URL`, `BACKEND_URL`, `QA_PASS_RATE_MIN`, `RUN_RAZORPAY_ONBOARDING_QA`

**Deploy hooks:** wire `scripts/deploy/frontend.sh` and `scripts/deploy/backend.sh`, or edit `Jenkinsfile` stages.

Tests use **WireMock** (`localhost:8089`) by default; health checks validate deployed apps, while UI automation uses the mock harness until you point steps at real URLs.

---

## 8. How to read a failing test

```mermaid
flowchart TD
  F1[Open .feature scenario] --> F2[Find red step in console / report]
  F2 --> F3[Stack trace: com.sample3.qa.razorpay.steps...]
  F3 --> F4[Read step method body]
  F4 --> F5[Trace OnboardingMockPage / MockDataLoader / WireMock]
  F2 --> F6[Check target/screenshots/*.png]
```

---

## 9. Runner classes and tags

| Java class | Cucumber tags (approx.) |
|------------|-------------------------|
| `RunRazorpayOnboardingSmokeTest` | `@razorpay and @smoke and @selenium` |
| `RunRazorpayOnboardingNegativeTest` | `@razorpay and @negative and @selenium` |
| `RunRazorpayOnboardingTest` | `@razorpay and @selenium and not @slow` |

Filter one scenario locally:

```bash
-Dcucumber.filter.tags="@TC-RZ-NEG-SZ-001"
```

---

## 10. Mermaid viewing

- Renders on **GitHub** / **GitLab** in this `.md` file.
- In **VS Code / Cursor**: Markdown preview with Mermaid support, or a Mermaid extension.
- For slides or Confluence: export diagrams from [mermaid.live](https://mermaid.live) if you paste the fenced `mermaid` blocks.

---

*Last updated for the `sample3` Razorpay onboarding module and root `Jenkinsfile`.*