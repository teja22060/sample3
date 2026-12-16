# Razorpay onboarding — Selenium + TestNG + Cucumber

Separate Maven module. Features live in `features/razorpay_onboarding/testcases/`. Mock JSON/PDF fixtures: `features/razorpay_onboarding/mock_data/`.

## Stack

- Selenium 4, Cucumber 7, TestNG 7
- **WireMock** serves a local onboarding UI and stub APIs (`/api/v1/pan/validate`, `/api/v1/gstin/validate`, `/api/v1/ckyc/fetch`, OTP) under port **8089** by default.

## Jenkins

Repo root **`Jenkinsfile`**: optional frontend/backend deploy → health check → this module’s tests → **quality gate** (`scripts/jenkins/evaluate_cucumber_pass_rate.py`, default **95%** scenario pass rate via `QA_PASS_RATE_MIN`).

**Flow diagrams (Mermaid):** [docs/qa/razorpay-onboarding-automation-flow.md](../../docs/qa/razorpay-onboarding-automation-flow.md)

Agent needs **JDK 21**, **Maven**, **Chrome** (headed not required), **Python 3** for the gate script.

## Package layout (mirrors Gherkin folders)

| Java package | Gherkin folder |
|--------------|----------------|
| `steps.auth` | `auth/` |
| `steps.profiling` | `profiling/` |
| `steps.business_details` | `business_details/` |
| `steps.business_documents` | `business_documents/` |
| `steps.kyc` | `kyc/` |
| `steps.dashboard` | `dashboard/` |
| `steps.navigation` | `navigation/` |
| `steps.journey` | `journey/` |
| `steps.negative_validation` | `negative_validation/` |
| `steps.entity_variants` | `entity_variants/` |
| `steps.common` | shared steps (waits, uploads, assertions) |

## Run locally

```bash
cd tests/selenium-java-razorpay-onboarding

# Smoke (@razorpay @smoke @selenium)
mvn -q test -Dtest=RunRazorpayOnboardingSmokeTest -Dheadless=true \
  -Drazorpay.mockDataRoot=../../features/razorpay_onboarding/mock_data

# Negative size/format (@negative)
mvn -q test -Dtest=RunRazorpayOnboardingNegativeTest -Dheadless=true \
  -Drazorpay.mockDataRoot=../../features/razorpay_onboarding/mock_data

# Broader regression (excludes @slow)
mvn -q test -Dtest=RunRazorpayOnboardingTest -Dheadless=true \
  -Drazorpay.mockDataRoot=../../features/razorpay_onboarding/mock_data

# Visible browser
mvn -q test -Dtest=RunRazorpayOnboardingSmokeTest -Dheadless=false \
  -Drazorpay.mockDataRoot=../../features/razorpay_onboarding/mock_data
```

Oversize fixtures (`mock_oversize_*.pdf` / `.jpg`) must exist under `mock_data/files/` — run the Python generator if missing.

## Live Razorpay

Point `-Drazorpay.mockBaseUrl=` at real hosts only after replacing WireMock hooks and step URLs; default automation targets the WireMock harness only.