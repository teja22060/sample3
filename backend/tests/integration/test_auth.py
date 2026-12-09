from __future__ import annotations

import pytest
from fastapi.testclient import TestClient

from tests.conftest import ADMIN_EMAIL, MEMBER_EMAIL, SEED_PASSWORD, login

pytestmark = [pytest.mark.integration, pytest.mark.smoke]


def test_health(client: TestClient) -> None:
    assert client.get("/api/health").json() == {"status": "ok"}


def test_seeded_admin_login(client: TestClient) -> None:
    token = login(client, ADMIN_EMAIL)
    me = client.get("/api/auth/me", headers={"Authorization": f"Bearer {token}"})
    assert me.status_code == 200
    body = me.json()
    assert body["email"] == ADMIN_EMAIL
    assert any(m["workspace_name"] == "Acme Inc" for m in body["memberships"])


def test_seeded_member_login(client: TestClient) -> None:
    response = client.post(
        "/api/auth/login",
        json={"email": MEMBER_EMAIL, "password": SEED_PASSWORD},
    )
    assert response.status_code == 200
    assert response.json()["token_type"] == "bearer"


def test_login_rejects_bad_password(client: TestClient) -> None:
    response = client.post(
        "/api/auth/login",
        json={"email": ADMIN_EMAIL, "password": "wrong-password"},
    )
    assert response.status_code == 401