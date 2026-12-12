# Portal QA test plan (traceability)

Gherkin for this app lives under `features/workspace_auth/` (insurance domain: `features/insurance/`).

**Seeded data:** `admin@example.com` / `user@example.com` / `Test@1234`, workspace **Acme Inc**, join code **ACME2024** when available.

| ID | Feature file | Route | Admin | Member |
|----|--------------|-------|-------|--------|
| TC-AUTH-001..007 | workspace_auth/auth/login.feature | /login | ✓ | ✓ |
| TC-AUTH-010..014 | workspace_auth/auth/register.feature | /register | — | — |
| TC-AUTH-020..023 | workspace_auth/auth/logout.feature | global | ✓ | ✓ |
| TC-DASH-001..004 | workspace_auth/dashboard/stats.feature | /dashboard | ✓ | ✓ |
| TC-WS-001..004 | workspace_auth/workspace/shell.feature | sidebar | ✓ | ✓ |
| TC-WS-100..103 | workspace_auth/workspaces/create.feature | sidebar | ✓ | ✓ |
| TC-WS-110..114 | workspace_auth/workspaces/join.feature | sidebar | ✓ | ✓ |
| TC-WS-010..013 | workspace_auth/workspace/join_code.feature | /workspace | ✓ | redirect |
| TC-USR-001..005 | workspace_auth/users/members.feature | /users | ✓ | redirect |
| TC-RBAC-001..004 | workspace_auth/rbac/navigation.feature | nav | ✓ | ✓ |
| TC-RBAC-010..011 | workspace_auth/rbac/profile.feature | header | ✓ | ✓ |
| TC-CHAT-* | workspace_auth/chat/*.feature | /chat, /langgraph | ✓ | ✓ |

**Tags:** `@smoke` default CI; `@regression` extended; `@chat` needs `OPENAI_API_KEY` on backend; `@selenium` for Cucumber UI.