from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.openapi.utils import get_openapi

from app.config import get_settings
from app.database import SessionLocal
from app.lg_mcp import LangGraphToolRegistry
from app.mcp_client import MCPToolRegistry
from app.routers import auth, chat, dashboard, members, workspaces
from app.seed import seed_default_data

settings = get_settings()

OPENAPI_DESCRIPTION = """
Workspace authentication, multi-tenant workspaces, members, dashboard, and AI chat.

### Swagger UI quick start

1. **POST /api/auth/login** with body `{"email":"admin@example.com","password":"Test@1234"}` (seeded).
2. Click **Authorize**, enter `Bearer <access_token>` (paste the token after `Bearer `).
3. **GET /api/auth/me** and copy a `workspace_id` from `memberships`.
4. On workspace-scoped routes, set header **X-Workspace-Id** to that UUID when prompted.

### Seeded accounts

| Email | Password | Role in Acme Inc |
|-------|----------|------------------|
| `admin@example.com` | `Test@1234` | admin |
| `user@example.com` | `Test@1234` | member |

Static spec and HTML: `docs/api/` in the repo (`make openapi`).
"""


@asynccontextmanager
async def lifespan(app: FastAPI):
    db = SessionLocal()
    try:
        seed_default_data(db)
    finally:
        db.close()

    registry: MCPToolRegistry | None = None
    lg_registry: LangGraphToolRegistry | None = None
    if settings.mcp_enabled:
        registry = MCPToolRegistry()
        registry.start()
        lg_registry = LangGraphToolRegistry()
        lg_registry.start()
    app.state.mcp = registry
    app.state.mcp_lg = lg_registry
    try:
        yield
    finally:
        if registry is not None:
            await registry.stop()
        if lg_registry is not None:
            await lg_registry.stop()


app = FastAPI(
    title="Workspace Auth API",
    version="1.0.0",
    description=OPENAPI_DESCRIPTION,
    lifespan=lifespan,
    openapi_tags=[
        {"name": "auth", "description": "Register, login, JWT session"},
        {"name": "workspaces", "description": "Create, join, and switch workspace context"},
        {"name": "members", "description": "Member list and roles (admin)"},
        {"name": "dashboard", "description": "Workspace dashboard stats"},
        {"name": "chat", "description": "Conversations and streaming messages (OpenAI / LangGraph)"},
        {"name": "health", "description": "Liveness and config checks"},
    ],
)


def custom_openapi():
    if app.openapi_schema:
        return app.openapi_schema
    schema = get_openapi(
        title=app.title,
        version=app.version,
        description=app.description,
        routes=app.routes,
    )
    schema["servers"] = [
        {"url": "http://localhost:8000", "description": "Local API (`make dev`)"},
        {"url": "http://127.0.0.1:8000", "description": "Local API (127.0.0.1)"},
    ]
    bearer = schema.get("components", {}).get("securitySchemes", {}).get("HTTPBearer")
    if bearer is not None:
        bearer["bearerFormat"] = "JWT"
        bearer["description"] = "JWT from `/api/auth/login` or `/api/auth/register`"

    components = schema.get("components", {}).get("schemas", {})
    example_workspace_id = "00000000-0000-4000-8000-000000000001"

    for path_item in schema.get("paths", {}).values():
        for op in path_item.values():
            if not isinstance(op, dict):
                continue
            json_body = op.get("requestBody", {}).get("content", {}).get("application/json")
            if isinstance(json_body, dict):
                ref = json_body.get("schema", {}).get("$ref", "")
                if ref.startswith("#/components/schemas/"):
                    name = ref.rsplit("/", 1)[-1]
                    model = components.get(name, {})
                    sample = model.get("example")
                    if sample is None and model.get("examples"):
                        sample = model["examples"][0]
                    if sample is not None:
                        json_body["example"] = sample
            for param in op.get("parameters", []):
                if param.get("name") == "X-Workspace-Id":
                    param.setdefault(
                        "description",
                        "Active workspace UUID from `GET /api/auth/me` → `memberships[].workspace_id`.",
                    )
                    param["example"] = example_workspace_id

    # Swagger UI renders request/response examples more reliably on OpenAPI 3.0.x.
    schema["openapi"] = "3.0.3"
    app.openapi_schema = schema
    return app.openapi_schema


app.openapi = custom_openapi  # type: ignore[method-assign]

app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.cors_origin_list,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(auth.router)
app.include_router(workspaces.router)
app.include_router(members.router)
app.include_router(dashboard.router)
app.include_router(chat.router)


@app.get("/api/health", tags=["health"])
def health():
    return {"status": "ok", "openai_configured": bool(settings.openai_api_key)}
