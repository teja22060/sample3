# Gherkin style guide (Workspace Auth portal)

## Purpose

Feature files under [`features/`](../../features/) are **manual test cases** and **automation specs**. Anyone should execute a scenario by reading steps and expected `Then` lines.

## Test case IDs

- Format: `TC-{AREA}-{NNN}` (e.g. `TC-AUTH-001`)
- Tag every scenario: `@TC-AUTH-001`
- Comment block above scenario: objective, priority (P0–P2), type (Positive / Negative)

## Structure

1. **Feature** — title + multi-line description (screen route, rules)
2. **Background** — shared preconditions (seeded DB, app up)
3. **Scenario** — one behavior; multiple explicit **Then** outcomes
4. **Scenario Outline** — data-driven variants with **Examples**

Use **Rule:** to group scenarios on one screen section when a file covers multiple rules.

## Tags

| Tag | Use |
|-----|-----|
| `@smoke` | Default CI / `make test-qa` |
| `@regression` | Full suite |
| `@admin` / `@member` | Role focus |
| `@chat` | Needs `OPENAI_API_KEY` (+ MCP for tool cases) |
| `@selenium` | Java UI runner (usually all UI scenarios) |
| `@api` | Documented in Gherkin; implemented in Newman only |
| `@manual-only` | Not automated yet |

## Step wording

- **Given** — state (logged in, on page, seeded data)
- **When** — single user action
- **Then** — observable expected result (URL, text, visibility, storage key)

Do not embed implementation details (selectors, SQL) in features.

## Automation mapping

| Layer | Consumes |
|-------|----------|
| Newman | `@api` scenarios + README API matrix |
| Playwright | `frontend/tests/e2e/*` mirrors `@smoke` scenarios |
| Selenium | `tests/selenium-java` step defs for `features/` |

Traceability: [`test-plan.md`](test-plan.md).