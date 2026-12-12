# Insurance domain glossary (life insurance — India)

Use this with Gherkin under `features/insurance/`. In features, the **Feature** narrative lists terms used in that file.

| Abbreviation | Full form | Meaning in tests |
|--------------|-----------|------------------|
| **FNOL** | First Notice of Loss | First report of a claim event to the insurer; starts claim registration |
| **ADB** | Accidental Death Benefit (rider) | Extra sum paid if death is due to accident, per rider wording |
| **CI** | Critical Illness (rider) | Lump sum on diagnosis of listed critical illnesses, often with survival period |
| **WOP** | Waiver of Premium (rider) | Future premiums waived after qualifying disability (e.g. TPD) |
| **HOSP_CASH** | Hospital Cash (rider) | Daily cash benefit during hospitalization, up to day limits |
| **TPD** | Total Permanent Disability | Medical status that may trigger WOP or disability benefits |
| **DOD** | Date of Death | Event date for mortality claims |
| **KYC** | Know Your Customer | Identity/address verification (e.g. Aadhaar, PAN) for payees |
| **NEFT** | National Electronic Funds Transfer | Bank transfer rails for claim payout (India) |
| **TDS** | Tax Deducted at Source | Withholding tax on certain payouts (e.g. Section **194DA** of Income Tax Act) |
| **FIR** | First Information Report | Police report for accident/unusual death |
| **PM** | Post-mortem report | Autopsy report, often mandatory for accidental death |
| **CSR** | Customer Service Representative | Front-office role; FNOL intake, limited authority |
| **ICU** | Intensive Care Unit | Hospital care level; may affect hospital cash rider |
| **INR** | Indian Rupee | Currency in benefit amounts |
| **JL** | Joint life (policy structure) | Primary + secondary life assured on one policy |
| **Term / TERM20** | Term life product | Pure risk cover for a fixed term (example product code) |
| **Contestability** | Contestability period | Initial policy years when insurer may investigate misrepresentation |
| **Repudiation** | Claim repudiation | Formal rejection of claim liability |
| **Endorsement** | Policy endorsement | Mid-term change (e.g. add secondary insured, rider change) |
| **Sum assured** | Sum assured (face amount) | Guaranteed death benefit on base policy |
| **Nominee** | Nominee | Person entitled to receive claim proceeds per policy record |
| **Appointee** | Appointee | Adult receiving payout on behalf of minor nominee |
| **IFSC** | Indian Financial System Code | Bank branch identifier for NEFT |
| **Life assured / insured** | Life assured | Person whose life is covered (primary or secondary) |

### Role names (RBAC)

| Term | Full form |
|------|-----------|
| Claims Assessor | Claims officer who investigates and decides routine claims |
| Claims Supervisor | Senior approver for high amounts or escalations |
| Medical Officer | Reviews medical cause-of-death / disability evidence |
| Payout Operations | Finance team executing NEFT after approval |