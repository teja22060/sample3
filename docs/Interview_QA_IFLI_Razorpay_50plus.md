# Interview Q&A — Anusha Kalla (IFLI · Payments onboarding · Razorpay-style KYC)

**Candidate:** Kalla VVNSSLM Anusha · Senior QA Engineer · Selenium · Java · BDD · Verification engineering  
**Contact:** +91-9381849828 · kallaanusha16@gmail.com  
**Resume date:** 2026-12-09  

**Purpose:** Question–answer bank aligned to **your** resume plus deep Razorpay merchant-onboarding scenarios (portfolio / Girimiti-parallels).

### Your timeline (use verbatim in “walk me through your career”)

| Period | Role | Employer | What to say |
|--------|------|----------|-------------|
| **May 2026 – Present** (7 mo) | QA / verification engineering | **Inglodia** | AI gateway, LangSmith evals, FastAPI smoke, Docker Compose in GitHub Actions |
| **May 2024 – Apr 2025** (11 mo) | QA Automation Engineer | **Girimiti** | Geidea, Verifone, **Pine Labs** — **onboarding, KYC**, gateway APIs; Java Selenium Cucumber Jenkins; Newman first |
| **Aug 2023 – Feb 2024** (7 mo) | DevOps intern | **CuriousBee (Solvio)** | EdTech CI/deploy support — *not counted in QA tenure* |
| **Jun 2015 – Mar 2019** (3y 9m) | QA Engineer | **Amaravathi Infotech** | **India First Life Insurance (IFLI)** + **Infinity Learn**; manual 2015–17, automation 2017–19 |
| **Total QA experience** | | | **5 years 3 months** (table only) |

**Tools to name:** Java, Selenium, Cucumber, TestNG, Maven, Jenkins, Postman/Newman, POM, Gherkin, Playwright (selective smoke 2024+), JIRA, WireMock, SQL spot checks, LangSmith (current), Cursor/MCP.

### Project mapping (what’s on resume vs interview depth)

| Interview topic | Ground in resume | How to answer if they say “motor” or “Razorpay” |
|-----------------|------------------|------------------------------------------------|
| **IFLI** | Life insurance **enrollment & servicing** E2E at Amaravathi | Lead with **life** flows you tested; motor is same **quote → pay → policy** pattern—use Part D motor bullets only if you personally tested motor or as **transferable insurance QA** |
| **Onboarding / KYC / docs by entity type** | Girimiti **merchant onboarding**, KYC approve/reject/rework, PCI sandbox | Same discipline as **Razorpay** (PAN, GST, entity-specific uploads)—reference Girimiti first, then Razorpay catalog if asked for depth |
| **Razorpay portal** | Not a named employer | “I built a **structured Gherkin + mock entity catalog** for Razorpay Payments onboarding (14 subtypes) to mirror what I did at Girimiti on KYC/documentation rules.” |

**How to answer (30–90 seconds unless they ask “go deeper”):**

1. **Context** — product, team, constraint (1 sentence).  
2. **Your role** — what you owned.  
3. **Action** — what you did (specific: Gherkin, data, env, defect).  
4. **Result** — measurable or qualitative outcome.  
5. **Learning** — one line for “challenge” questions.

For **technical** questions, add: rule under test, test layers (API/UI), data, negative cases, traceability.

---

## Part A — Challenges writing test cases (use on any project)

### Q1. What was the hardest part about writing test cases on IFLI (India First Life Insurance)?

**Resume-aligned answer:** At **Amaravathi**, on **IFLI**, I was **manual-first (2015–2017)** then **automation (2017–2019)**. The hardest part was **translating life product rules into repeatable cases**—enrollment, nominees, premium payment, and **servicing** after issuance—when BRD language was vague (“valid age band,” “relationship codes”). I used **traceability matrices**, walked BAs through **Given/When/Then** examples, and only then locked **Gherkin** for stable enrollment paths. That cut UAT rework and gave juniors a clear manual pack before we automated.

**If they ask specifically about motor insurance:** “On IFLI my delivery was **life enrollment and servicing**. I have not listed a separate motor product on my resume; motor QA uses the same patterns—**asset details → premium → proposal → payment → policy document**—and I can test it the same way using decision tables and API checks on premium and policy status.”

### Q2. What challenges did you face writing test cases for merchant onboarding (Girimiti / Razorpay-style)?

