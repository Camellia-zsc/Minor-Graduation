# -*- coding: utf-8 -*-
"""Build the Sec. VI screenshot (clock-stability / coherence argument) used on the
new page 6 of the deck: 4-6 text lines, single column, both sentences highlighted.

Writes 评审/preview/round1/assets/sec6_sync.png
"""
from pathlib import Path
from PIL import Image, ImageOps
import numpy as np

SRC = Path(r"D:\辅修毕设\组会ppt\评审\preview\round1\src\p28\page-0001.png")
OUT = Path(r"D:\辅修毕设\组会ppt\评审\preview\round1\assets\sec6_sync.png")

X0, X1 = 268, 1692                     # left-hand text column of p.28, 400 dpi
LINES = [(1347, 1397),                 # As an example, a clock stability ...
         (1411, 1460),                 # may generate a TO of 20 ns ...
         (1475, 1524),                 # a ranging error of 6 m [49]. For typical ...
         (1538, 1588),                 # signal processing across packets/pulses ...
         (1602, 1652),                 # mance will be seriously degraded ...
         (1665, 1715)]                 # of the TO and CFO. To overcome ...
PAD = 16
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
    top, bot = LINES[0][0] - 6, LINES[-1][1] + 6
    crop = page[top:bot, X0:X1].astype(np.float32)
    gray = crop.mean(axis=2)

    # first five lines are fully covered by the two sentences
    for a, b in LINES[:-1]:
        ya, yb = a - top - 4, b - top + 6
        ws = word_runs(page[a:b + 2, X0:X1].mean(axis=2))
        xa, xb = max(0, ws[0][0] - 10), min(crop.shape[1], ws[-1][1] + 10)
        sub = crop[ya:yb, xa:xb]
        mask = (gray[ya:yb, xa:xb] > 150)[..., None]
        crop[ya:yb, xa:xb] = np.where(mask, sub * 0.25 + YELLOW * 0.75, sub)

    # last line: stop right after "CFO." (5th word run)
    a, b = LINES[-1]
    ya, yb = a - top - 4, b - top + 6
    ws = word_runs(page[a:b + 2, X0:X1].mean(axis=2))
    end = min(4, len(ws) - 1)
    xa = max(0, ws[0][0] - 10)
    xb = min(crop.shape[1], ws[end][1] + 6)
    sub = crop[ya:yb, xa:xb]
    mask = (gray[ya:yb, xa:xb] > 150)[..., None]
    crop[ya:yb, xa:xb] = np.where(mask, sub * 0.25 + YELLOW * 0.75, sub)

    out = ImageOps.expand(
        Image.fromarray(np.clip(crop, 0, 255).astype(np.uint8)),
        border=PAD, fill=(255, 255, 255))
    OUT.parent.mkdir(parents=True, exist_ok=True)
    out.save(OUT)
    print("saved", OUT, out.size, "aspect %.3f" % (out.size[0] / out.size[1]))


if __name__ == "__main__":
    main()

