#!/usr/bin/env python3
"""Paper-background portrait -> transparent cutout.
Method: pixels close in color to the paper tone form a mask; only the
components connected to the image border count as background (so the
enclosed white shirt stays opaque). Edge is eroded 1px, feathered, and
decontaminated from the paper color."""
import sys
import numpy as np
from PIL import Image
from scipy import ndimage

def cutout(src_path, dst_path, thresh=42.0):
    im = Image.open(src_path).convert("RGB")
    a = np.asarray(im).astype(np.float32)
    h, w, _ = a.shape
    corners = np.array([a[0,0], a[0,-1], a[-1,0], a[-1,-1], a[5, w//2], a[-5, w//2]])
    paper = np.median(corners, axis=0)
    dist = np.sqrt(((a - paper) ** 2).sum(axis=2))
    # skin protection: pale watercolor skin is pinker than the paper
    # (R-B clearly positive) and must never become background, even where
    # a broken ink outline would let the border flood leak into a limb.
    skin = (a[..., 0] - a[..., 2] > 22) & (a[..., 0] >= a[..., 1])
    light = (dist < thresh) & ~skin
    lab, n = ndimage.label(light)
    border_labels = set(np.unique(np.concatenate([lab[0,:], lab[-1,:], lab[:,0], lab[:,-1]]))) - {0}
    bg = np.isin(lab, list(border_labels))
    alpha = np.where(bg, 0.0, 255.0)
    alpha = ndimage.binary_erosion(alpha > 0, iterations=1).astype(np.float32) * 255.0
    alpha = ndimage.gaussian_filter(alpha, sigma=1.1)
    # decontaminate semi-transparent edge pixels from the paper color
    af = (alpha / 255.0)[..., None]
    rgb = np.where(af > 0.01, np.clip((a - (1 - af) * paper) / np.maximum(af, 0.01), 0, 255), a)
    out = np.dstack([rgb, alpha]).astype(np.uint8)
    Image.fromarray(out, "RGBA").save(dst_path)
    ys, xs = np.where(alpha > 8)
    print(f"{dst_path}: bbox x {xs.min()}-{xs.max()} y {ys.min()}-{ys.max()} of {w}x{h}, opaque {100*(alpha>8).mean():.1f}%")

if __name__ == "__main__":
    cutout(sys.argv[1], sys.argv[2], float(sys.argv[3]) if len(sys.argv) > 3 else 42.0)