**Resume-aligned answer:** At **Girimiti** (Geidea, Verifone, **Pine Labs**), onboarding and **KYC** were not one path—**approve, reject, rework**, gateway errors, and **PCI sandbox** data discipline. The hard part was **state + documents**: what is required before capture/settlement APIs pass. I ran **Postman/Newman before UI**, grouped cases by **KYC outcome**, and used **Gherkin + Jenkins** smoke/regression groups.

**Razorpay depth (portfolio):** Same idea as Razorpay—**Registered vs Unregistered**, **14 subtypes**, different **MOA/AOA/PAN fourth character**. I avoided combinatorial explosion with a **documentation profile matrix** (Part C), **one golden E2E per subtype**, and component tests for PAN, GST, bank, CKYC.

### Q3. How did you handle incomplete or changing requirements while designing tests?

**Sample answer:** I logged **assumptions** in the test case (with story link), ran a **15-minute triage** with BA/PO when a rule blocked automation, and tagged cases `@pending_business_rule` in Cucumber until sign-off. For Razorpay, when copy changed (“Fetching details…”), I anchored assertions on **stable milestones** (headings, component IDs) from `explicit_waits.json` rather than transient loader text.

### Q4. Describe a time test data was the main blocker.

**IFLI sample:** Synthetic vehicle registration numbers and chassis VINs had to match **format validators** without using real customer data. I built a **data factory** (CSV/JSON + SQL seeds) with valid/invalid boundaries and masked PII in lower environments.

**Razorpay sample:** We used **synthetic PAN/GSTIN** per entity JSON, with correct **fourth character** per subtype (`C` for company, `P` for proprietorship, etc.) and **mock PDF fixtures** under `mock_data/files/` so upload size tests (5 MB PAN, 15 MB MOA/AOA) were repeatable.

### Q5. How do you decide what not to automate?

**Sample answer:** I automate **repeatable, stable, high-risk** paths. I keep **exploratory** and **first-of-a-kind regulatory** checks manual. On IFLI, **one-off IRDAI circular changes** got manual sanity first; once stable, we added regression. On Razorpay, **new subtype** got one manual charter before we extended the entity JSON catalog.

### Q6. How do you write test cases for integrations (payment gateway, CKYC, core policy)?

**Sample answer:** **Contract-first:** Postman/Newman for API status codes, schema, and idempotency; **WireMock** or stubs when downstream is flaky; UI only for **orchestration** (user sees success/failure). For IFLI payment, I asserted **callback + policy status** in DB/API, not only the thank-you page. For Razorpay CKYC, I stubbed **OTP/CKYC** responses and tested **timeout and retry** UI separately.

### Q7. What do you do when developers say “that scenario will never happen”?

**Sample answer:** I ask **what happens if it does**—error code, audit log, support impact. If risk is low, I mark **priority P3** but keep a **single negative case**. If it is a **compliance/control** issue (wrong PAN type, wrong settlement account), I keep it **P1** and cite **business rule** or prior production defect. I prefer **data** over debate.

### Q8. How do you maintain test cases across releases?

**Sample answer:** **Traceability:** story ID → scenario tag (`@TC-RZ-BD-001`). **Versioned mock data** in Git. **Retire** scenarios when features die; **don’t** leave orphaned tests failing CI. Quarterly **suite review** with BA: drop duplicates, merge overlapping PAN tests.

### Q9. Challenges with negative testing in insurance?

**Sample answer:** Boundary values for **age, sum insured, vehicle CC, geographic zone**, and **blacklisted models**. Also **concurrency**—double payment click. I document **expected error message** and **whether partial policy is created** (critical for motor quote-to-policy).

### Q10. Challenges with localization and copy-heavy fintech UIs?

**Sample answer:** Razorpay uses **dynamic copy** and loaders. I assert **milestone headings** and **field labels** from a **copy sheet**, not full paragraph text. For “Why is GSTIN suggested?” tooltips, one **smoke** checks presence; deep copy checks only when marketing/legal changes the story.

---

## Part B — Handling objections from teammates

### Q11. A developer said your bug is “not reproducible.” What do you do?

**Sample answer:** I bring **environment, build, user role, data snapshot, timestamps, video/trace** (Playwright trace), and **HAR** if needed. I reproduce on **same tier** (QA vs UAT). If intermittent, I log **frequency** and **hypothesis** (race, cache). I stay factual—goal is fix, not win argument.

### Q12. Product said there is no time to fix before release; how do you respond as QA?

