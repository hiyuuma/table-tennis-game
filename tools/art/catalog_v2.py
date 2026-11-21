#!/usr/bin/env python3
"""Refresh the v2 inventories while preserving the authored presentation cues."""
import argparse
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2] / "game/assets"
MANIFEST = ROOT / "ASSET_MANIFEST_V2.json"
V2 = ROOT / "v2"


def ids(folder):
    return sorted(path.stem for path in folder.glob("*.png"))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    original = MANIFEST.read_text()
    catalog = json.loads(original)
    catalog["portraits"] = ids(V2 / "portraits")
    catalog["expressions"] = ids(V2 / "portraits/expr_full")
    catalog["backgrounds"] = ids(V2 / "backgrounds")
    catalog["cgs"] = ids(V2 / "cg")
    encoded = json.dumps(catalog, ensure_ascii=False, indent=2) + "\n"
    if args.check:
        if original != encoded:
            print("V2 catalog inventory differs from source PNG files")
            return 1
        print("V2 catalog inventory PASS")
        return 0
    MANIFEST.write_text(encoded)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
