# -*- coding: utf-8 -*-
"""Re-cut the second source shot on P4 so that equation (12) is included:
crop runs from the top of the display equation through
"...power resources are shared between them."

Only the four text lines of the paragraph are highlighted; the equation stays white.

Writes 评审/preview/round1/assets/sec3_tradeoff_eq.png
"""
from pathlib import Path
from PIL import Image, ImageOps
import numpy as np

SRC = Path(r"D:\辅修毕设\组会ppt\评审\preview\round1\src\p12\page-0001.png")
OUT = Path(r"D:\辅修毕设\组会ppt\评审\preview\round1\assets\sec3_tradeoff_eq.png")

X0, X1 = 1716, 3148
TOP, BOT = 3408, 3918                 # eq block 3416-3614, text 3670-3910
TEXT_LINES = [(3670, 3720), (3733, 3783), (3797, 3847), (3861, 3910)]
PAD = 12
YELLOW = np.array([255, 236, 120], dtype=np.float32)


def word_runs(gray_line):
    ink = (gray_line < 150).any(axis=0)
    runs, s = [], None
    for i, v in enumerate(ink):
        if v and s is None:
            s = i
        elif not v and s is not None:
            runs.append((s, i))
            s = None
    if s is not None:
        runs.append((s, len(ink)))
    merged = []
    for a, b in runs:
        if merged and a - merged[-1][1] < 6:
            merged[-1] = (merged[-1][0], b)
        else:
            merged.append((a, b))
    return merged


def main():
    page = np.array(Image.open(SRC).convert("RGB"))
    crop = page[TOP:BOT, X0:X1].astype(np.float32)
    gray = crop.mean(axis=2)

    for a, b in TEXT_LINES:
        ya, yb = a - TOP - 4, b - TOP + 6
        ws = word_runs(page[a:b + 2, X0:X1].mean(axis=2))
        xa = max(0, ws[0][0] - 10)
        if (a, b) == TEXT_LINES[-1]:      # stop right after "them."
            end = min(1, len(ws) - 1)
            xb = min(crop.shape[1], ws[end][1] + 6)
        else:
            xb = min(crop.shape[1], ws[-1][1] + 10)
        sub = crop[ya:yb, xa:xb]
        mask = (gray[ya:yb, xa:xb] > 150)[..., None]
        crop[ya:yb, xa:xb] = np.where(mask, sub * 0.25 + YELLOW * 0.75, sub)

    out = ImageOps.expand(
        Image.fromarray(np.clip(crop, 0, 255).astype(np.uint8)),
        border=PAD, fill=(255, 255, 255))
    OUT.parent.mkdir(parents=True, exist_ok=True)
    out.save(OUT)
    print("saved", OUT, out.size, "aspect %.4f" % (out.size[0] / out.size[1]))


if __name__ == "__main__":
    main()
