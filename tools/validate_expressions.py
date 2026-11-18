#!/usr/bin/env python3
"""Verify both RC2 expression variants, composition bounds and the selected method."""
import hashlib
import json
from pathlib import Path
import struct

ROOT = Path(__file__).resolve().parents[1]
STATES = {"JOY", "FRUSTRATED", "UNCERTAIN", "SHY", "FOCUSED"}
METHODS = {"head_full_replacement", "face_patch"}


def main():
    manifest = json.loads((ROOT / "game/assets/ASSET_MANIFEST.json").read_text())
    entries = [item for item in manifest["items"] if item.get("character_id") == "C05" and item.get("kind") == "expression"]
    assert manifest["preferred_expression_method"] in METHODS
    assert len(entries) == 10
    assert {(item["logical_id"], item["method_detail"]) for item in entries} == {
        (f"C05_{state}", method) for state in STATES for method in METHODS
    }
    for item in entries:
        raw = (ROOT / item["path"]).read_bytes()
        assert raw.startswith(b"\x89PNG\r\n\x1a\n")
        assert hashlib.sha256(raw).hexdigest() == item["sha256"]
        width, height = struct.unpack(">II", raw[16:24])
        assert item["dimensions"] == [width, height]
        if item["method_detail"] == "face_patch":
            x1, y1, x2, y2 = item["patch_rect"]
            assert 0 <= x1 < x2 <= 1120 and 0 <= y1 < y2 <= 2240
            assert [x2 - x1, y2 - y1] == [width, height]
            assert 0 < item["feather_px"] * 2 < min(width, height)
        else:
            assert (width, height) == (1120, 2240)
    print("PASS: C05 expression ledger, 5 expressions × 2 methods")


if __name__ == "__main__":
    main()
