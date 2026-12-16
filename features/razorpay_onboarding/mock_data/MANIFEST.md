# Razorpay onboarding — mock test data

Synthetic data only. Do not use production PANs, GSTINs, bank accounts, or real merchant documents.

## Layout

| Path | Purpose |
|------|---------|
| `entities/*.json` | Per–business-type merchant profiles |
| `users.json` | Sign-up identities (email, display name) |
| `documents.json` | Upload filenames, `files_directory`, size limits |
| `invalid_values.json` | PAN, GSTIN, mobile, OTP, bank negative inputs |
| `explicit_waits.json` | Suggested Selenium timeouts and loader copy |
| `files/*.pdf` | Real minimal PDF fixtures (MOA, AOA, PAN, GST, etc.) |
| `files/*.jpg` | Valid and oversize (>5 MiB) JPEG fixtures |
| `files/mock_oversize_*` | MOA/AOA/board >15 MiB; PAN JPG/PDF >5 MiB |
| `files/generate_mock_documents.py` | Regenerate all fixtures |
| `otp_and_ckyc.json` | Test OTP patterns and CKYC stub responses |
| `bank_accounts.json` | Fictional settlement accounts |

## Loading in tests

Reference an entity by file stem, e.g. `private_limited`, and resolve fields in step definitions from `features/razorpay_onboarding/mock_data/entities/<stem>.json`. Gherkin files live under `features/razorpay_onboarding/testcases/`.

Upload paths for automation: join `documents.json` → `files_directory` with `placeholder_files.<key>` (e.g. `moa` → `mock_acme_moa.pdf`). GST certificate key: `gst_certificate`.

`mock_oversize_20mb.pdf` is ~20 MiB for max-size negative tests; omit from VCS if needed and rerun the generator.

## PAN fourth character (India)

| Char | Entity types in this catalog |
|------|------------------------------|
| `C` | Private Limited, Public Limited, Section 8 Company |
| `F` | Partnership, LLP |
| `P` | Proprietorship (personal PAN) |
| `T` | Trust |
| `H` | HUF |
| `G` | Government |
| `J` | Judicial Person |
| `L` | Local Authority |

Society scenarios use an artificial juridical person–style PAN where the UI allows Society subtype.