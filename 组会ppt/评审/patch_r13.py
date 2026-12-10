# -*- coding: utf-8 -*-
"""R13: delete the "coherence / non-coherence" page and insert a 背景 page as
page 4. Everything the author edited (P4 layout, P5 wording, P6 bar, Sec. II
label, ...) is left exactly as it is; only the two operations plus the page
numbers change.

base: 评审/work/base_r13.pptx (copy of the author's 23:12 file)
out : 组会ppt/第一次组会汇报_协作通感一体化_R13.pptx
"""
import copy
import sys
from pathlib import Path

from pptx import Presentation
from pptx.util import Inches, Pt
from pptx.enum.text import PP_ALIGN, MSO_ANCHOR
from pptx.enum.shapes import MSO_SHAPE
from pptx.dml.color import RGBColor

sys.path.insert(0, str(Path(__file__).parent))
from deck_lib import *  # noqa

BASE = Path(r"D:\辅修毕设\组会ppt\评审\work\base_r13.pptx")
OUT = Path(r"D:\辅修毕设\组会ppt\第一次组会汇报_协作通感一体化_R13.pptx")
FIG3 = Path(r"D:\辅修毕设\组会ppt\评审\preview\round1\assets\fig3_framework.png")

TITLE = "背景：ISAC 的由来与价值"
POINTS = [
    ("定义", "把感知与通信做进同一系统，共用频谱、波形与硬件，一体化设计"),
    ("动因", "频谱紧张、通感射频硬件高度相似、6G 把感知列为原生能力"),
    ("两类增益", "融合增益（共享资源、少建一套）＋ 协同增益（感知辅助通信、通信辅助感知）"),
    ("应用", "感知即服务、车联网 V2X、智能家居与工业物联网、遥感与环境监测"),
]
CAPTION = "Liu et al. 2022, Fig. 3：ISAC 框架与全文结构"
CONCLUSION = "本课题落在“多节点协作 + 通信感知联合波束设计”这一支。"

KEEP = ("Rectangle 8", "TextBox 9", "Connector 10", "TextBox 11")


def clone_slide(prs, src):
    new = prs.slides.add_slide(src.slide_layout)
    for shp in list(new.shapes):
        shp._element.getparent().remove(shp._element)
    for shp in src.shapes:
        new.shapes._spTree.append(copy.deepcopy(shp._element))
    return new


def strip_to_chrome(slide):
    for shp in list(slide.shapes):
        if shp.name.startswith("六青原创高端设计") or shp.name in KEEP:
            continue
        shp._element.getparent().remove(shp._element)


def set_title(slide, text):
    for shp in slide.shapes:
        if shp.name == "TextBox 9":
            p = shp.text_frame.paragraphs[0]
            p.runs[0].text = text
            for extra in p.runs[1:]:
                extra._r.getparent().remove(extra._r)


def set_page_no(slide, text):
    for shp in slide.shapes:
        if shp.name == "TextBox 11":
            p = shp.text_frame.paragraphs[0]
            p.runs[0].text = text


def build_bg_page(slide):
    # left panel with four labelled points
    rrect(slide, 0.86, 1.95, 5.60, 3.55, fill=WHITE, line="E1E7F0", radius=0.03)
    ys = (2.04, 2.92, 3.80, 4.68)
    for i, (label, body) in enumerate(POINTS):
        box = textbox(slide, 1.16, ys[i], 5.00, 0.80)
        tf = box.text_frame
        p = para(tf, first=True, line=1.0)
        run(p, label, size=12.5, bold=True, color=BLUE_MID, spc=60)
        p2 = para(tf, line=1.18)
        run(p2, body, size=16.5, color=GRAY)
        if i < 3:
            hline(slide, 1.16, ys[i] + 0.82, 4.98, color="E4E9F1", width=0.75)

    # right: Fig. 3 + caption
    iw = 5.73
    ih = iw * 1134.0 / 2700.0
    iy = 2.30
    slide.shapes.add_picture(str(FIG3), Inches(6.72), Inches(iy), Inches(iw), Inches(ih))
    rect(slide, 6.68, iy - 0.04, iw + 0.08, ih + 0.08, fill=None, line="E1E7F0", line_w=0.75)
    add_text(slide, 6.72, iy + ih + 0.08, iw, 0.26, CAPTION, size=12.5, color=GRAY)

    # bottom conclusion
    rrect(slide, 0.86, 5.62, 11.61, 0.83, fill=BLUE_TINT, radius=0.10)
    add_text(slide, 1.18, 5.62, 11.0, 0.83, CONCLUSION, size=16, color=BLUE_DK,
             anchor=MSO_ANCHOR.MIDDLE)


def main():
    prs = Presentation(str(BASE))
    sldIdLst = prs.slides._sldIdLst
    ids = list(sldIdLst)

    # 1) clone the route page FIRST (so its part name is unique), then delete
    new = clone_slide(prs, prs.slides[2])
    strip_to_chrome(new)
    set_title(new, TITLE)
    build_bg_page(new)

    # 2) drop the 6th slide (coherence / non-coherence)
    rId = ids[5].get("{http://schemas.openxmlformats.org/officeDocument/2006/relationships}id")
    prs.part.drop_rel(rId)
    sldIdLst.remove(ids[5])

    # 3) move the clone to position 4 (index 3)
    ids = list(sldIdLst)
    sldIdLst.remove(ids[-1])
    sldIdLst.insert(3, ids[-1])

    # 3) renumber footers 02..07
    for idx in range(1, 7):
        set_page_no(prs.slides[idx], "%02d / 08" % (idx + 1))

    prs.save(str(OUT))
    print("saved", OUT, len(prs.slides), "slides")


if __name__ == "__main__":
    main()



