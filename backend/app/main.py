from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.config import get_settings
from app.database import SessionLocal
from app.lg_mcp import LangGraphToolRegistry
from app.mcp_client import MCPToolRegistry
from app.routers import auth, chat, dashboard, members, workspaces
from app.seed import seed_default_data

settings = get_settings()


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


app = FastAPI(title="Workspace Auth API", version="1.0.0", lifespan=lifespan)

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


@app.get("/api/health")
def health():
    """Liveness probe; `openai_configured` reflects backend .env (restart uvicorn after changing .env)."""
    return {"status": "ok", "openai_configured": bool(settings.openai_api_key)}
