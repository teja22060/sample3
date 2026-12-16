#!/usr/bin/env python3
"""Compute Cucumber JSON scenario pass rate and exit non-zero if below threshold."""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path


def scenario_status(steps: list[dict]) -> str:
    statuses = [
        (s.get("result") or {}).get("status")
        for s in steps
        if s.get("keyword") in ("Given ", "When ", "Then ", "And ", "But ")
    ]
    statuses = [s for s in statuses if s]
    if not statuses:
        return "skipped"
    if "failed" in statuses:
        return "failed"
    if any(s in ("undefined", "pending", "ambiguous") for s in statuses):
        return "failed"
    if all(s == "skipped" for s in statuses):
        return "skipped"
    return "passed"


def tally(paths: list[Path]) -> tuple[int, int, int]:
    passed = failed = skipped = 0
    for path in paths:
        data = json.loads(path.read_text(encoding="utf-8"))
        if not isinstance(data, list):
            continue
        for feature in data:
            for element in feature.get("elements") or []:
                if element.get("type") != "scenario":
                    continue
                status = scenario_status(element.get("steps") or [])
                if status == "passed":
                    passed += 1
                elif status == "skipped":
                    skipped += 1
                else:
                    failed += 1
    return passed, failed, skipped


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "reports",
        nargs="+",
        type=Path,
        help="Cucumber JSON report files (e.g. target/cucumber-reports/*.json)",
    )
    parser.add_argument(
        "--min-rate",
        type=float,
        default=95.0,
        help="Minimum pass rate percentage (default 95)",
    )
    args = parser.parse_args()

    files = []
    for p in args.reports:
        if p.is_dir():
            files.extend(sorted(p.glob("*.json")))
        elif p.exists():
            files.append(p)

    if not files:
        print("No Cucumber JSON reports found.", file=sys.stderr)
        return 2

    passed, failed, skipped = tally(files)
    executed = passed + failed
    if executed == 0:
        print("No executed scenarios (all skipped).", file=sys.stderr)
        return 2

    rate = 100.0 * passed / executed
    print(
        f"Cucumber scenarios: passed={passed} failed={failed} skipped={skipped} "
        f"pass_rate={rate:.2f}% (min {args.min_rate}%)"
    )
    if rate + 1e-9 < args.min_rate:
        print("Quality gate FAILED: pass rate below threshold.", file=sys.stderr)
        return 1
    print("Quality gate PASSED.")
    return 0


if __name__ == "__main__":
    sys.exit(main())