# OrangeHRM OS demo — Gherkin catalog

Executable specifications for the **public OrangeHRM demo** (`https://opensource-demo.orangehrmlive.com`).

| Folder | Scope |
|--------|--------|
| `auth/` | Login and session |
| `dashboard/` | Post-login dashboard widgets |
| `navigation/` | Sidebar and admin sub-navigation |
| `admin/` | Admin → User Management (search, list, add, edit) |
| `profile/` | Header user menu |

**Demo credentials** (shown on the login page in a hint box):

| Field | Value |
|--------|--------|
| Username | `Admin` |
| Password | `admin123` |

Tags:

- `@orangehrm` — all scenarios in this tree
- `@smoke` — short critical paths
- `@regression` — broader coverage
- `@selenium` — intended for UI automation (step definitions not in `tests/selenium-java` yet)
- `@mutating` — creates or changes data on the **shared** demo; run sparingly or use unique usernames

**Automation note:** Point WebDriver `baseUrl` at the demo host and implement glue under a dedicated package (e.g. `com.sample3.qa.steps.orangehrm.*`). Prefer read-only scenarios in CI; tag `@mutating` scenarios for manual or isolated runs.