**Sample answer:** I **quantify risk**: affected personas, workaround, regulatory exposure. I offer **mitigation**: feature flag off, limited pilot, hotfix window. I never silently pass—I document **waived defect** with approver name. For motor **premium miscalculation**, I would escalate; for cosmetic onboarding tooltip, we might waive with ticket.

### Q13. A teammate objected that automation is “too expensive” for onboarding variants.

**Sample answer:** I showed **cost of manual regression** per release × 14 subtypes. Proposal: **data-driven Cucumber**—one scenario outline, examples from `entities/*.json`. **One E2E smoke** on Private Ltd nightly; full matrix weekly. **ROI in 2–3 sprints.**

### Q14. DevLead wants to skip API tests and “only automate UI.”

**Sample answer:** Onboarding **validations** (PAN format, GSTIN checksum) are cheaper and stabler at **API/component** level. UI catches **wrong field shown for Trust vs Pvt Ltd**. I advocated **pyramid**: 60% API/component, 30% UI happy paths, 10% exploratory.

### Q15. BA said two subtypes “use the same screen” so one test is enough.

**Sample answer:** I agreed for **layout** but not for **rules**—e.g. **MOA/AOA required** for Private Ltd but not for Judicial Person. I proposed **shared steps** + **subtype-specific examples** in Scenario Outline.

### Q16. Offshore teammate disagreed on expected result for PAN fourth character.

**Sample answer:** I pulled **official rule table** (PAN 4th char vs entity type), aligned with **Razorpay mock_data MANIFEST**, and asked BA for **one-line rule** in the story. We updated **entity JSON** as single source of truth for automation and manual testers.

### Q17. How do you handle pushback when you raise a severity-1 defect late in the cycle?

**Sample answer:** I separate **emotional timing** from **impact**. I show **steps, data, policy/merchant impact**, and **suggested fix scope**. I offer **retest plan** same day. I avoid blame—”found on build X, blocking release criterion Y.”

### Q18. Scrum Master wants to close “too many” bugs as duplicate.

**Sample answer:** I **merge only** when same root cause and same fix. Otherwise I link **related** but keep separate if symptoms differ (e.g. upload fails vs validation message wrong). I use **consistent titles** and components for easier dedup.

### Q19. You and another QA disagree on test approach.

**Sample answer:** We **timebox** a spike: both run 5 cases, compare **defect find rate** and **maintenance cost**. We agree standard for the squad (Gherkin tags, data location). Escalate to lead only if **release risk** differs.

### Q20. Developer objects: “Automated tests are flaky, disable them.”

**Sample answer:** I analyze **failure taxonomy**: locator drift vs data vs env vs true bug. Fix **root cause**—explicit waits from config, isolate test data, mock external CKYC. **Quarantine** only with ticket and owner; never permanent silent skip without plan.

---

## Part C — Razorpay: company types & how documentation changes

Use this table in interviews when asked “how does testing differ by merchant type?”

| Registration | Subtype (examples) | Business PAN | MOA / AOA | Other docs | GSTIN / address | Notes for testing |
|--------------|-------------------|--------------|-----------|------------|-----------------|-------------------|
| Registered | Private Limited | Company PAN (`…C…`) | Required | Board resolution, etc. | Often suggested from PAN | Full E2E reference path |
| Registered | Public Limited | Company PAN (`C`) | Required | Similar to Pvt Ltd | GST flow | Listed company copy may differ |
| Registered | Section 8 | Company PAN (`C`) | Required | NGO-specific | Verify nonprofit GST rules | |
| Registered | LLP | Firm PAN (`F`) | LLP agreement | Partner details | | No Pvt Ltd MOA/AOA |
| Registered | Partnership | Firm PAN (`F`) | Partnership deed | | | Proprietor vs firm PAN |
| Registered | Trust | Trust PAN (`T`) | Trust deed | Trustee ID | | |
| Registered | Society | Varies | Society docs | | | Subtype-specific matrix |
| Registered | HUF | HUF PAN (`H`) | HUF deed / Karta PAN | | | |
| Registered | Government | Govt PAN (`G`) | Authorization letters | | | |
| Registered | Judicial Person | (`J`) | Court order | | | Often **no** MOA/AOA |
| Registered | Local Authority | (`L`) | Municipal docs | | | |
| Unregistered | (none / individual) | Personal PAN (`P`) | N/A | Minimal KYC | | Shorter funnel |
| Proprietorship | — | Personal PAN (`P`) | Udyam/shop est. optional | | | Brand name rules |

**Documentation strategy for test design:**

