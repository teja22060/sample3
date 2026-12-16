#!/usr/bin/env python3
"""Generate synthetic Razorpay onboarding upload fixtures (no real merchant data)."""

from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent
MOCK_DATA = ROOT.parent
ENTITIES = MOCK_DATA / "entities"


def escape_pdf_text(value: str) -> str:
    return value.replace("\\", "\\\\").replace("(", "\\(").replace(")", "\\)")


def write_minimal_pdf(path: Path, title: str, body_lines: list[str]) -> None:
    y = 750
    text_ops = [f"BT /F1 14 Tf 72 {y} Td ({escape_pdf_text(title)}) Tj ET"]
    y -= 22
    text_ops.append(f"BT /F1 10 Tf 72 {y} Td (SYNTHETIC TEST DOCUMENT — NOT LEGALLY VALID) Tj ET")
    y -= 18
    for line in body_lines:
        text_ops.append(f"BT /F1 10 Tf 72 {y} Td ({escape_pdf_text(line)}) Tj ET")
        y -= 14
        if y < 72:
            break

    stream = "\n".join(text_ops) + "\n"
    stream_bytes = stream.encode("latin-1", errors="replace")

    objects: list[bytes] = []
    objects.append(b"<< /Type /Catalog /Pages 2 0 R >>")
    objects.append(b"<< /Type /Pages /Kids [3 0 R] /Count 1 >>")
    objects.append(
        b"<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] "
        b"/Contents 4 0 R /Resources << /Font << /F1 5 0 R >> >> >>"
    )
    objects.append(f"<< /Length {len(stream_bytes)} >>\nstream\n".encode() + stream_bytes + b"endstream")
    objects.append(b"<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>")

    out = bytearray(b"%PDF-1.4\n")
    offsets = [0]
    for i, obj in enumerate(objects, start=1):
        offsets.append(len(out))
        out.extend(f"{i} 0 obj\n".encode())
        out.extend(obj)
        out.extend(b"\nendobj\n")

    xref_start = len(out)
    out.extend(f"xref\n0 {len(objects) + 1}\n".encode())
    out.extend(b"0000000000 65535 f \n")
    for off in offsets[1:]:
        out.extend(f"{off:010d} 00000 n \n".encode())
    out.extend(
        f"trailer\n<< /Size {len(objects) + 1} /Root 1 0 R >>\n"
        f"startxref\n{xref_start}\n%%EOF\n".encode()
    )
    path.write_bytes(out)


def pad_file_to_min_size(path: Path, base: Path, target_bytes: int) -> None:
    data = bytearray(base.read_bytes())
    if len(data) < target_bytes:
        data.extend(b"\n% PAD - synthetic size fixture for QA uploads\n")
        data.extend(b"0" * (target_bytes - len(data)))
    path.write_bytes(data)


def write_oversize_jpeg(path: Path, target_bytes: int) -> None:
    """JPEG SOI/EOI with chunked COM markers (max 65533 bytes each) to reach target_bytes."""
    out = bytearray(b"\xff\xd8")
    remaining = target_bytes - 2  # reserve EOI
    max_com_data = 65533
    while remaining > max_com_data + 4:
        out.extend(b"\xff\xfe")
        out.extend((max_com_data + 2).to_bytes(2, "big"))
        out.extend(b"Q" * max_com_data)
        remaining -= max_com_data + 4
    if remaining > 4:
        payload = remaining - 4
        out.extend(b"\xff\xfe")
        out.extend((payload + 2).to_bytes(2, "big"))
        out.extend(b"Q" * payload)
    out.extend(b"\xff\xd9")
    if len(out) < target_bytes:
        out.extend(b"\x00" * (target_bytes - len(out)))
    path.write_bytes(bytes(out[:target_bytes]))


def load_entity(key: str) -> dict:
    return json.loads((ENTITIES / f"{key}.json").read_text())


