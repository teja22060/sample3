from __future__ import annotations

import pytest
from fastapi.testclient import TestClient
from uuid import UUID

from tests.conftest import auth_headers

pytestmark = [pytest.mark.integration, pytest.mark.smoke]


def test_create_conversation_without_llm(
    client: TestClient,
    admin_token: str,
    acme_workspace_id: UUID,
) -> None:
    response = client.post(
        "/api/chat/conversations",
        headers=auth_headers(admin_token, acme_workspace_id),
        json={"engine": "openai", "title": "QA smoke"},
    )
    assert response.status_code == 201
    body = response.json()
    assert body["engine"] == "openai"
    assert body["title"] == "QA smoke"

    listed = client.get(
        "/api/chat/conversations",
        headers=auth_headers(admin_token, acme_workspace_id),
    )
    assert listed.status_code == 200
    ids = {row["id"] for row in listed.json()}
    assert body["id"] in ids