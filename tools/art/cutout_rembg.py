#!/usr/bin/env python3
"""Portrait cutout via rembg isnet-anime (anime-tuned segmentation).
Run with the tools venv python (rembg lives there):
  ~/workspace/.venv-tools/bin/python tools/art/cutout_rembg.py SRC DST
Keeps the source canvas size; writes RGBA PNG."""
import sys
from rembg import remove, new_session
from PIL import Image

_session = None
def cutout(src, dst, **save_options):
    global _session
    if _session is None:
        _session = new_session("isnet-anime")
    out = remove(Image.open(src).convert("RGB"), session=_session)
    out.save(dst, **save_options)
    print("wrote", dst)

if __name__ == "__main__":
    cutout(sys.argv[1], sys.argv[2])
