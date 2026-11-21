#!/usr/bin/env python3
"""Generate the ADV alpha sprites from the v2 originals using isnet-anime."""
import argparse
import json
import os
from pathlib import Path

from PIL import Image

from cutout_rembg import cutout

ROOT = Path(__file__).resolve().parents[2]
PORTRAITS = ROOT / "game/assets/v2/portraits"
OUT = PORTRAITS / "cutout"
REPORT = ROOT / "reports/rc2/run17_verification/cutouts.json"


def sources():
    portraits = sorted(PORTRAITS.glob("C*.png"))
    expressions = sorted((PORTRAITS / "expr_full").glob("C*.png"))
    standard = [path for path in portraits if path.stem.split("_", 1)[1] in {"UNIFORM", "DEFAULT"}]
    important = [path for path in expressions if path.stem.startswith(("C02_", "C05_"))]
    return standard + important + [path for path in expressions if path not in important] + [
        path for path in portraits if path not in standard
    ]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="only inspect generated masks")
    args = parser.parse_args()
    OUT.mkdir(parents=True, exist_ok=True)
    records = []
    for source in sources():
        name = source.relative_to(PORTRAITS)
        target = OUT / name
        issues = []
        record = {"source": str(name), "issues": issues}
        try:
            if not args.check and not target.exists():
                target.parent.mkdir(parents=True, exist_ok=True)
                temporary = target.with_suffix(".tmp")
                cutout(source, temporary, format="PNG")
                os.replace(temporary, target)
            with Image.open(source) as original, Image.open(target) as sprite:
                alpha = sprite.getchannel("A")
                histogram = alpha.histogram()
                total = original.width * original.height
                transparent = sum(histogram[:16]) / total
                opaque = sum(histogram[240:]) / total
                record.update(transparent=round(transparent, 4), opaque=round(opaque, 4))
                if sprite.size != original.size or sprite.mode != "RGBA":
                    issues.append("canvas_or_format")
                if transparent < 0.10 or opaque < 0.10:
                    issues.append("extreme_mask_coverage")
        except (OSError, ValueError, RuntimeError) as error:
            issues.append(str(error))
            print(name, error, flush=True)
        records.append(record)
    REPORT.parent.mkdir(parents=True, exist_ok=True)
    flagged = sum(bool(row["issues"]) for row in records)
    REPORT.write_text(json.dumps({"model": "isnet-anime", "count": len(records),
                                  "flagged": flagged, "items": records}, indent=2) + "\n")
    print(f"Cutouts: {len(records)}; flagged: {flagged}", flush=True)
    return int(flagged > 0)


if __name__ == "__main__":
    raise SystemExit(main())
