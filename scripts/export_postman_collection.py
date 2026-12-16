#!/usr/bin/env python3
"""Build Postman collection + environment from docs/api/workspace-auth-openapi.json."""

from __future__ import annotations

import json
import subprocess
import sys
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[1]
API_DOCS = ROOT / "docs" / "api"
OPENAPI = API_DOCS / "workspace-auth-openapi.json"
COLLECTION_OUT = API_DOCS / "workspace-auth.postman_collection.json"
ENV_OUT = API_DOCS / "workspace-auth.postman_environment.json"

EXAMPLE_LOGIN_BODY = {
    "email": "admin@example.com",
    "password": "Test@1234",
}

LOGIN_TEST = """\
pm.test("login returns 200", function () {
  pm.response.to.have.status(200);
});
const body = pm.response.json();
pm.test("access_token present", function () {
  pm.expect(body).to.have.property("access_token");
});
if (body && body.access_token) {
  pm.collectionVariables.set("access_token", body.access_token);
  pm.collectionVariables.set("bearerToken", body.access_token);
  if (pm.environment.name) {
    pm.environment.set("access_token", body.access_token);
    pm.environment.set("bearerToken", body.access_token);
  }
}
"""

ME_TEST = """\
pm.test("me returns 200", function () {
  pm.response.to.have.status(200);
});
const body = pm.response.json();
pm.test("memberships present", function () {
  pm.expect(body).to.have.property("memberships");
  pm.expect(body.memberships).to.be.an("array").that.is.not.empty;
});
const memberships = body && body.memberships;
if (Array.isArray(memberships) && memberships.length > 0) {
  const id = memberships[0].workspace_id;
  pm.collectionVariables.set("workspace_id", id);
  if (pm.environment.name) {
    pm.environment.set("workspace_id", id);
  }
}
"""

HEALTH_TEST = """\
pm.test("health returns 200", function () {
  pm.response.to.have.status(200);
});
pm.test("status is ok", function () {
  pm.expect(pm.response.json().status).to.eql("ok");
});
"""


def _run_openapi_converter() -> dict[str, Any]:
    if not OPENAPI.is_file():
        raise SystemExit(f"Missing {OPENAPI}. Run: make openapi")

    tmp = COLLECTION_OUT.with_suffix(".postman.tmp.json")
    cmd = [
        "npx",
        "--yes",
        "openapi-to-postmanv2",
        "-s",
        str(OPENAPI),
        "-o",
        str(tmp),
        "-p",
    ]
    subprocess.run(cmd, check=True, cwd=ROOT)
    data = json.loads(tmp.read_text(encoding="utf-8"))
    tmp.unlink(missing_ok=True)
    return data


def _walk_items(items: list[dict[str, Any]], fn) -> None:
    for item in items:
        fn(item)
        if "item" in item:
            _walk_items(item["item"], fn)


def _patch_collection(collection: dict[str, Any]) -> None:
    variables = {v["key"]: v for v in collection.get("variable", [])}
    defaults = {
        "baseUrl": "http://localhost:8000",
        "access_token": "",
        "bearerToken": "",
        "workspace_id": "00000000-0000-4000-8000-000000000001",
        "member_id": "",
        "conversation_id": "",
    }
    for key, value in defaults.items():
        if key in variables:
            variables[key]["value"] = value
        else:
            collection.setdefault("variable", []).append({"key": key, "value": value})
    # Drop duplicate baseUrl1 from converter if present.
    collection["variable"] = [v for v in collection["variable"] if v.get("key") != "baseUrl1"]

    collection["auth"] = {
        "type": "bearer",
        "bearer": [{"key": "token", "value": "{{bearerToken}}", "type": "string"}],
    }

    def patch_request(item: dict[str, Any]) -> None:
        req = item.get("request")
        if not req:
            return
        name = item.get("name", "")
        for header in req.get("header", []):
            if header.get("key") == "X-Workspace-Id":
                header["value"] = "{{workspace_id}}"
        url = req.get("url")
        if isinstance(url, dict):
            path = url.get("path") or []
            if ":member_id" in path:
                req.setdefault("variable", [])
            # Postman path variables :member_id → use collection var in URL raw if needed
        if name == "Login":
            item["event"] = [
                {
                    "listen": "test",
                    "script": {
                        "type": "text/javascript",
                        "exec": LOGIN_TEST.strip().splitlines(),
                    },
                }
            ]
        if name == "Register":
            item["event"] = [
                {
                    "listen": "test",
                    "script": {
                        "type": "text/javascript",
                        "exec": LOGIN_TEST.strip().splitlines(),
                    },
                }
            ]
        if name == "Me":
            item["event"] = [
                {
                    "listen": "test",
                    "script": {
                        "type": "text/javascript",
                        "exec": ME_TEST.strip().splitlines(),
                    },
                }
            ]
        if name == "Login":
            body = req.get("body") or {}
            if body.get("mode") == "raw":
                body["raw"] = json.dumps(EXAMPLE_LOGIN_BODY, indent=2) + "\n"
        if name in ("Login", "Register"):
            req["auth"] = {"type": "noauth"}
        if name == "Health":
            item["event"] = [
                {
                    "listen": "test",
                    "script": {
                        "type": "text/javascript",
                        "exec": HEALTH_TEST.strip().splitlines(),
                    },
                }
            ]

    _walk_items(collection.get("item", []), patch_request)

    collection["description"] = (
        (collection.get("description") or "")
        + "\n\n**Flow:** Run **Login** (or Register) → **Me** to set `bearerToken` and "
        "`workspace_id` collection variables. Import "
        "`workspace-auth.postman_environment.json` for local defaults."
    )


def _environment() -> dict[str, Any]:
    return {
        "name": "Workspace Auth — local",
        "values": [
            {"key": "baseUrl", "value": "http://localhost:8000", "enabled": True},
            {"key": "admin_email", "value": "admin@example.com", "enabled": True},
            {"key": "admin_password", "value": "Test@1234", "enabled": True},
            {"key": "access_token", "value": "", "enabled": True},
            {"key": "bearerToken", "value": "", "enabled": True},
            {
                "key": "workspace_id",
                "value": "00000000-0000-4000-8000-000000000001",
                "enabled": True,
            },
            {"key": "member_id", "value": "", "enabled": True},
            {"key": "conversation_id", "value": "", "enabled": True},
        ],
        "_postman_variable_scope": "environment",
    }


def main() -> None:
    collection = _run_openapi_converter()
    _patch_collection(collection)
    API_DOCS.mkdir(parents=True, exist_ok=True)
    COLLECTION_OUT.write_text(json.dumps(collection, indent=2) + "\n", encoding="utf-8")
    ENV_OUT.write_text(json.dumps(_environment(), indent=2) + "\n", encoding="utf-8")
    print(f"Wrote {COLLECTION_OUT}")
    print(f"Wrote {ENV_OUT}")


if __name__ == "__main__":
    main()