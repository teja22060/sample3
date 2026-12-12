# Workspace Auth app — Gherkin catalog

Scenarios for the **Workspace Auth + AI Chat** portal (login, workspaces, RBAC, dashboard, Selenium-backed UI flows).

**Separate domain:** life insurance policy/claims Gherkin lives under [`../insurance/`](../insurance/).

| Folder | Scope |
|--------|--------|
| `auth/` | Register, login, logout |
| `workspace/` | Join code, shell / switcher |
| `workspaces/` | Create and join workspaces |
| `users/` | Members table, admin actions |
| `rbac/` | Navigation and profile by role |
| `dashboard/` | Stats overview |
| `chat/` | OpenAI and LangGraph chat engines |

Tags: `@smoke` `@regression` `@selenium` `@chat` (chat scenarios need `OPENAI_API_KEY` on the backend).

**Selenium (Java + Cucumber):** Gherkin stays here; glue code mirrors this tree under `tests/selenium-java/src/test/java/com/sample3/qa/steps/`:

| Gherkin | Java step classes |
|---------|-------------------|
| (all) | `common/` — background, session, navigation, browser |
| `auth/` | `auth/AuthSteps`, `auth/LogoutSteps` |
| `dashboard/` | `dashboard/DashboardSteps` |
| `rbac/` | `rbac/RbacSteps` |
| `users/` | `users/UsersSteps` |
| `workspace/` | `workspace/WorkspaceShellSteps`, `workspace/WorkspaceJoinCodeSteps` |
| `workspaces/` | `workspaces/WorkspacesCreateSteps`, `workspaces/WorkspacesJoinSteps` |
| `chat/` | `chat/ChatSteps` |

With `make dev` running:

```bash
make test-e2e-selenium        # all @selenium scenarios
make test-e2e-selenium-smoke  # @smoke only
make test-e2e-selenium-fast   # @smoke without @chat
```

Chrome runs **headed** by default (visible). For CI: `mvn test -Dheadless=true …`.