# Gherkin catalog

Source: `tests/bdd/features/`

## Tags

| Tag | Meaning |
|-----|---------|
| `@smoke` | Thin happy path; run on every QA invocation |
| `@regression` | Full portal coverage |
| `@admin` | Requires workspace admin |
| `@member` | Runs as seeded member |
| `@chat` | Chat UI flows |
| `@requires-openai` | Skipped unless `OPENAI_API_KEY` is set |

## Features

| File | Scenarios |
|------|-----------|
| `auth/login.feature` | Valid admin/member login, invalid password |
| `auth/register.feature` | New account, duplicate email |
| `auth/session.feature` | Logout returns to login |
| `shell/navigation.feature` | Sidebar links by role |
| `shell/workspace-switcher.feature` | Create / join workspace |
| `dashboard/dashboard.feature` | Stats visible |
| `rbac/member-denied-admin-pages.feature` | Member blocked from admin routes |
| `users/member-management.feature` | Admin sees members table |
| `workspace/join-code.feature` | Admin join code UI |
| `chat/openai-conversations.feature` | OpenAI chat CRUD |
| `chat/langgraph-conversations.feature` | LangGraph chat CRUD |
| `chat/rbac-conversations.feature` | Conversation lifecycle |

## Step definition locations

| Runner | Path |
|--------|------|
| Playwright | `tests/playwright/steps/` |
| Selenium | `tests/selenium-java/src/test/java/com/workspaceauth/steps/` |

Keep step text identical between runners; prefer `data-testid` selectors documented in each page object.