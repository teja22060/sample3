# Workspace Auth + AI Chat

A multi-tenant workspace app (FastAPI + Postgres + React) with a ChatGPT-style assistant. The assistant can search the web and look up the time through **MCP tools**, and the same chat runs on **two interchangeable engines**: the raw OpenAI SDK, and a LangChain/LangGraph agent. This lets you compare a hand-written tool-calling loop with the LangChain ecosystem on identical inputs.

- [What's inside](#whats-inside)
- [Architecture](#architecture)
- [Quick start](#quick-start)
- [Configuration](#configuration)
- [Auth, workspaces and roles](#auth-workspaces-and-roles)
- [API reference](#api-reference)
- [How the chat works](#how-the-chat-works)
- [GenAI concepts, explained](#genai-concepts-explained)
- [Other agent frameworks](#other-agent-frameworks-in-two-lines-each)
- [Known limitations and troubleshooting](#known-limitations-and-troubleshooting)
- [Further reading](#further-reading)

---

## What's inside

| Area | What you get |
|---|---|
| **Auth** | Register/login with email + password, JWT bearer tokens, bcrypt password hashing |
| **Multi-tenancy** | Users belong to many workspaces; every workspace-scoped request is checked against the caller's membership |
| **Workspaces** | Create a workspace, join with an 8-character join code, regenerate the code (admin) |
| **Roles (RBAC)** | `admin` and `member` per workspace. Admins manage members and the join code; members get the dashboard and chat |
| **Dashboard** | Per-workspace stats: member counts by role, your workspace count, recent members |
| **Chat** | Persistent, workspace-scoped conversations with streaming replies, markdown, and visible tool calls |
| **Two chat engines** | **OpenAI SDK** (hand-written loop) and **LangGraph** (LangChain `create_agent`), chosen per conversation |
| **MCP tools** | DuckDuckGo web search and a time/timezone server, both run over stdio via `uvx` |

Seeded on first start:

| | |
|---|---|
| Admin | `admin@example.com` / `Test@1234` (admin of **Acme Inc**) |
| Member | `user@example.com` / `Test@1234` (member of **Acme Inc**) |
| Demo join code | `ACME2024` (used if free, otherwise a random code is generated) |

---

## Architecture

```mermaid
flowchart LR
    UI["React SPA<br/>(Vite, Tailwind 4, shadcn/ui)"] -->|"REST + SSE<br/>Bearer JWT + X-Workspace-Id"| API["FastAPI"]
    API --> DB[("PostgreSQL 16<br/>SQLAlchemy + Alembic")]
    API --> OAI["OpenAI engine<br/>services/chat.py"]
    API --> LG["LangGraph engine<br/>services/chat_langgraph.py"]
    OAI -->|chat.completions, stream| LLM["OpenAI API"]
    LG -->|"ChatOpenAI via create_agent"| LLM
    OAI --> MCP1["MCP registry<br/>mcp_client.py"]
    LG --> MCP2["MCP registry<br/>lg_mcp.py<br/>(langchain-mcp-adapters)"]
    MCP1 -->|stdio| DDG1["uvx duckduckgo-mcp-server"]
    MCP1 -->|stdio| T1["uvx mcp-server-time"]
    MCP2 -->|stdio| DDG2["uvx duckduckgo-mcp-server"]
    MCP2 -->|stdio| T2["uvx mcp-server-time"]
```

Both engines share the database tables, the system prompt, the history window, and the SSE event format. They differ only in how they call the model and the tools, so the frontend renders both identically.

### Tech stack

| Layer | Technology |
|---|---|
| Backend | Python 3.13, FastAPI, Uvicorn, SQLAlchemy 2 (connection pooling), Alembic, python-jose (JWT), passlib/bcrypt |
| AI | OpenAI Python SDK, LangChain 1.x, LangGraph 1.x, `langchain-openai`, `langchain-mcp-adapters`, MCP Python SDK 1.x |
| Frontend | React 19, TypeScript, Vite, Tailwind CSS v4, shadcn/ui (Radix) with the tweakcn Catppuccin theme, React Router 7, react-markdown |
| Database | PostgreSQL 16 in Docker, on the `workspace_net` network |

### Project layout

```
.
├── Makefile                  # make dev / setup / infra / migrate / ...
├── docker-compose.yml        # Postgres on network workspace_net
├── .env.example              # copy to .env
├── backend/
│   ├── requirements.txt
│   ├── alembic/versions/     # 001 schema, 002 chat, 003 conversation engine
│   └── app/
│       ├── main.py           # app, CORS, lifespan (seed + start MCP registries)
│       ├── config.py         # settings from .env
│       ├── models.py, schemas.py, deps.py, security.py, seed.py
│       ├── routers/          # auth, workspaces, members, dashboard, chat
│       ├── mcp_client.py     # MCP tools for the OpenAI engine
│       ├── lg_mcp.py         # MCP tools for the LangGraph engine
│       └── services/
│           ├── chat.py            # OpenAI SDK engine
│           └── chat_langgraph.py  # LangChain / LangGraph engine
├── frontend/src/
│   ├── pages/                # Login, Register, Dashboard, Users, Workspace, Chat
│   ├── components/           # AppLayout, route guards, ui/ (shadcn)
│   ├── context/AuthContext.tsx
│   └── lib/api.ts            # REST client + SSE stream reader
└── docs/
    ├── GENAI_FRAMEWORKS_GUIDE.md        # in-depth GenAI/RAG/MCP/LangChain guide
    └── plans/workspace_auth_app.plan.md # original build plan
```

---

## Quick start

**Prerequisites:** Docker, Python 3.13, Node.js, and [`uv`](https://docs.astral.sh/uv/) (provides `uvx`, which launches the MCP servers).

```bash
cp .env.example .env        # then set OPENAI_API_KEY and change JWT_SECRET
make dev
```

On Windows, the repo includes `make.cmd` (wired to `dev.ps1`). In Cursor/VS Code, open a **new** integrated terminal so `PATH` includes the project folder, then `make dev` works like on macOS/Linux. Outside the editor, use `.\make.cmd dev` or `powershell -ExecutionPolicy Bypass -File .\dev.ps1`.

`make dev` (or `.\dev.ps1`) creates the Python venv (first run), installs npm packages, starts Postgres, runs Alembic migrations, then runs the API and the UI together. Press Ctrl+C to stop both. Stop Postgres with `make stop` or `.\dev.ps1 -Target stop`.

| Service | URL |
|---|---|
| UI | http://localhost:5173 |
| API | http://localhost:8000 (interactive docs at `/docs`) |
| Postgres | `localhost:5433` (host; override with `POSTGRES_PORT`), user `workspace`, password `workspace`, db `workspace_auth` |

| Make target | What it does |
|---|---|
| `make dev` | Postgres + migrations + backend + frontend in one terminal |
| `make setup` | Create venv and install Python and npm dependencies |
| `make infra` / `make stop` | Start / stop Postgres |
| `make migrate` | Run `alembic upgrade head` |
| `make backend` / `make frontend` | Run one side only |
| `make logs` | Tail Postgres logs |

> `make setup` only installs Python packages when the venv does not exist. After pulling changes to `backend/requirements.txt`, run `backend/.venv/bin/pip install -r backend/requirements.txt`.

The MCP servers start in the background, and the first launch downloads them through `uvx`, so the first chat after startup can take a little longer.

---

## Configuration

All settings live in the root `.env` (see `.env.example`).

| Variable | Default | Purpose |
|---|---|---|
| `DATABASE_URL` | local Postgres | SQLAlchemy connection string |
| `DB_POOL_SIZE`, `DB_MAX_OVERFLOW` | `5`, `10` | Connection pool size |
| `JWT_SECRET` | placeholder | **Change this.** Signs access tokens |
| `JWT_EXPIRE_MINUTES` | `1440` | Token lifetime |
| `CORS_ORIGINS` | `localhost:5173`, `127.0.0.1:5173` | Allowed browser origins |
| `VITE_API_URL` | `http://localhost:8000` | API base URL used by the frontend |
| `OPENAI_API_KEY` | empty | Required for chat. Never commit it (`.env` is git-ignored) |
| `OPENAI_MODEL` | `gpt-4o-mini` | Model used by both engines |
| `MCP_ENABLED` | `true` | Set to `false` to run chat without tools |
| `CHAT_MAX_TOOL_ROUNDS` | `5` | Max tool-calling rounds per reply |
| `CHAT_HISTORY_LIMIT` | `60` | Number of stored messages replayed to the model |

---

## Auth, workspaces and roles

1. `POST /api/auth/login` returns a JWT. Send it as `Authorization: Bearer <token>`.
2. Workspace-scoped endpoints also need `X-Workspace-Id: <workspace uuid>`. The server checks that the caller is a member of that workspace, so one tenant can never read another's data.
3. The frontend stores the token and the active workspace in `localStorage` and logs you out on any `401`.

| Capability | Member | Admin |
|---|:-:|:-:|
| Dashboard, chat, view current workspace | yes | yes |
| See the workspace join code | no (masked as `***`) | yes |
| List, re-role, or remove members (Users page) | no | yes |
| Regenerate the join code (Workspace page) | no | yes |
| Rename or delete a conversation | only their own | any |

Safety rules: the last admin of a workspace cannot be demoted or removed, and you cannot remove yourself from a workspace. Anyone who creates a workspace (including at registration) becomes its admin.

---

## API reference

Interactive docs are at http://localhost:8000/docs.

| Group | Endpoints |
|---|---|
| Auth (`/api/auth`) | `POST /register`, `POST /login`, `GET /me` |
| Workspaces (`/api/workspaces`) | `GET /`, `POST /`, `POST /join`, `GET /current`, `POST /current/regenerate-join-code` (admin) |
| Members (`/api/members`, admin) | `GET /`, `PUT /{member_id}` (change role), `DELETE /{member_id}` |
| Dashboard (`/api/dashboard`) | `GET /stats` |
| Chat (`/api/chat`) | `GET/POST /conversations` (`?engine=openai\|langgraph`), `GET/PATCH/DELETE /conversations/{id}`, `POST /conversations/{id}/messages` (SSE), `GET /tools?engine=...` |

Chat endpoints also require `X-Workspace-Id`. Create a conversation with `{"engine": "openai"}` or `{"engine": "langgraph"}`; sending a message routes to the engine stored on the conversation.

---

## How the chat works

### One request, step by step

1. The UI posts the user message to `POST /api/chat/conversations/{id}/messages`.
2. The server saves the user message, then streams **Server-Sent Events** back.
3. The engine builds the prompt from the system prompt plus the last `CHAT_HISTORY_LIMIT` stored messages (never starting in the middle of a tool exchange).
4. The model streams tokens. If it asks for a tool, the engine runs it through MCP, saves the result, and calls the model again. This repeats up to `CHAT_MAX_TOOL_ROUNDS` times.
5. The final answer is saved to Postgres, and a `done` event closes the stream.

SSE event types: `start` (title), `token`, `tool_call`, `tool_result`, `done`, `error`. Tool calls and results are stored as `assistant` rows with `tool_calls` (JSONB) and `tool` rows, so history replays exactly.

### The two engines

| | **OpenAI SDK** (`services/chat.py`) | **LangGraph** (`services/chat_langgraph.py`) |
|---|---|---|
| Loop | Hand-written: stream, collect tool calls, run tools, repeat | `create_agent` builds a LangGraph graph (a `model` node and a `tools` node) |
| Model call | `AsyncOpenAI.chat.completions.create(stream=True)` | `ChatOpenAI` driven by `agent.astream(...)` |
| MCP tools | `mcp_client.py` converts MCP tools to OpenAI function schemas | `lg_mcp.py` loads them as LangChain tools with `langchain-mcp-adapters` |
| Loop limit | Disables tools on the last round | LangGraph `recursion_limit`, raising `GraphRecursionError` |
| State | Rebuilt from the DB every turn | Rebuilt from the DB every turn (no checkpointer) |
| Pick it when | You want full control and few dependencies | You want the LangChain/LangGraph ecosystem (graphs, checkpointing, LangSmith) |

In the UI, use the **Chat · OpenAI** and **Chat · LangGraph** sidebar items, or the toggle at the top of the chat sidebar. Each engine has its own conversation list.

### MCP tools available

| Server | Command | Tools |
|---|---|---|
| DuckDuckGo | `uvx --from duckduckgo-mcp-server[browser] duckduckgo-mcp-server --search-backend curl` | `ddg__search`, `ddg__fetch_content`, `ddg__expand_link` |
| Time | `uvx mcp-server-time` | `time__get_current_time`, `time__convert_time`, `time__get_time_ago` |

Tool names are prefixed with the server key (`ddg__`, `time__`) so one system prompt works for both engines. The `[browser]` extra and `--search-backend curl` make DuckDuckGo see a Chrome TLS fingerprint. Without them DuckDuckGo blocks the default client and returns no results.

---

## GenAI concepts, explained

This section is the short version. For code examples and deeper detail, read [`docs/GENAI_FRAMEWORKS_GUIDE.md`](docs/GENAI_FRAMEWORKS_GUIDE.md).

### 1. The GenAI (LLM) API

A **large language model** (LLM) predicts the next piece of text (a *token*) given the text so far. A **GenAI API** is a hosted endpoint for that, such as OpenAI's Chat Completions or Responses API. You send a list of messages and get a reply, optionally streamed token by token.

Key ideas:

- **Messages and roles:** `system` (rules and persona), `user`, `assistant`, and `tool` (tool results).
- **Stateless:** the model remembers nothing between calls. Multi-turn chat works because *your app* resends the history each time. This project stores it in Postgres for that reason.
- **Context window:** a hard limit on how many tokens (input + output) fit in one call. That is why `CHAT_HISTORY_LIMIT` exists.
- **Sampling:** `temperature` and similar settings trade determinism for variety.
- **Streaming:** the API pushes tokens as they are generated, and this app forwards them to the browser over SSE.
- **Limits of a bare model:** knowledge stops at its training cutoff, it does not know your private data, it cannot take actions, and it can state wrong things confidently (hallucination). The next four concepts are the standard fixes.

### 2. RAG (Retrieval-Augmented Generation)

RAG fixes **missing knowledge**. Instead of hoping the model knows your documents, you *retrieve* the relevant passages at question time and paste them into the prompt.

```
Index (once):   documents -> split into chunks -> embed each chunk -> store in a vector database
Query (each Q): question -> embed -> find nearest chunks -> put them in the prompt -> model answers from them
```

- **Embeddings** turn text into vectors so that similar *meaning* means nearby vectors. This is semantic search, as opposed to keyword search.
- **Vector database** (pgvector, Pinecone, Chroma, ...) stores vectors and finds nearest neighbours fast.
- **Chunking** (how you split documents) is usually the biggest quality lever.
- The model answers *from the retrieved text*, so you can cite sources and update knowledge without retraining.

> **This project does not implement RAG** (no vector store or document ingestion). Web search through MCP gives it fresh knowledge instead. A natural next step is adding a pgvector table per workspace and exposing retrieval as another tool.

### 3. Tool use (function calling)

Tool use fixes **no ability to act**. You describe functions (name, purpose, JSON parameters) to the model. When useful, the model replies with a *request* to call one, such as `time__get_current_time({"timezone": "Asia/Tokyo"})`. **Your code runs it** and sends the result back, and the model writes the final answer.

```
user -> model -> "call tool X(args)" -> your code runs X -> result -> model -> final answer
```

The model never executes anything itself. It only chooses which tool and with what arguments. Both chat engines here implement exactly this loop.

### 4. MCP (Model Context Protocol)

Function calling has no standard: every app wires up its own tools in its own format. **MCP is an open protocol** that standardizes how an AI app discovers and calls tools (and also *resources* and *prompts*) on a separate **MCP server**.

- **MCP server:** a small program that exposes tools. Here, DuckDuckGo search and a time server.
- **MCP client:** the app side that connects, lists the server's tools, and forwards calls. Here, `mcp_client.py` and `lg_mcp.py`.
- **Transport:** stdio (the server is a child process, as here) or HTTP for remote servers.

Why it matters: write or install a tool server once and use it from any MCP-capable app (Cursor, Claude, this app) without rewriting glue code.

| | Function calling | MCP |
|---|---|---|
| What it is | A model API feature | A protocol between apps and tool servers |
| Who defines tools | Your app, per provider format | The server, in a standard format |
| Reuse | Tied to your codebase | Any compatible client can use the server |
| Relationship | **They work together:** the client turns MCP tools into function-calling schemas and runs the calls through MCP |

### 5. Agents

An **agent** is a program where the LLM **decides what to do next in a loop**: think, pick a tool, observe the result, repeat until the goal is met. The loop is dynamic: the model chooses how many steps to take and which tools to use.

Both chat engines here are small agents: the loop ends when the model answers without requesting a tool, or when `CHAT_MAX_TOOL_ROUNDS` is hit.

### How they differ

| Concept | Solves | Who decides the steps? | Example |
|---|---|---|---|
| **Plain LLM call** | Language tasks | Nobody (one shot) | "Summarize this paragraph" |
| **RAG** | Missing or private knowledge | **You** (fixed: retrieve, then answer) | Q&A over company PDFs |
| **Tool use** | Taking actions, live data | The model picks a tool, **you** execute it | "What time is it in Tokyo?" |
| **MCP** | Reusing tools across apps | n/a (it is the plumbing) | One DuckDuckGo server, many clients |
| **Workflow** | Reliable multi-step processes | **Code** defines the path (the LLM fills steps) | Extract, validate, then summarize |
| **Agent** | Open-ended tasks | **The LLM** chooses steps in a loop | Research a topic using several searches |

How they combine: RAG and web search are *tools*, MCP is how tools are *delivered*, and an agent is the *loop* that uses them. In practice you pick the least autonomy that works: a workflow when the steps are known (cheaper, predictable), an agent when they are not.

Frameworks sit on top: **LangChain** gives building blocks (models, tools, retrievers), **LangGraph** gives stateful graphs and loops with checkpointing, and **LangSmith** adds tracing and evaluation. See the guide for details.

---

## Other agent frameworks, in two lines each

- **CrewAI:** a Python framework for teams of role-playing agents ("crews") that split a task, such as researcher and writer, plus event-driven "flows" for explicit control. Good for quickly prototyping multi-agent pipelines with minimal code.
- **Microsoft AutoGen:** a multi-agent framework built around conversational agents that message each other, with a high-level AgentChat API on an event-driven Core. **It is now archived**: Microsoft points new projects to **Microsoft Agent Framework**, its production-ready successor with multi-agent orchestration, MCP and A2A support.
- **Google Vertex AI (now Gemini Enterprise Agent Platform):** Google Cloud's managed platform for models and agents, with the open-source **Agent Development Kit (ADK)** for building agents and **Agent Engine** to deploy and scale them. Choose it when you want Gemini models and managed hosting, identity, and governance on Google Cloud.

Also worth knowing: **OpenAI Agents SDK** (lightweight agents, handoffs, and guardrails on OpenAI models) and **LlamaIndex** (strongest on data ingestion and RAG).

---

## Known limitations and troubleshooting

- **Web search returns "No results".** DuckDuckGo throttles bursts of searches (several within a few seconds), whichever engine sends them. Wait a bit and retry. The `[browser]` / `curl` setup above is already applied.
- **`mcp` is pinned to 1.x.** `langchain-mcp-adapters` requires `mcp<2`, so `requirements.txt` pins `mcp==1.30.0`, and `mcp_client.py` handles both major versions' field names.
- **FastAPI is pinned to 0.165.** Older FastAPI breaks on the Starlette 1.x that the AI packages install (`Router.__init__() got an unexpected keyword argument 'on_startup'`).
- **Chat returns 503.** `OPENAI_API_KEY` is not set in `.env`.
- **Tools list is empty at first.** The MCP servers start in the background; the first request waits up to 90 seconds for them. Check `GET /api/chat/tools?engine=openai`.
- **CORS error in the browser.** Add your origin to `CORS_ORIGINS` and restart the API.
- **No RAG layer yet.**

---

## QA automation

End-to-end tests use one Gherkin source (`tests/bdd/features/`), Newman for the API, and both Playwright and Selenium+TestNG+Cucumber for the UI. See [`docs/qa/test-plan.md`](docs/qa/test-plan.md) and the full design in [`docs/plans/full_qa_automation.plan.md`](docs/plans/full_qa_automation.plan.md).

**Prerequisites:** App running (`.\make.cmd dev` or `make dev`), Node.js for Playwright, JDK 11+ for Selenium. Newman runs via `npx`. If Maven is not installed, `run-qa-suite.ps1` downloads portable Maven into `.tools/` (gitignored).

```powershell
# One command: start stack + full headless smoke QA (same as CI), then stop API/UI
.\make.cmd dev-qa

# Smoke suite (default): Newman + Playwright + Selenium, skips @requires-openai
# (requires .\make.cmd dev in another terminal)
.\make.cmd test-qa
# Fuller UI/API Gherkin (no @api-only): 
.\make.cmd test-qa regression
# Report: tests/reports/consolidated/index.html
```

Individual layers:

```powershell
npx newman run postman/workspace-auth.postman_collection.json -e postman/local.postman_environment.json
cd tests/playwright && npm install && npm run test:smoke
cd tests/selenium-java && mvn test
```

Selenium uses the same Gherkin files as Playwright (`tests/bdd/features/`). Optional: install [Maven](https://maven.apache.org/) globally instead of using the automatic `.tools/` bootstrap.

**Why you do not see a browser window:** UI tests drive Chrome in **headless** mode by default (faster, CI-friendly). They still open `http://localhost:5173` inside that invisible browser. To watch the app while tests run:

```powershell
# Terminal 1 — API + UI + Postgres (leave running)
.\make.cmd dev

# Terminal 2 — visible Chrome
$env:HEADED = "1"
.\make.cmd test-qa
```

**Why tests fail with "UI not reachable":** `test-qa` does **not** start the app. Newman/Playwright/Selenium only check that `http://localhost:8000` and `http://localhost:5173` respond. Start `.\make.cmd dev` first.

**Screenshots:** On failure, PNGs are saved under `tests/reports/raw/playwright/screenshots/` and `tests/reports/raw/selenium/screenshots/`. Set `$env:SCREENSHOT_ALWAYS = "1"` to capture after every scenario (useful with `HEADED=1`).

---

## Further reading

- [`docs/GENAI_FRAMEWORKS_GUIDE.md`](docs/GENAI_FRAMEWORKS_GUIDE.md): models, prompts, embeddings, vector databases, RAG, tools, MCP, LangChain, LangGraph, LangSmith, with runnable examples.
- [`docs/plans/workspace_auth_app.plan.md`](docs/plans/workspace_auth_app.plan.md): the original build plan for the auth app.
