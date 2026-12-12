# Insurance claims & policy — test plan index

Domain scenarios live under `features/insurance/`. **Abbreviations:** [`features/insurance/GLOSSARY.md`](../../features/insurance/GLOSSARY.md). Each `.feature` file also defines terms in its `Feature:` description.

Align manual execution with policy schedules and rider wordings from your carrier document repository.

| Area | Feature files | Count (approx.) |
|------|---------------|-----------------|
| Policy / insured | `policy/primary_and_secondary_insured.feature` | 6 scenarios |
| Riders + secondary | `policy/riders_and_secondary_insured.feature` | 8 + outline |
| FNOL | `claims/fnol_intake.feature` | 7 |
| Death adjudication | `claims/death_claim_adjudication.feature` | 6 |
| Rider claims | `claims/rider_claims_with_secondary_insured.feature` | 7 |
| Documents | `claims/documents_and_investigation.feature` | 6 |
| Payout | `claims/payout_and_settlement.feature` | 5 |
| RBAC | `rbac/claims_operations_roles.feature` | 6 |

**Focus for Anusha-style policy-claims testing:** rider payability matrix when **secondary insured** is present (`TC-RDR-*`, `TC-CLM-020`–`026`), nominee/split payout, contestability, and CSR vs assessor segregation.