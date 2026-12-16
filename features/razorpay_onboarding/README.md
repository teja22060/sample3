# Razorpay Payments onboarding — Gherkin catalog

Executable specifications for **Razorpay Payments merchant onboarding** (`accounts.razorpay.com`, `easy.razorpay.com`, `dashboard.razorpay.com`). UI reference: `screenshots/` (01–40).

**Mock data:** `mock_data/` — synthetic PANs, GSTINs, names, and document placeholders only.

**Gherkin features:** `testcases/` — all `.feature` files and scenario folders.

**Automation:** `tests/selenium-java-razorpay-onboarding/` (Selenium + TestNG + Cucumber + WireMock). CI: repo root `Jenkinsfile` (post-deploy QA, **95%** Cucumber pass-rate gate by default). Diagrams: [docs/qa/razorpay-onboarding-automation-flow.md](../../docs/qa/razorpay-onboarding-automation-flow.md).

| Folder | Scope |
|--------|--------|
| `testcases/auth/` | Country of incorporation |
| `testcases/profiling/` | Pre-onboarding PAN and entity gate |
| `testcases/business_details/` | Type, subtype, PAN, CKYC, brand, review |
| `testcases/business_documents/` | MOA/AOA (and variants), GSTIN, review |
| `testcases/kyc/` | Board resolution/POA, signatory, OTP, address, bank |
| `testcases/dashboard/` | Test Mode home after submission |
| `testcases/navigation/` | Sidebar milestones, async government/CKYC explicit waits |
| `testcases/journey/` | End-to-end paths |
| `testcases/entity_variants/` | Cross-entity document matrix |
| `testcases/negative_validation/` | Size limits, PAN/GST/mobile format, cross-step guards |
Tags:

- `@razorpay` — all scenarios in this tree
- `@onboarding` — onboarding flow
- `@selenium` — intended for UI automation (step definitions not in repo yet)
- `@smoke` / `@regression` / `@slow` — as marked per scenario

Screenshot index (filename prefix):

| Screens | Milestone |
|---------|-----------|
| 01 | Auth — country |
| 02–03 | Profiling PAN & type |
| 04 | Onboarding load |
| 05–19 | Business details |
| 20–30 | Business documents |
| 31–39 | KYC |
| 40 | Dashboard Test Mode |