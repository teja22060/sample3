---
name: Workspace Auth App
overview: Greenfield Vite + React (shadcn/Tailwind 4, Catppuccin) SPA and FastAPI backend with Postgres in Docker, JWT auth, workspace-scoped roles, join codes, seeded users, and a screenshot-style sidebar dashboard.
todos:
  - id: infra-docker-env
    content: Add docker-compose Postgres + .env.example/.env + root layout
    status: completed
  - id: backend-core
    content: Scaffold FastAPI, SQLAlchemy pool, models, Alembic migrations, seed users/workspace
    status: completed
  - id: backend-auth-api
    content: JWT auth register/login/me + workspace/member/dashboard CRUD with RBAC
    status: completed
  - id: frontend-scaffold
    content: Vite React + Tailwind 4 + shadcn Catppuccin theme + router shell
    status: completed
  - id: frontend-auth-pages
    content: Login/register, JWT storage, workspace switcher, role-gated nav
    status: completed
  - id: frontend-app-pages
    content: Dashboard stats, Users page, workspace members/roles/join-code UI + logout
    status: completed
isProject: false
---

# Workspace Auth App (Vite + FastAPI + Postgres)

## Recommended approach (locked)

**Local folders + Postgres-only Docker** — `frontend/` (Vite SPA), `backend/` (FastAPI + Alembic), root `docker-compose.yml` for Postgres on a named Docker network. Frontend/backend run on the host against that DB. JWT Bearer tokens in `localStorage`. Workspace-scoped `admin` / `member` roles drive nav and APIs.

Rejected alternatives: full-stack Docker Compose (heavier local DX); Next.js (user chose Vite).

```mermaid
flowchart LR
  Browser[Vite_React_SPA]
  API[FastAPI]
  DB[(Postgres_Docker)]
  Browser -->|"JWT Bearer"| API
  API -->|"SQLAlchemy_pool"| DB
```

## Repo layout

```
sample3/
  docker-compose.yml          # postgres service + network
  .env.example / .env         # shared or backend-focused secrets
  frontend/                   # Vite + React + Tailwind 4 + shadcn (Catppuccin)
  backend/                    # FastAPI, venv, requirements.txt, alembic/
  resume/                     # unchanged
```

## Data model (Alembic-managed)

- **users** — id, email (unique), hashed_password, full_name, created_at
- **workspaces** — id, name, join_code (alphanumeric, unique), created_by_user_id, created_at
- **workspace_members** — workspace_id, user_id, role (`admin` | `member`), unique(workspace_id, user_id)

Seed on migration/startup (idempotent):
- `admin@example.com` / `Test@1234` — owns a default workspace “Acme Inc”, role `admin`
- `user@example.com` / `Test@1234` — member of that workspace, role `member`

Password hashing: `passlib[bcrypt]` (or bcrypt). JWT: `python-jose` / PyJWT with `SECRET_KEY` from `.env`.

## Auth & permissions

- `POST /api/auth/register` — create user + default workspace (random alphanumeric join code); creator is workspace `admin`
- `POST /api/auth/login` — returns access JWT (sub=user id, email)
- `GET /api/auth/me` — current user + memberships
- Protect routes with Bearer JWT; **401** missing/invalid token; **403** wrong workspace role; **404/422** as usual; **5xx** unexpected

Workspace role rules:
- **admin**: Dashboard, Users, Workspace settings (invite/join-code, list members, promote/demote role)
- **member**: Dashboard only (Users/settings APIs return 403)

Active workspace: client stores `active_workspace_id`; APIs that are workspace-scoped take it via header `X-Workspace-Id` or query/path — plan uses **`X-Workspace-Id`** + membership check.

## Backend API (CRUD surface)

| Area | Endpoints |
|------|-----------|
| Auth | register, login, me |
| Workspaces | list mine, create, join by code, get current, regenerate join code (admin) |
| Members | list (admin), update role (admin), remove (admin) |
| Dashboard | stats for active workspace (member counts, admin/member splits, recent joins) |
| Users page | workspace member list (admin only) |

SQLAlchemy engine: connection pool (`pool_size` / `max_overflow` from env). Alembic migrations create all tables; seed script or migration step inserts the two users + default workspace.

## Frontend (screenshot-aligned shell)

- **Stack**: Vite, React, React Router, Tailwind 4, shadcn via `npx shadcn@latest`, theme `npx shadcn@latest add https://tweakcn.com/r/themes/catppuccin.json`
- **Pages**: Login, Register, App shell after auth
- **Shell**: Left sidebar (workspace switcher like “Acme Inc”, nav links, user footer), top bar with profile avatar → dropdown **Logout**
- **Nav**: Dashboard always; Users only if workspace role is `admin`; Workspace/Members manage screen for admins (join code, invite-by-code copy, role changes)
- **Dashboard**: non-empty stats cards (total members, admins, members, workspaces user belongs to) + simple chart/table from API data
- **JWT**: store token; axios/fetch interceptor; redirect to login on 401

## Config

`.env.example` documents: `POSTGRES_*`, `DATABASE_URL`, `JWT_SECRET`, `JWT_EXPIRE_MINUTES`, `CORS_ORIGINS`, `VITE_API_URL`. Real `.env` for local values (not committed).

## Out of scope (MVP)

Email sending for invites (share join code in UI instead), refresh tokens, Google OAuth, frontend/backend Docker images, resume folder changes.
