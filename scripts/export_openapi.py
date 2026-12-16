#!/usr/bin/env python3
"""Export OpenAPI JSON and bundled HTML viewers for offline use."""

from __future__ import annotations

import json
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
BACKEND = ROOT / "backend"
API_DOCS = ROOT / "docs" / "api"
OUT_JSON = API_DOCS / "workspace-auth-openapi.json"
SWAGGER_VIEWER = API_DOCS / "openapi-viewer.html"
SWAGGER_HTML = API_DOCS / "swagger.html"
REDOC_HTML = API_DOCS / "redoc.html"
TEMPLATES = Path(__file__).resolve().parent / "templates"

sys.path.insert(0, str(BACKEND))

from app.main import app  # noqa: E402


def _render_bundled(template_name: str, schema: dict, dest: Path) -> None:
    template = (TEMPLATES / template_name).read_text(encoding="utf-8")
    embedded = json.dumps(schema, ensure_ascii=False)
    html = template.replace("__OPENAPI_JSON__", embedded)
    dest.write_text(html, encoding="utf-8")


def main() -> None:
    API_DOCS.mkdir(parents=True, exist_ok=True)
    schema = app.openapi()
    OUT_JSON.write_text(json.dumps(schema, indent=2) + "\n", encoding="utf-8")
    _render_bundled("openapi-viewer.html.tpl", schema, SWAGGER_VIEWER)
    _render_bundled("openapi-viewer.html.tpl", schema, SWAGGER_HTML)
    _render_bundled("redoc.html.tpl", schema, REDOC_HTML)
    paths = len(schema.get("paths", {}))
    print(f"Wrote {OUT_JSON} ({paths} paths)")
    print(f"Wrote {SWAGGER_VIEWER}")
    print(f"Wrote {SWAGGER_HTML} (bundled; safe for file://)")
    print(f"Wrote {REDOC_HTML}")
    postman_script = ROOT / "scripts" / "export_postman_collection.py"
    if postman_script.is_file():
        subprocess.run([sys.executable, str(postman_script)], check=False, cwd=ROOT)


if __name__ == "__main__":
    main()