# -*- coding: utf-8 -*-
"""R10: formal page titles, one new page (coherent vs non-coherent combining),
plan page back into a rounded panel, footers renumbered to /08.

Works on the author/reviewer's own deck (no rebuild). Only the listed items change.
"""
import copy
import sys
from pathlib import Path

from pptx import Presentation
from pptx.util import Inches, Pt
from pptx.enum.text import PP_ALIGN, MSO_ANCHOR
from pptx.enum.shapes import MSO_CONNECTOR, MSO_SHAPE

sys.path.insert(0, str(Path(__file__).parent))
from deck_lib import *  # noqa

BASE = Path(r"D:\辅修毕设\组会ppt\评审\work\base_r10.pptx")
OUT = Path(r"D:\辅修毕设\组会ppt\第一次组会汇报_协作通感一体化_R10.pptx")
IMG = Path(r"D:\辅修毕设\组会ppt\评审\preview\round1\assets\sec6_sync.png")

CAP_PT = 12.5
TITLES = [
    "本周目标：任务书研读与主文献初读",
    "技术路线：从单节点基线到多节点联合优化",
    "主文献研读：三个关键结论",
    "性能折中：通信速率与感知检测概率",
]
PLAN_TITLE = "工作计划：文献深化与建模准备"
NEW_TITLE = "协作方式：相干合成与非相干合成"

ROWS = [
    ("合并方式", "复信号同相相加", "功率（包络）相加"),
    ("阵列增益", "∝ N²", "∝ N"),
    ("前提条件", "相位与时频同步、已知 CSI", "无需同步"),
    ("主要风险", "相位误差敏感", "增益上限低"),
]
CAPTION = ["20 ppm 时钟误差 → 1 ms 内 20 ns 定时偏移 →",
           "约 6 m 测距误差，相干处理显著退化。"]
CONCLUSION = ("相干增益高但对同步敏感；先用非相干拿稳健下界，再上相干争取更高增益"
              "——这也是需要确认的建模假设。")


def set_text(shape, text, size=None):
    tf = shape.text_frame
    p = tf.paragraphs[0]
    runs = p.runs
    if not runs:
        r = p.add_run()
        r.font.name = FONT
        r.font.size = Pt(size or 30)
    runs[0].text = text
    for extra in runs[1:]:
        extra._r.getparent().remove(extra._r)
    if size:
        for r in p.runs:
            r.font.size = Pt(size)
            r.font.name = FONT


def clone_slide(prs, src):
    new = prs.slides.add_slide(src.slide_layout)
    for shp in list(new.shapes):
        shp._element.getparent().remove(shp._element)
    for shp in src.shapes:
        new.shapes._spTree.append(copy.deepcopy(shp._element))
    return new


def strip_to_chrome(slide):
    for shp in list(slide.shapes):
        keep = shp.name.startswith("六青原创高端设计") or shp.name in (
            "Rectangle 8", "TextBox 9", "Connector 10", "TextBox 11")
        if not keep:
            shp._element.getparent().remove(shp._element)


def build_new_page(slide):
    # title handled by caller
    # left panel
    rrect(slide, 0.86, 1.95, 5.95, 3.40, fill=WHITE, line="E1E7F0", radius=0.03)
    add_text(slide, 2.50, 2.15, 1.95, 0.26, "相干合成", size=CAP_PT, bold=True,
             color=BLUE_MID, spc=60)
    add_text(slide, 4.55, 2.15, 1.90, 0.26, "非相干合成", size=CAP_PT, bold=True,
             color=BLUE_MID, spc=60)
    ys = (2.55, 3.22, 3.89, 4.56)
    for i, (label, a, b) in enumerate(ROWS):
        y = ys[i]
        add_text(slide, 1.16, y, 1.28, 0.30, label, size=CAP_PT, color=GRAY_MID)
        add_text(slide, 2.50, y - 0.02, 1.95, 0.60, a, size=16.5, color=GRAY, line=1.1)
        add_text(slide, 4.55, y - 0.02, 1.90, 0.60, b, size=16.5, color=GRAY, line=1.1)
        if i < 3:
            hline(slide, 1.16, y + 0.58, 5.29, color="EDF1F7", width=0.75)

    # right: source screenshot + caption
    add_text(slide, 7.10, 2.47, 5.32, 0.24, "Sec. VI", size=CAP_PT, bold=True,
             color=BLUE_MID, spc=60)
    iw = 5.30
    ih = iw * 412.0 / 1456.0
    slide.shapes.add_picture(str(IMG), Inches(7.10), Inches(2.75), Inches(iw), Inches(ih))
    rect(slide, 7.06, 2.71, iw + 0.08, ih + 0.08, fill=None, line="E1E7F0", line_w=0.75)
    add_lines(slide, 7.10, 2.75 + ih + 0.10, iw, 0.52, CAPTION, size=CAP_PT,
              color=GRAY, line=1.35, space_after=0)

    # bottom conclusion bar
    rrect(slide, 0.86, 5.50, 11.61, 0.95, fill=BLUE_TINT, radius=0.10)
    add_text(slide, 1.18, 5.50, 11.0, 0.95, CONCLUSION, size=16, color=BLUE_DK,
             anchor=MSO_ANCHOR.MIDDLE, line=1.35)


def main():
    prs = Presentation(str(BASE))
    slides = prs.slides

    for i, t in enumerate(TITLES):
        slide = slides[i + 1]
        set_text([s for s in slide.shapes if s.name == "TextBox 9"][0], t, size=30)

    # ---- new page cloned from the Fig.12 page, inserted as page 6
    new = clone_slide(prs, slides[4])
    strip_to_chrome(new)
    set_text([s for s in new.shapes if s.name == "TextBox 9"][0], NEW_TITLE, size=30)
    build_new_page(new)
    sldIdLst = prs.slides._sldIdLst
    ids = list(sldIdLst)
    sldIdLst.remove(ids[-1])
    sldIdLst.insert(5, ids[-1])

    # ---- plan page: title + rounded panel behind the two items
    plan = prs.slides[6]
    set_text([s for s in plan.shapes if s.name == "TextBox 9"][0], PLAN_TITLE, size=30)
    for nm, dy in (("TextBox 13", 0.385), ("TextBox 14", 0.385), ("Connector 15", 0.385),
                   ("TextBox 16", 0.385), ("TextBox 17", 0.385)):
        for shp in plan.shapes:
            if shp.name == nm:
                shp.top = int(shp.top + Inches(dy))
    panel = rrect(plan, 0.86, 2.20, 7.34, 4.25, fill=WHITE, line="E1E7F0", radius=0.03)
    plan.shapes._spTree.remove(panel._element)
    plan.shapes._spTree.insert(2, panel._element)

    # ---- footers 02..07 / 08
    for idx in range(1, 7):
        page_no = [s for s in prs.slides[idx].shapes if s.name == "TextBox 11"]
        if page_no:
            set_text(page_no[0], "%02d / 08" % (idx + 1), size=12.5)

    prs.save(str(OUT))
    print("saved", OUT, len(prs.slides), "slides")


if __name__ == "__main__":
    main()



