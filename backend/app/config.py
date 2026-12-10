import logging
import shutil
from functools import lru_cache
from pathlib import Path
from typing import Self

from pydantic import model_validator
from pydantic_settings import BaseSettings, SettingsConfigDict

logger = logging.getLogger(__name__)

ROOT_DIR = Path(__file__).resolve().parents[2]


class Settings(BaseSettings):
    model_config = SettingsConfigDict(
        env_file=(ROOT_DIR / ".env", Path(__file__).resolve().parents[1] / ".env"),
        env_file_encoding="utf-8",
        extra="ignore",
    )

    database_url: str = "postgresql+psycopg2://workspace:workspace@localhost:5433/workspace_auth"
    db_pool_size: int = 5
    db_max_overflow: int = 10
    jwt_secret: str = "change-me"
    jwt_expire_minutes: int = 1440
    jwt_algorithm: str = "HS256"
    cors_origins: str = "http://localhost:5173"
    openai_api_key: str = ""
    openai_model: str = "gpt-4o-mini"
    chat_max_tool_rounds: int = 5
    chat_history_limit: int = 60
    mcp_enabled: bool = True

    @model_validator(mode="after")
    def _disable_mcp_without_uvx(self) -> Self:
        if self.mcp_enabled and shutil.which("uvx") is None:
            logger.info(
                "uvx not on PATH; MCP tools disabled. Install uv (https://docs.astral.sh/uv/) or set MCP_ENABLED=false."
            )
            self.mcp_enabled = False
        return self

    @property
    def cors_origin_list(self) -> list[str]:
        return [o.strip() for o in self.cors_origins.split(",") if o.strip()]


@lru_cache
def get_settings() -> Settings:
    return Settings()
