# -*- coding: utf-8 -*-
"""Build the three Sec.-III / Sec.-I source screenshots for page 3 of the deck.

Each shot: single column, 4 text lines, 400 dpi raster of the original PDF page,
white padding, and a highlighter over the sentence that supports the takeaway.
The highlighter stops at the end of the sentence's last word (measured from the
ink profile), so no highlight ever cuts through a word.

    c1  p.5  (Sec. I)   "We define ISAC as a design methodology ... [2]."
    c2  p.12 (Sec. III) "In (12), the sensing metric ... are shared between them."
    c3  p.10 (Sec. III) "In addition ... links to both S&C metrics."
"""
from pathlib import Path
from PIL import Image, ImageOps
import numpy as np

SRC = Path(r"D:\辅修毕设\组会ppt\评审\preview\round1\src")
OUT = Path(r"D:\辅修毕设\组会ppt\评审\preview\round1\assets")
PAD = 16
CROP_H = 280
YELLOW = np.array([255, 236, 120], dtype=np.float32)

SHOTS = [
    dict(name="sec1_define.png", src="p05/page-0001.png", x=(256, 1688),
         lines=[(2507, 2557), (2571, 2621), (2635, 2684), (2699, 2748)],
         hl=[0, 1, 2, 3], end_run=8),
    dict(name="sec3_tradeoff.png", src="p12/page-0001.png", x=(1716, 3148),
         lines=[(3670, 3720), (3733, 3783), (3797, 3847), (3861, 3910)],
         hl=[0, 1, 2, 3], end_run=1),
    dict(name="sec3_sinr.png", src="p400/page-0001.png", x=(1716, 3148),
         lines=[(1286, 1336), (1350, 1388), (1413, 1463), (1477, 1517)],
         hl=[0, 1], end_run=12),
]


def words_x(gray_line, x_off):
    """Ink runs (word boxes) of one text line, as x ranges in page coords."""
    ink = (gray_line < 150).any(axis=0)
    runs, s = [], None
    for i, v in enumerate(ink):
        if v and s is None:
            s = i
        elif not v and s is not None:
            runs.append((s + x_off, i + x_off))
            s = None
    if s is not None:
        runs.append((s + x_off, len(ink) + x_off))
    # merge runs separated by < 6 px (letters/kern)
    merged = []
    for r in runs:
        if merged and r[0] - merged[-1][1] < 6:
            merged[-1] = (merged[-1][0], r[1])
        else:
            merged.append(list(r))
    return [tuple(m) for m in merged]


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    for spec in SHOTS:
        page = np.array(Image.open(SRC / spec["src"]).convert("RGB"))
        x0, x1 = spec["x"]
        top = spec["lines"][0][0] - 6
        bot = spec["lines"][-1][1] + 6
        crop = page[top:bot, x0:x1].astype(np.float32)
        gray = crop.mean(axis=2)
        y0 = top
        ox = -x0
        for idx in spec["hl"]:
            a, b = spec["lines"][idx]
            ya, yb = a - y0 - 4, b - y0 + 6
            line_gray = page[a:b + 2, x0:x1].mean(axis=2)
            ws = words_x(line_gray, 0)
            if idx == spec["hl"][-1]:
                # stop at the end of the run that carries the closing full stop,
                # so the highlight never cuts a word or a sentence
                gi = min(spec["end_run"], len(ws) - 1)
                xa = max(0, ws[0][0] - 10)
                xb = min(crop.shape[1], ws[gi][1] + 6)
            else:
                xa = max(0, ws[0][0] - 10)
                xb = min(crop.shape[1], ws[-1][1] + 10)
            sub = crop[ya:yb, xa:xb]
            mask = (gray[ya:yb, xa:xb] > 150)[..., None]
            crop[ya:yb, xa:xb] = np.where(mask, sub * 0.25 + YELLOW * 0.75, sub)
        out = ImageOps.expand(
            Image.fromarray(np.clip(crop, 0, 255).astype(np.uint8)),
            border=PAD, fill=(255, 255, 255))
        # centre on a fixed canvas so all three shots are the same size
        canvas = Image.new("RGB", (1464, 312), (255, 255, 255))
        canvas.paste(out, ((1464 - out.width) // 2, (312 - out.height) // 2))
        canvas.save(OUT / spec["name"])
        print(spec["name"], canvas.size, "aspect %.3f" % (canvas.size[0] / canvas.size[1]))


if __name__ == "__main__":
    main()





