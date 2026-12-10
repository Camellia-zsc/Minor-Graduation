# -*- coding: utf-8 -*-
"""Cut the Sec. III SINR paragraph out of F. Liu et al. 2022 (PDF page 10,
printed 1737) as a single-column, high-dpi crop, and mark the key sentence with
a highlighter: background tinted, glyphs untouched, stroke stops at text end.

Crop = paragraph lines 1-6 only (no next-section heading); highlight = lines 1-2
("...the SINR plays a key role in that it links to both S&C metrics.").

Writes 评审/preview/round1/assets/sec3_sinr.png
"""
from pathlib import Path
from PIL import Image, ImageOps
import numpy as np

SRC = Path(r"D:\辅修毕设\组会ppt\评审\preview\round1\src\p400\page-0001.png")
OUT = Path(r"D:\辅修毕设\组会ppt\评审\preview\round1\assets\sec3_sinr.png")

# 400 dpi raster of the paper page: right column text x = 1734..3128.
# Paragraph line bands: L1 1286-1336, L2 1350-1388, L3 1413-1463,
# L4 1477-1517, L5 1541-1590, L6 1605-1654, L7 1668-1718.
CROP = (1716, 1270, 3148, 1736)      # lines 1-7, whole paragraph
HILITE = (1284, 1394)                # first sentence only (lines 1-2)
PAD = 16
YELLOW = np.array([255, 236, 120], dtype=np.float32)


def main():
    OUT.parent.mkdir(parents=True, exist_ok=True)
    page = np.array(Image.open(SRC).convert("RGB"))
    x0, y0, x1, y1 = CROP
    crop = page[y0:y1, x0:x1].astype(np.float32)
    gray = crop.mean(axis=2)

    by0, by1 = max(0, HILITE[0] - y0), min(crop.shape[0], HILITE[1] - y0)
    band = gray[by0:by1]
    cols = np.where((band < 150).any(axis=0))[0]
    cx0, cx1 = max(0, cols.min() - 12), min(crop.shape[1], cols.max() + 14)
    sub = crop[by0:by1, cx0:cx1]
    mask = (band[:, cx0:cx1] > 150)[..., None]
    crop[by0:by1, cx0:cx1] = np.where(mask, sub * 0.25 + YELLOW * 0.75, sub)

    out = Image.fromarray(np.clip(crop, 0, 255).astype(np.uint8))
    out = ImageOps.expand(out, border=PAD, fill=(255, 255, 255))
    out.save(OUT)
    print("saved", OUT, out.size, "aspect %.3f" % (out.size[0] / out.size[1]))


if __name__ == "__main__":
    main()


