from __future__ import annotations

import os
from collections.abc import Generator
from uuid import UUID

import pytest
from fastapi.testclient import TestClient

# Disable MCP tool servers during tests (faster, no uvx).
os.environ.setdefault("MCP_ENABLED", "false")

from app.config import get_settings  # noqa: E402

SEED_PASSWORD = "Test@1234"
ADMIN_EMAIL = "admin@example.com"
MEMBER_EMAIL = "user@example.com"
ACME_WORKSPACE = "Acme Inc"


@pytest.fixture(scope="session")
def client() -> Generator[TestClient, None, None]:
    get_settings.cache_clear()
    from app.main import app

    with TestClient(app) as test_client:
        yield test_client


def login(client: TestClient, email: str, password: str = SEED_PASSWORD) -> str:
    response = client.post("/api/auth/login", json={"email": email, "password": password})
    assert response.status_code == 200, response.text
    token = response.json()["access_token"]
    assert isinstance(token, str) and token
    return token


def workspace_id_for(client: TestClient, token: str, workspace_name: str) -> UUID:
    response = client.get(
        "/api/auth/me",
        headers={"Authorization": f"Bearer {token}"},
    )
    assert response.status_code == 200, response.text
    for membership in response.json()["memberships"]:
        if membership["workspace_name"] == workspace_name:
            return UUID(membership["workspace_id"])
    raise AssertionError(f"Workspace {workspace_name!r} not found in memberships")


@pytest.fixture(scope="session")
def admin_token(client: TestClient) -> str:
    return login(client, ADMIN_EMAIL)


@pytest.fixture(scope="session")
def member_token(client: TestClient) -> str:
    return login(client, MEMBER_EMAIL)


@pytest.fixture(scope="session")
def acme_workspace_id(client: TestClient, admin_token: str) -> UUID:
    return workspace_id_for(client, admin_token, ACME_WORKSPACE)


def auth_headers(token: str, workspace_id: UUID | None = None) -> dict[str, str]:
    headers = {"Authorization": f"Bearer {token}"}
    if workspace_id is not None:
        headers["X-Workspace-Id"] = str(workspace_id)
    return headers