1. **Entity JSON per subtype** — all field values and `documents_required` array.  
2. **Positive:** each subtype completes onboarding with correct uploads.  
3. **Negative:** wrong PAN 4th char for selected subtype; oversize files; invalid GSTIN checksum.  
4. **Cross-cutting:** bank account name match, signatory OTP, operational vs registered address.

### Q21. Explain how documentation requirements change across company types on Razorpay.

**Sample answer:** (Walk one row from table.) “Private Limited requires **MOA, AOA, company PAN with C**, and GSTIN derivation from PAN; Judicial Person may **omit MOA/AOA** but needs **court-order** class documents. Tests must not reuse Pvt Ltd uploads for LLP—we drive uploads from **entity JSON** per subtype.”

### Q22. How did you test Registered vs Unregistered merchants differently?

**Sample answer:** Unregistered paths skip **subtype grid** and company document packs; assertions verify **fields not shown**. Registered paths require **subtype selection** and **document step** gating before bank/CKYC.

### Q23. How do you test PAN fourth-character validation?

**Sample answer:** Data table: subtype × PAN × expected pass/fail. Examples: Pvt Ltd with `…P…` (personal) must fail; proprietorship with valid `P` passes. Cases live in `invalid_values.json` + positive entity files.

### Q24. How do you test upload limits?

**Sample answer:** Separate fixtures: **5 MiB** cap business/signatory PAN; **15 MiB** MOA/AOA. Use generated `mock_oversize_*` files; assert **reject message** and **no partial onboarding state** (no erroneous “Continue” enable).

### Q25. How do you test GSTIN suggestion vs manual entry?

**Sample answer:** After PAN + incorporation date, assert **suggested GSTIN** matches algorithm stub; test **edit GSTIN**, **invalid checksum**, and **state code mismatch** with registered address.

### Q26. What is your approach to CKYC / OTP steps in automation?

**Sample answer:** Stub **test OTP** from `otp_and_ckyc.json`; test **wrong OTP**, **expired OTP**, **resend cooldown**. Keep **one live staging smoke** manual or scheduled if stubs differ from UAT.

### Q27. How do you structure Gherkin for 14+ entity types without 14 duplicate features?

**Sample answer:** **Scenario Outline** with `entity_key` column; Background loads mock data; tags `@private_limited` for smoke. **Component features** for PAN, documents, bank; **one E2E** per critical subtype.

### Q28. Technical: how do you validate onboarding state machine?

**Sample answer:** Track **milestone flags** (business_details, documents, bank, kyc) via API if available, else **URL + visible stepper**. After failure, **refresh browser**—user should not skip mandatory steps.

### Q29. How do you test “Continue” disabled/enabled rules?

**Sample answer:** Table-driven: missing PAN upload → disabled; invalid PAN format → error + disabled; all valid → enabled. Playwright `expect(locator).toBeEnabled()` after explicit wait.

### Q30. Regression strategy after Razorpay UI component rename?

**Sample answer:** Page objects / **role+name** locators; contract tests on **data-testid** if eng provides; run **component suite** first, then one E2E smoke.

---

## Part D — IFLI life insurance (resume) + motor-style technical drill

**Resume anchors (say these first):** life **enrollment** E2E, **servicing**, Infinity Learn **course/admin** flows in parallel at Amaravathi; manual packs → BDD automation; mentored juniors on **Gherkin and stable locators**.

**Motor / vehicle (use when interviewer pushes motor or general insurance):** quote → proposal → payment → policy; vehicle master, **IDV**, add-ons, **NCB**; same payment and core-policy integration thinking as life.

### Q31. Walk through an IFLI flow you tested end-to-end.

**Resume-aligned answer:** On **IFLI**, I tested **enrollment** from customer/agent entry through **premium/payment** to **policy issuance**, and **servicing** changes after issuance. I covered **smoke/sanity/regression** packs and **UAT** support with JIRA defects tied to release. Each transition—**back navigation**, **session timeout on payment**, **duplicate submit**—had explicit expected results.

**Motor variant (if needed):** vehicle details → premium (OD/TP/add-ons) → proposal → payment → policy PDF; assert **premium recalc** on back navigation.

### Q32. What are the main test scenarios for premium calculation?

**Sample answer:** **Equivalence classes:** vehicle type, fuel, cubic capacity, zone, age, NCB slab, voluntary deductible. **Boundary:** min/max IDV, zero NCB, max add-ons. Compare premium against **actuarial spreadsheet** or golden API response—not only UI total.

