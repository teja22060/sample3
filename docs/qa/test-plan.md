# QA test plan — traceability

Seeded data: `admin@example.com` / `user@example.com` / `Test@1234`, workspace **Acme Inc**, join code **ACME2024** when available.

| TC ID | Feature file | Route | Newman folder | Playwright spec | Selenium |
|-------|--------------|-------|---------------|-----------------|----------|
| TC-AUTH-001–004 | auth/login.feature | /login | Auth | auth.login.spec.ts | @smoke |
| TC-AUTH-010–011 | auth/register.feature | /register | Auth | auth.register.spec.ts | @regression |
| TC-AUTH-020–021 | auth/logout.feature | — | Auth | auth.logout.spec.ts | @smoke |
| TC-DASH-001–002 | dashboard/stats.feature | /dashboard | Dashboard | dashboard.spec.ts | @smoke |
| TC-WS-001–002 | workspace/shell.feature | sidebar | Workspaces | workspace.shell.spec.ts | @regression |
| TC-WS-010–012 | workspace/join_code.feature | /workspace | Workspaces | workspace.join-code.spec.ts | @smoke |
| TC-USR-001–003 | users/members.feature | /users | Members | users.spec.ts | @smoke |
| TC-RBAC-001–002 | rbac/navigation.feature | nav | Members (403) | rbac.navigation.spec.ts | @smoke |
| TC-CHAT-001–002 | chat/openai.feature | /chat | Chat | chat.openai.spec.ts | @smoke @chat |
| TC-CHAT-010–011 | chat/langgraph.feature | /langgraph | Chat | chat.langgraph.spec.ts | @smoke @chat |
| TC-CHAT-020 | chat/conversation_admin.feature | /chat | Chat | chat.admin.spec.ts | @regression |

**Run:** `make test-qa` (Newman + Playwright smoke + Selenium @smoke). Chat cases require `OPENAI_API_KEY` in root `.env`.

Style: [gherkin-style-guide.md](gherkin-style-guide.md). Master plan: [../plans/portal_qa_automation.plan.md](../plans/portal_qa_automation.plan.md).