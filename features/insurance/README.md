# Insurance domain — Gherkin catalog

Life insurance **policy + claims** scenarios (India market context). **Abbreviations:** see **[GLOSSARY.md](./GLOSSARY.md)** — each feature file also spells out terms used in that file.

**Not wired** to the workspace-auth app (`features/workspace_auth/`); use for manual QA, future automation, or a separate claims system.

| Folder | Scope |
|--------|--------|
| `policy/` | Issuance, insured roles, rider attachment rules |
| `claims/` | FNOL → adjudication → payout / repudiation |
| `rbac/` | Claims ops roles |

Tags: `@insurance` `@policy` `@claims` `@rider` `@negative` `@regression` `@smoke`