### Q33. How do you test motor add-ons?

**Sample answer:** Toggle each add-on; assert **premium delta** and **wording on policy schedule**. **Mutually exclusive** add-ons cannot be selected together. Remove add-on before payment resets total.

### Q34. What integration points did you focus on for IFLI?

**Sample answer:** **Payment gateway** (success/failure/pending), **SMS/email** triggers, **core policy admin** policy number allocation. API assertions on **policy status**; UI for customer messaging.

### Q35. Technical: how did Jenkins and deployment fit your IFLI / Amaravathi work?

**Resume-aligned answer:** From **2017–2019** I automated with **Selenium, Cucumber-JVM, TestNG, Maven**, and triggered **smoke/regression in Jenkins** after Amaravathi builds. My gate was **functional smoke**—login, one **enrollment or servicing** path, API smoke via **Postman**—before sign-off. I did not own infra; I paired with dev on **build ID** in every JIRA defect.

### Q36. How do you test vehicle master / MMV dropdown dependencies?

**Sample answer:** Select **make** → only valid **models** load; invalid combinations blocked. **API cache** refresh when master updates. Performance: dropdown under N seconds.

### Q37. Negative: invalid registration number formats.

**Sample answer:** State-wise format rules; special characters; **BH series** if applicable. Error copy and **no proposal number** created.

### Q38. How do you test policy document PDF/content?

**Sample answer:** Sample policies for each product variant; verify **mandatory clauses**, **correct premium**, **vehicle details**, **IRDAI UIN** if shown. PDF text extraction or visual baseline for stable templates.

### Q39. UAT challenges with business users on motor?

**Sample answer:** Business tests **real-world vehicles**; I provided **UAT scripts** with plain-language steps and **expected premium ranges**. Logged **rule gaps** when UAT “expected” differed from signed BRD.

### Q40. How do you regression-test after a premium rate change?

**Sample answer:** **Tagged suite** `@premium_engine`; rerun golden cases with **new rate tables**; diff report against baseline JSON. Manual sign-off on **top 10 brokers/agents** scenarios if applicable.

### Q41. Security/privacy considerations in motor testing?

**Sample answer:** No real customer PII in lower env; **mask** registration numbers in logs; **role-based access** for agent vs customer portal. **OWASP** spot checks on payment redirect.

### Q42. Difference testing motor vs life products on same insurer portal?

**Sample answer:** Motor is **asset-based, yearly OD/TP, IDV**; life is **sum assured, medical underwriting, longer tenure**. Test cases must not assume same **payment frequency** or **document** sets.

### Q43. How do you handle test environment instability for IFLI?

**Sample answer:** **Scheduled health check**; **retry** only for known infra failures with cap; **block release** if payment sandbox down. Coordinate **maintenance windows** with ops.

### Q44. API vs UI coverage split for motor?

**Sample answer:** **Premium API** gets full boundary matrix; UI **one happy path per channel** (web/mobile). **Payment callback** API-only with simulated webhooks.

### Q45. Defect example you are proud of on insurance work?

**Sample answer:** [Prepare STAR:] Found **NCB not resetting** on vehicle change at proposal stage—premium understated. **Severity high**; fix before production; added **regression** in suite.

---

## Part E — General QA craft (apply to both projects)

### Q46. Difference between smoke, sanity, and regression in your words?

**Sample answer:** **Smoke:** build/deploy alive, login, one critical path. **Sanity:** focused on **changed module** after fix. **Regression:** broad **release** pack before go-live.

### Q47. How do you write a good defect report?

**Sample answer:** Title = **user impact**; steps minimal; **expected vs actual**; environment; attachments; **business rule** reference.

### Q48. Experience with BDD and stakeholders reading scenarios?

**Sample answer:** Razorpay Gherkin reviewed in **refinement**; BA signed entity outlines. IFLI motor scenarios used **business language** (NCB, IDV) not locator jargon.

### Q49. Tools you used end-to-end?

**Sample answer:** [Customize] **Selenium/Playwright**, **Cucumber**, **Postman/Newman**, **Jenkins/GitHub Actions**, **JIRA**, **SQL** for policy/merchant state, **BrowserStack** optional.

### Q50. How do you estimate testing effort for a new subtype (Razorpay) or product (motor)?

**Sample answer:** Count **new rules × (positive + negatives)** + **integration points** + **automation reuse** from similar subtype. Add **20%** for clarifications. Pilot with **one week** spike.

### Q51. How do you measure quality?

