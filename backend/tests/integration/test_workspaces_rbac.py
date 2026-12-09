from __future__ import annotations

import pytest
from fastapi.testclient import TestClient
from uuid import UUID

from tests.conftest import auth_headers

pytestmark = [pytest.mark.integration, pytest.mark.smoke]


def test_member_cannot_list_users(
    client: TestClient,
    member_token: str,
    acme_workspace_id: UUID,
) -> None:
    response = client.get(
        "/api/members",
        headers=auth_headers(member_token, acme_workspace_id),
    )
    assert response.status_code == 403


def test_admin_lists_users(
    client: TestClient,
    admin_token: str,
    acme_workspace_id: UUID,
) -> None:
    response = client.get(
        "/api/members",
        headers=auth_headers(admin_token, acme_workspace_id),
    )
    assert response.status_code == 200
    members = response.json()
    assert isinstance(members, list)
    assert len(members) >= 2
    emails = {m["email"] for m in members}
    assert "admin@example.com" in emails
    assert "user@example.com" in emails


def test_dashboard_requires_workspace_header(
    client: TestClient,
    admin_token: str,
) -> None:
    response = client.get(
        "/api/dashboard/stats",
        headers={"Authorization": f"Bearer {admin_token}"},
    )
    assert response.status_code == 400