def acme_lines() -> dict[str, list[str]]:
    pl = load_entity("private_limited")
    llp = load_entity("llp")
    part = load_entity("partnership")
    prop = load_entity("proprietorship")
    trust = load_entity("trust")
    soc = load_entity("society")
    users = json.loads((MOCK_DATA / "users.json").read_text())
    sig = next(u for u in users["authorised_signatories"] if u["id"] == "signatory_primary")

    return {
        "mock_acme_business_pan.pdf": [
            "Form: Business PAN (mock)",
            f"Name: {pl['legal_name']}",
            f"PAN: {pl['business_pan']}",
            f"Date of incorporation: {pl['date_of_incorporation']}",
            "4th character of PAN: C (company)",
        ],
        "mock_acme_moa.pdf": [
            "FORM INC-33 — Memorandum of Association (mock)",
            f"Company: {pl['legal_name']}",
            f"CIN: {pl['cin']}",
            "Objects: Software and technology services (test data)",
            f"Registered office: {pl['registered_address']}",
        ],
        "mock_acme_aoa.pdf": [
            "FORM INC-34 — Articles of Association (mock)",
            f"Company: {pl['legal_name']}",
            "Internal governance rules — synthetic excerpt for QA uploads",
            "Director quorum: as per mock charter",
        ],
        "mock_acme_gst_registration.pdf": [
            "GST Registration Certificate (mock)",
            f"Legal name: {pl['legal_name']}",
            f"GSTIN: {pl['gstin_suggested']}",
            f"Principal place of business: {pl['registered_address']}",
            "Registration type: Regular (test)",
        ],
        "mock_brightlane_llp_agreement.pdf": [
            "LLP Agreement (mock)",
            f"LLP name: {llp['legal_name']}",
            f"LLPIN: {llp['llpin']}",
            f"PAN: {llp['business_pan']}",
            f"GSTIN: {llp['gstin_suggested']}",
        ],
        "mock_harbor_partnership_deed.pdf": [
            "Partnership Deed (mock)",
            f"Firm: {part['legal_name']}",
            f"PAN: {part['business_pan']}",
            f"GSTIN: {part['gstin_suggested']}",
        ],
        "mock_river_trust_deed.pdf": [
            "Trust Deed (mock)",
            f"Trust: {trust['legal_name']}",
            f"PAN: {trust['business_pan']}",
        ],
        "mock_civic_society_registration.pdf": [
            "Society Registration Certificate (mock)",
            f"Society: {soc['legal_name']}",
            f"PAN: {soc['business_pan']}",
        ],
        "mock_acme_board_resolution.pdf": [
            "Board Resolution (mock)",
            f"Company: {pl['legal_name']}",
            f"Resolved: Authorise {pl['board_resolution_signatory_name']} for Razorpay onboarding",
            "Signed: Director (synthetic)",
        ],
        "mock_acme_poa.pdf": [
            "Power of Attorney (mock)",
            f"Company: {pl['legal_name']}",
            f"Attorney: {pl['board_resolution_signatory_name']}",
            "Scope: Payment gateway onboarding (test)",
        ],
        "mock_priya_signatory_pan.pdf": [
            "Personal PAN card (mock)",
            f"Name: {sig['full_name']}",
            f"PAN: {sig['personal_pan']}",
            "Photo: not included — text-only fixture",
        ],
        "mock_solo_proprietor_pan.pdf": [
            "Proprietor PAN (mock)",
            f"Trade name: {prop['legal_name']}",
            f"Proprietor: {prop['proprietor_name_on_pan']}",
            f"PAN: {prop['business_pan']}",
        ],
    }


def main() -> None:
    ROOT.mkdir(parents=True, exist_ok=True)
    specs = acme_lines()

    for filename, body in specs.items():
        title = filename.replace("mock_", "").replace("_", " ").replace(".pdf", "").title()
        write_minimal_pdf(ROOT / filename, title, body)

    (ROOT / "mock_notes.txt").write_text(
        "Invalid upload fixture for negative tests.\nNot a PDF.\n",
        encoding="utf-8",
    )

    mb = 1024 * 1024
    pan_pdf = ROOT / "mock_acme_business_pan.pdf"
    moa_pdf = ROOT / "mock_acme_moa.pdf"
    aoa_pdf = ROOT / "mock_acme_aoa.pdf"
    br_pdf = ROOT / "mock_acme_board_resolution.pdf"

    # Business / signatory PAN: limit 5 MiB — use 6 MiB + 1 byte
    over_pan_pdf = 6 * mb + 1
    pad_file_to_min_size(ROOT / "mock_oversize_business_pan_6mb.pdf", pan_pdf, over_pan_pdf)
    write_oversize_jpeg(ROOT / "mock_oversize_business_pan_6mb.jpg", over_pan_pdf)
    write_oversize_jpeg(ROOT / "mock_oversize_signatory_pan_6mb.jpg", over_pan_pdf)
    write_oversize_jpeg(ROOT / "mock_acme_business_pan.jpg", 8 * 1024)

    # MOA / AOA / board docs: limit 15 MiB — use 16 MiB + 1 byte
    over_doc_pdf = 16 * mb + 1
    pad_file_to_min_size(ROOT / "mock_oversize_moa_16mb.pdf", moa_pdf, over_doc_pdf)
    pad_file_to_min_size(ROOT / "mock_oversize_aoa_16mb.pdf", aoa_pdf, over_doc_pdf)
    pad_file_to_min_size(ROOT / "mock_oversize_board_resolution_16mb.pdf", br_pdf, over_doc_pdf)

    # Legacy generic oversize PDF (~20 MiB)
    pad_file_to_min_size(ROOT / "mock_oversize_20mb.pdf", moa_pdf, 20 * mb)

    print(
        f"Wrote {len(specs)} PDFs, JPG fixtures, mock_notes.txt, and oversize stubs under {ROOT}"
    )


if __name__ == "__main__":
    main()