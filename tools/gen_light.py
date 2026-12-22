#!/usr/bin/env python3
"""Generate the data, scripts and files of HOAD-Light from HOAD.

HOAD-Light is HOAD without The Bank: the same lab minus the machines and domains below.
Edit ad/HOAD and run this script. Never edit ad/HOAD-Light/data, scripts or files by hand.
(The provider files of both labs come from tools/gen_providers.py.)

Usage:
    python tools/gen_light.py          write the files
    python tools/gen_light.py --check  write nothing, exit 1 if a file differs

Needs Python 3.9+, no extra packages.
"""
import argparse
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "ad" / "HOAD"
DST = ROOT / "ad" / "HOAD-Light"
FOLDERS = ("data", "scripts", "files")
HOSTS_OUT = ("dc02",)
DOMAINS_OUT = ("bank.local",)


def light_config():
    config = json.loads((SRC / "data" / "config.json").read_text(encoding="utf-8"))
    lab = config["lab"]
    for host in HOSTS_OUT:
        del lab["hosts"][host]
    for domain in DOMAINS_OUT:
        del lab["domains"][domain]
    for domain in lab["domains"].values():
        if domain.get("trust") in DOMAINS_OUT:
            domain["trust"] = ""
    return config


def light_inventory(name):
    out = []
    section = ""
    lines = (SRC / "data" / name).read_text(encoding="utf-8").split("\n")
    # headers of the removed domains: a comment line between two bars
    skip = set()
    for i, line in enumerate(lines):
        if line.lstrip("; ") in DOMAINS_OUT:
            skip.update((i - 1, i, i + 1))
    for i, line in enumerate(lines):
        if line.startswith("["):
            section = line
        if i in skip or re.match(rf"(; )?({'|'.join(HOSTS_OUT)})\b", line):
            continue
        # one forest, no trust: the group stays, empty
        if section == "[trust]" and re.match(r"\w", line):
            continue
        out.append("domain_name=HOAD-Light" if line == "domain_name=HOAD" else line)
    return "\n".join(out)


def build():
    """Files of HOAD-Light, as {path relative to ad/HOAD-Light: bytes}."""
    config = light_config()
    files = {"data/config.json": (json.dumps(config, indent=4, ensure_ascii=False) + "\n").encode()}
    for name in ("inventory", "inventory_disable_vagrant"):
        files[f"data/{name}"] = light_inventory(name).encode()
    for key, host in config["lab"]["hosts"].items():
        for script in host.get("scripts", []):
            files[f"scripts/{script}"] = (SRC / "scripts" / script).read_bytes()
        for path in sorted((SRC / "files" / key).rglob("*")):
            if path.is_file():
                files[path.relative_to(SRC).as_posix()] = path.read_bytes()
    return files


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--check", action="store_true", help="write nothing, exit 1 if a file differs")
    args = ap.parse_args()
    files = build()
    present = {p.relative_to(DST).as_posix() for d in FOLDERS for p in (DST / d).rglob("*") if p.is_file()}
    diff = [rel for rel in sorted(files) if rel not in present or (DST / rel).read_bytes() != files[rel]]
    extra = sorted(present - set(files))
    if not args.check:
        for rel in diff:
            (DST / rel).parent.mkdir(parents=True, exist_ok=True)
            (DST / rel).write_bytes(files[rel])
        print(f"{len(files)} files generated, {len(diff)} written")
    elif diff:
        print("Out of date, run python tools/gen_light.py:")
        for rel in diff:
            print("  ad/HOAD-Light/" + rel)
    if extra:
        print("Not in HOAD, remove them by hand:")
        for rel in extra:
            print("  ad/HOAD-Light/" + rel)
    if extra or (args.check and diff):
        return 1
    if args.check:
        print(f"OK: {len(files)} files up to date")
    return 0


if __name__ == "__main__":
    sys.exit(main())