**Sample answer:** **Escaped defects**, **automation pass rate**, **coverage of requirements**, **cycle time** to retest, **UAT defect density**—not “number of test cases written.”

### Q52. Tell me about a missed bug and what changed after.

**Sample answer:** [Honest STAR] Missed **edge case** because data combo not in matrix. Added **pairwise** or **decision table** review in test design checklist.

### Q53. How do you onboard a new QA to Razorpay or IFLI?

**Sample answer:** **Domain deck** (this doc + entity matrix), **walkthrough recording**, **pair on one E2E**, assign **component features** first.

### Q54. How do you work with developers in Agile?

**Sample answer:** **Three Amigos**, review **testability** early, **shift-left** API tests when swagger available, **demo** failures with trace not just “failed.”

### Q55. Why should we hire you for fintech/insurance QA?

**Resume-aligned answer:** **5+ years** spanning **IFLI life** and **payments onboarding/KYC** at Girimiti, plus current **verification engineering** (gateway, LangSmith). I am **manual-first in design, automation-second in execution**—Java/Selenium/Cucumber, Newman before UI, Jenkins gates. I handle teammate objections with **logs, builds, and business rules**, not opinions.

### Q56. What are you doing today at Inglodia?

**Sample answer:** **Verification engineering** for AI-mediated apps and an **AI gateway**: pass/fail **criteria** on model output (evidence, refusals, policy), **LangSmith** traces/datasets/evaluators, gateway **token save/refresh** and auth into LangChain/LangGraph flows; regression on auth/RBAC/APIs with Gherkin, Postman, Selenium/Java, light Python on FastAPI; **Docker Compose** in GitHub Actions.

---

## Part F — Rapid technical drill (short answers)

| # | Question | Pointer |
|---|----------|---------|
| 57 | What is IDV? | Insured Declared Value—motor; max claim for vehicle damage. |
| 58 | What is NCB? | No Claim Bonus—motor; claim-free discount. |
| 59 | OD vs TP cover? | Own damage vs third party—motor liability. |
| 60 | Life vs motor at IFLI? | Resume: **life enrollment/servicing**; motor = same payment/policy discipline if asked. |
| 61 | GSTIN format? | 15 chars—Razorpay/Girimiti KYC negatives. |
| 62 | PAN structure? | 4th char = entity type—Razorpay subtype tests. |
| 63 | PCI vs onboarding KYC? | Girimiti: **PCI sandbox discipline** + KYC states—separate from pure UI copy tests. |
| 64 | Newman before UI? | Your Girimiti pattern—API auth/capture/errors before Selenium depth. |
| 65 | LangSmith in one line? | Traces + datasets + evaluators; **high confidence ≠ pass** if grounding/policy fails. |
| 66 | Explicit vs implicit wait? | `WebDriverWait` preferred; stable locators (mentored juniors on this at Amaravathi). |
| 67 | Traceability ID format? | `@TC-RZ-BD-PAN-001` → JIRA story. |

---

## Part G — “Tell me about a time…” one-liner themes (expand in interview)

| Theme | IFLI angle | Razorpay angle |
|-------|------------|------------------|
| Conflict | Premium rule disagreement with BA | Subtype doc list disagreement with dev |
| Deadline | Release with payment integration risk | Launch new subtype with partial automation |
| Leadership | Mentored manual tester on data factory | Defined entity JSON standard for squad |
| Mistake | Wrong NCB test data assumption | Used Pvt Ltd PAN on LLP scenario |
| Innovation | Premium golden JSON diff | Gherkin outline + 14 entity JSONs |

---

## Before the interview — checklist (Anusha)

- [ ] Open with **5y 3m QA** and the **four-employer table** (skip Solvio in QA total).  
- [ ] STAR story 1: **IFLI** — manual traceability → BDD automation, mentored juniors.  
- [ ] STAR story 2: **Girimiti** — onboarding/KYC + Newman-before-UI + Jenkins groups.  
- [ ] Optional STAR 3: **Inglodia** — LangSmith eval caught policy/grounding failure.  
- [ ] Razorpay: Part C matrix + “same as Pine Labs/Geidea documentation rules.”  
- [ ] One objection story: developer “not reproducible” → build ID, logs, video/trace.  

**Related repo assets (Razorpay practice):** `features/razorpay_onboarding/` (Gherkin, `mock_data/entities/*.json`).

---

*Tailored to Anusha Kalla resume 2026-12-09. Do not claim motor or Razorpay employer unless true; use bridges above.*