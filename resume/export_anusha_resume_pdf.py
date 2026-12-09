#!/usr/bin/env python3
"""Build Anusha resume PDF from Anusha_Kalla_Resume.md in this folder (Chrome headless)."""
from __future__ import annotations

import re
import subprocess
import sys
from pathlib import Path

import markdown

ROOT = Path(__file__).resolve().parent
MD_PATH = ROOT / "Anusha_Kalla_Resume.md"
HTML_PATH = ROOT / ".Anusha_Kalla_Resume_print.html"
PDF_PATH = ROOT / "Anusha_Kalla_Resume_2026-12-09.pdf"
CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"

PRINT_CSS = """
  @page { size: A4; margin: 12mm 14mm; }
  body {
    font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Helvetica, Arial, sans-serif;
    font-size: 10pt;
    line-height: 1.33;
    color: #111;
    margin: 0;
    padding: 0;
  }
  h1 { font-size: 1.45rem; margin: 0 0 0.12rem 0; break-after: avoid-page; }
  h2 {
    font-size: 1.02rem;
    margin: 0.65rem 0 0.3rem 0;
    padding-bottom: 0.1rem;
    border-bottom: 1px solid #ccc;
    break-after: avoid-page;
  }
  h3 { font-size: 0.95rem; margin: 0.5rem 0 0.15rem 0; break-after: avoid-page; }
  p { margin: 0.22rem 0; orphans: 2; widows: 2; }
  li { margin: 0.15rem 0; }
  ul { margin: 0.15rem 0 0.35rem 0; padding-left: 1.1rem; }
  table {
    width: 100%;
    border-collapse: collapse;
    font-size: 9.25pt;
    margin: 0.35rem 0 0.45rem 0;
    break-inside: avoid-page;
  }
  th, td { border: 1px solid #bbb; padding: 0.25rem 0.35rem; text-align: left; vertical-align: top; }
  th { background: #f3f3f3; }
  hr { border: none; border-top: 1px solid #ddd; margin: 0.5rem 0; }
  a { color: #0b57d0; text-decoration: none; }
  .job-block-small { break-inside: avoid-page; page-break-inside: avoid; }
  .skills p { margin: 0.18rem 0; font-size: 9.75pt; }
  .summary-tight p { margin: 0.2rem 0; }
"""


def wrap_experience_jobs(html: str) -> str:
    pattern = re.compile(r"(<h2>Experience</h2>)(.*?)(?=<h2>)", re.DOTALL)
    match = pattern.search(html)
    if not match:
        return html
    header, section = match.group(1), match.group(2)
    chunks = re.split(r"(?=<h3>)", section)
    wrapped: list[str] = []
    for chunk in chunks:
        if not chunk.strip().startswith("<h3>"):
            wrapped.append(chunk)
            continue
        body = chunk.rstrip()
        body = re.sub(r"<hr\s*/>\s*$", "", body, flags=re.IGNORECASE)
        # Small roles: keep on one page; large blocks may flow across pages.
        small = "<ul>" not in body and body.count("<p>") <= 2
        cls = "job-block-small" if small else "job-block"
        wrapped.append(f'<div class="{cls}">\n{body}\n</div>')
    new_block = header + "".join(wrapped)
    return html[: match.start()] + new_block + html[match.end() :]


def post_process(html: str) -> str:
    html = wrap_experience_jobs(html)
    html = html.replace("<h2>Summary</h2>", '<h2>Summary</h2>\n<div class="summary-tight">', 1)
    html = html.replace("<h2>What I bring</h2>", '</div>\n<h2>What I bring</h2>', 1)
    html = html.replace("<h2>Skills</h2>", '<h2>Skills</h2>\n<div class="skills">', 1)
    html = html.replace("<h2>Experience</h2>", '</div>\n<h2>Experience</h2>', 1)
    return html


def main() -> int:
    md_text = MD_PATH.read_text(encoding="utf-8")
    body_html = markdown.markdown(md_text, extensions=["tables", "nl2br", "sane_lists"])
    body_html = post_process(body_html)

    html = f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8"/>
<title>Anusha Kalla Resume</title>
<style>{PRINT_CSS}</style>
</head>
<body>
{body_html}
</body>
</html>
"""
    HTML_PATH.write_text(html, encoding="utf-8")

    if not Path(CHROME).is_file():
        print("Chrome not found; HTML written only:", HTML_PATH, file=sys.stderr)
        return 1

    subprocess.run(
        [
            CHROME,
            "--headless=new",
            "--disable-gpu",
            "--no-pdf-header-footer",
            f"--print-to-pdf={PDF_PATH}",
            HTML_PATH.as_uri(),
        ],
        check=True,
        capture_output=True,
    )
    print(f"Wrote {PDF_PATH} ({PDF_PATH.stat().st_size} bytes)")
    return 0


if __name__ == "__main__":
    sys.exit(main())