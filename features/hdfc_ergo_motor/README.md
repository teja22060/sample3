# HDFC ERGO — Private Car Insurance (motor journey)

End-to-end Gherkin for **https://motor.hdfcergo.com** (Comprehensive car insurance quote → pay → policy).

Reference UI flow from manual exploration (Dec 2025): registration **KA42M4897**, manual path **Nissan MICRA ACTIVE XL**, year **2013**, RTO **Bengaluru (KA-04)**.

## Journey map (progress indicator)

| Step | Route (typical) | Progress | Feature folder |
|------|-----------------|----------|----------------|
| 1 | `/` — registration number | — | `quote/` |
| 2 | Loader — fetch vehicle | — | `quote/`, `vehicle/` |
| 3 | `/register-vehicle` — make/model/year/city | — | `vehicle/` |
| 4 | `/plan-details` — plan, IDV, NCB, premium | ~10% | `plan/` |
| 5 | `/add-ons` — covers & add-ons | ~25% | `addons/` |
| 6 | `/other-details` — reg/engine/chassis, prev policy | ~40% | `details/` |
| 7 | `/owner-details` — proposer & contact | ~50% | `proposer/` |
| 8 | `/nominee-details` — nominee (if PA/owner) | ~55% | `nominee/` |
| 9 | `/review` — summary & declarations | ~70% | `review/` |
| 10 | `/payment` — pay premium | ~85% | `payment/` |
| 11 | `/policy-confirmation` — policy no, status | 100% | `policy/` |

Routes after 40% are **inferred** from standard motor e-commerce; adjust locators when implementing automation.

## Waits (automation)

Production fetches are slow. Every scenario that submits a registration number or clicks **Get Quote** should include:

```gherkin
And I wait until the HDFC ERGO loader is not visible
```

Loaders observed: `Fetching your vehicle details`, `Validating vehicle...`, `Validating your vehicle details...`

Recommended explicit timeout: **60–120 seconds** for vehicle fetch; **30–60 seconds** for premium recalculation after IDV/NCB/add-on change.

Tags: `@slow` on loader-heavy scenarios.

## Business rules used in calculation scenarios (illustrative)

These examples support **test oracles**; confirm against HDFC ERGO actuarial spec / rating API before production sign-off.

### GST (India — motor insurance)

- **Goods & Services Tax rate:** **18%** on gross premium (OD + TP + add-ons − discounts), unless exempt rider applies.
- **Formula:** `GST = round(net_taxable_premium × 0.18)` (rounding as per insurer — examples use nearest rupee).

### Premium breakup (from observed quote)

| Component | Amount (₹) |
|-----------|------------|
| Basic OD Premium | 5,603 |
| NCB discount (20%) | −1,121 |
| Basic Third Party Premium | 3,416 |
| **Net before GST** | **7,898** |
| GST (18%) | 1,422 |
| **Total premium (Incl. GST)** | **9,320** |

Checks:

- `NCB amount = round(Basic OD × NCB%)`
- `Net OD = Basic OD − NCB amount`
- `Net taxable = Net OD + TP + add-ons − other discounts`
- `Total = Net taxable + GST`

### IDV / depreciation (private car, schedule for tests)

Age counted from **registration date** to **policy start date** (calendar years; use insurer table in UAT).

| Vehicle age | IDV as % of ex-showroom price |
|-------------|-------------------------------|
| ≤ 6 months | 95% |
| > 6 months – 1 year | 85% |
| Year 2 | 80% |
| Year 3 | 70% |
| Year 4 | 60% |
| Year 5 | 50% |
| > 5 years | 50% (or agreed value; cap per underwriting) |

**Example:** Ex-showroom ₹2,64,610, registration Dec 2013, policy Dec 2025 → age > 5 years → IDV ≈ **50%** → **₹1,32,305** (matches observed plan-details IDV).

### NCB (No Claim Bonus)

- Selected on plan-details; reduces **OD** portion only.
- Prior claim toggle **on** typically resets NCB to **0%**.

## Tags

- `@hdfc_ergo` — all scenarios in this tree
- `@motor` — car insurance
- `@smoke` — short path to premium display
- `@regression` — full funnel
- `@selenium` — UI automation (glue not in repo yet)
- `@slow` — long external API waits
- `@calc` — premium / IDV / GST assertions
- `@payment_test_mode` — needs UAT payment credentials; do not run on live card without approval
- `@manual` — human verification only

## Test data

| Data | Value |
|------|--------|
| Registration (happy path) | `KA42M4897` |
| Manual make / model / variant | Nissan / MICRA / MICRA ACTIVE XL |
| Registration year | 2013 |
| RTO city | Bengaluru (KA-04) |
| Plan | Comprehensive, 1 Year |

Use synthetic engine/chassis/policy numbers in lower environments; never use real PII in shared repos.

## Selenium (Java + Cucumber)

Module: `tests/selenium-java-hdfc-ergo-motor/` — glue package `com.sample3.qa.hdfc` (separate from workspace auth `tests/selenium-java/`).

```bash
make test-e2e-hdfc-motor-calc   # @calc only (no browser)
make test-e2e-hdfc-motor-smoke  # @smoke UI on motor.hdfcergo.com
make test-e2e-hdfc-motor        # full @hdfc_ergo (@selenium + @calc)
```

`-DmotorBaseUrl=…`, `-DhdfcErgo.uat=true` for `@payment_test_mode`.