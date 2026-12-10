# -*- coding: utf-8 -*-
"""Crop Fig. 3 (ISAC framework & paper structure) from p.5 of the paper.

Writes 评审/preview/round1/assets/fig3_framework.png
"""
from pathlib import Path
from PIL import Image, ImageOps

SRC = Path(r"D:\辅修毕设\组会ppt\评审\preview\round1\src\p05\page-0001.png")
OUT = Path(r"D:\辅修毕设\组会ppt\评审\preview\round1\assets\fig3_framework.png")

BOX = (352, 330, 3032, 1444)          # dashed frame of Fig. 3 only (caption excluded)
PAD = 10


def main():
    im = Image.open(SRC).convert("RGB").crop(BOX)
    im = ImageOps.expand(im, border=PAD, fill=(255, 255, 255))
    OUT.parent.mkdir(parents=True, exist_ok=True)
    im.save(OUT)
    print("saved", OUT, im.size, "aspect %.4f" % (im.size[0] / im.size[1]))


if __name__ == "__main__":
    main()
