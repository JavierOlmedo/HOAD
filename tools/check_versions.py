#!/usr/bin/env python3
"""Check that the HOAD version and the tested GOAD commit are the same everywhere.

VERSION and GOAD_TESTED_COMMIT (install.sh) are the reference. Needs Python 3.9+.
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def read(rel):
    return (ROOT / rel).read_text(encoding="utf-8")


def find(rel, pattern):
    m = re.search(pattern, read(rel), re.M)
    return m.group(1) if m else "not found"


def main():
    version = read("VERSION").strip()
    package = json.loads(read("web/schooltrip/package.json"))
    lock = json.loads(read("web/schooltrip/package-lock.json"))
    commit = find("install.sh", r'^GOAD_TESTED_COMMIT="(\w+)"')
    checks = [
        ("install.sh", find("install.sh", r'^HOAD_VERSION="([^"]+)"'), version),
        ("web/schooltrip/package.json", package["version"], version),
        ("web/schooltrip/package-lock.json", lock["version"], version),
        ("web/schooltrip/package-lock.json (root package)", lock["packages"][""]["version"], version),
        ("README.md", find("README.md", r"\*\*Version ([\d.]+\d)\.\*\*"), version),
        ("README.es.md", find("README.es.md", r"\*\*Versión ([\d.]+\d)\.\*\*"), version),
        (".github/workflows/ci.yml (GOAD commit)", find(".github/workflows/ci.yml", r"GOAD_COMMIT: (\w+)")[:len(commit)], commit),
        ("README.md (GOAD commit)", find("README.md", r"GOAD commit `(\w+)`"), commit),
        ("README.es.md (GOAD commit)", find("README.es.md", r"commit `(\w+)` de GOAD"), commit),
    ]
    bad = [f"{where}: {got}, expected {want}" for where, got, want in checks if got != want]
    print("\n".join(bad) if bad else f"OK: HOAD {version}, GOAD {commit}")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
