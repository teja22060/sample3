from __future__ import annotations

import pytest
from fastapi.testclient import TestClient
from uuid import UUID

from tests.conftest import ACME_WORKSPACE, auth_headers

pytestmark = [pytest.mark.integration, pytest.mark.smoke]


def test_admin_dashboard_stats(
    client: TestClient,
    admin_token: str,
    acme_workspace_id: UUID,
) -> None:
    response = client.get(
        "/api/dashboard/stats",
        headers=auth_headers(admin_token, acme_workspace_id),
    )
    assert response.status_code == 200
    body = response.json()
    assert body["workspace_name"] == ACME_WORKSPACE
    assert body["total_members"] >= 2
    assert body["admin_count"] >= 1
    assert body["member_count"] >= 1