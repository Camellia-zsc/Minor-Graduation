# -*- coding: utf-8 -*-
"""Group-meeting deck, round 4: "了解到的内容 -> 初步设想 -> 计划".

Structure (7 pages):
  1 cover
  2 本周目标        two items only: task book + first reading of the main paper
  3 了解到什么      three takeaways + a highlighted screenshot of the source
  4 折中怎么量化    metrics + Fig.12 + a two-sentence reading + first idea
  5 五步路线        task book -> my own implementation order
  6 计划            four steps in order, no dates
  7 closing

Hard rules kept from earlier rounds: 7 pages, no speaker notes, nothing below
12pt, 微软雅黑 only, nothing outside the canvas or overlapping, content blocks
end at 6.45/6.50, accent bars inset 0.14 under a 0.10 absolute corner radius.
"""
import copy
import sys
from pathlib import Path

from pptx import Presentation
from pptx.util import Inches, Pt
from pptx.enum.text import PP_ALIGN, MSO_ANCHOR

sys.path.insert(0, str(Path(__file__).parent))
from deck_lib import *  # noqa

ROOT = Path(r"D:\辅修毕设\组会ppt")
TEMPLATE = ROOT / "辅修组会.pptx"
FIG12 = ROOT / "build" / "fig12.png"
ASSETS = ROOT / "评审" / "preview" / "round1" / "assets"
IMG_C1 = ASSETS / "sec1_define.png"
IMG_C2 = ASSETS / "sec3_tradeoff.png"
IMG_C3 = ASSETS / "sec3_sinr.png"
OUT = ROOT / "评审" / "preview" / "round1" / "deck_r7.pptx"

W, H = 13.333, 7.5
LM, RM = 0.86, 12.47
CW = RM - LM

# template nav tabs -> the three parts the author wants on screen
NAV_MAP = {"工作目标": "本周目标", "具体工作": "具体工作", "后续规划": "计划"}
TAB_X = {"本周目标": 3.56, "具体工作": 5.91, "计划": 8.26}

TITLE_PT = 30.0
CARD_PT = 20.0
BODY_PT = 17.0
CAP_PT = 12.5

CARD_R = 0.10        # absolute corner radius so the accent bar can clear it
ACCENT_INSET = 0.14


# ------------------------------------------------------------------ framework
def clone_slide(prs, src):
    new = prs.slides.add_slide(src.slide_layout)
    for shp in list(new.shapes):
        shp._element.getparent().remove(shp._element)
    for shp in src.shapes:
        new.shapes._spTree.append(copy.deepcopy(shp._element))
    return new


def page_frame(slide, num, title):
    rect(slide, 0.64, 1.16, 0.075, 0.46, fill=BLUE)
    add_text(slide, LM, 1.09, RM - LM - 0.05, 0.62, title, size=TITLE_PT,
             bold=True, color=BLUE_DK, line=1.0)
    hline(slide, LM, 6.90, CW, color="E4E9F1", width=0.9)
    add_text(slide, 10.90, 6.96, RM - 10.90, 0.26, "%02d / 07" % num,
             size=CAP_PT, color=GRAY_MID, align=PP_ALIGN.RIGHT)


def set_active_tab(slide, active):
    """Rename the template tabs to the new three parts and highlight one."""
    tab = None
    labels = {}
    for shp in slide.shapes:
        if shp.shape_type == 5 and shp.name == "六青原创高端设计":
            tab = shp
        elif shp.has_text_frame:
            t = shp.text_frame.text.strip()
            if t in NAV_MAP or t in NAV_MAP.values():
                labels[t] = shp
    for old, new in NAV_MAP.items():
        if old in labels:
            shp = labels[old]
            p = shp.text_frame.paragraphs[0]
            if p.runs:
                p.runs[0].text = new
                for extra in p.runs[1:]:
                    extra._r.getparent().remove(extra._r)
            labels[new] = shp
    if tab is not None:
        tab.left = Inches(TAB_X[active])
    for name, shp in labels.items():
        centre = shp.left + shp.width / 2
        shp.width = Inches(1.98)
        shp.left = int(centre - Inches(0.99))
        tf = shp.text_frame
        tf.word_wrap = False
        tf.auto_size = None
        tf.margin_left = 0
        tf.margin_right = 0
        p = tf.paragraphs[0]
        for r in p.runs:
            r.font.name = FONT
            rPr = r.font._rPr
            for t in ("ea", "cs"):
                el = rPr.find("{%s}%s" % (A_NS, t))
                if el is not None:
                    el.set("typeface", FONT)
        col = WHITE if name == active else "595959"
        for r in p.runs:
            r.font.color.rgb = rgb(col)


def row_card(slide, x, y, w, h, accent=BLUE, fill=WHITE):
    """Rounded card + left accent bar that never pokes out of the rounded corner."""
    rrect(slide, x, y, w, h, fill=fill, line="E1E7F0", radius=CARD_R / min(w, h))
    rect(slide, x, y + ACCENT_INSET, 0.062, h - 2 * ACCENT_INSET, fill=accent)


# ------------------------------------------------------------------ p2 goals
def slide_goals(slide):
    set_active_tab(slide, "本周目标")
    page_frame(slide, 2, "本周目标：先把任务书和综述读通")

    rows = [
        ("01", "毕设要求", "多节点协作下的通信感知联合波束成形（7 项任务、3 项提交物）", BLUE),
        ("02", "文献阅读", "Liu et al. 2022 综述——为什么做、难在哪、怎么量化", BLUE_MID),
    ]
    y = 2.30
    for num, head, body, accent in rows:
        row_card(slide, LM, y, CW, 1.58, accent=accent)
        add_text(slide, LM + 0.40, y, 0.80, 1.58, num, size=22, bold=True,
                 color=BLUE_MID, anchor=MSO_ANCHOR.MIDDLE)
        add_text(slide, LM + 1.34, y + 0.34, 4.20, 0.42, head, size=CARD_PT, bold=True,
                 color=BLUE_DK, anchor=MSO_ANCHOR.MIDDLE)
        add_text(slide, LM + 1.34, y + 0.82, CW - 1.80, 0.36, body, size=16,
                 color=GRAY, anchor=MSO_ANCHOR.MIDDLE)
        y += 1.68

    # how the two connect: task book items 1-2 now, items 3-6 later
    rrect(slide, LM, 5.68, CW, 0.77, fill=BLUE_TINT, radius=0.10)
    add_text(slide, LM + 0.34, 5.68, CW - 0.64, 0.77,
             "本周对应任务书第 1–2 项（读综述、补基础理论）；第 3–6 项要靠文中“折中 / 协作”两节落地。",
             size=16, color=BLUE_DK, anchor=MSO_ANCHOR.MIDDLE)


# ------------------------------------------------------------------ p3 takeaways
def slide_takeaways(slide):
    set_active_tab(slide, "具体工作")
    page_frame(slide, 3, "读综述读出的三件事：为什么做、难在哪、怎么量化")

    rows = [
        ("结论 1", "Sec. I", "为什么现在做", "频谱紧、硬件可复用", IMG_C1),
        ("结论 2", "Sec. III", "难在哪：折中绕不开", "共用功率与空间自由度", IMG_C2),
        ("结论 3", "Sec. III", "怎么量化", "SINR 同时连两类指标", IMG_C3),
    ]
    iw = 5.60
    ih = iw * 312.0 / 1464.0
    y = 1.95
    for tag, sec, head, body, img in rows:
        add_text(slide, LM + 0.12, y + 0.04, 2.60, 0.24, "%s · %s" % (tag, sec),
                 size=CAP_PT, bold=True, color=BLUE_MID, spc=60)
        add_text(slide, LM + 0.12, y + 0.30, 4.90, 0.40, head, size=CARD_PT - 1,
                 bold=True, color=BLUE_DK, line=1.15)
        add_text(slide, LM + 0.12, y + 0.76, 4.90, 0.32, body, size=BODY_PT, color=GRAY)
        ix, iy = 6.85, y + 0.05
        slide.shapes.add_picture(str(img), Inches(ix), Inches(iy), Inches(iw), Inches(ih))
        rect(slide, ix - 0.04, iy - 0.04, iw + 0.08, ih + 0.08, fill=None, line="E1E7F0",
             line_w=0.75)
        y += 1.35

    # full reference at the bottom (outside the 220-char density budget)
    add_lines(slide, LM, 6.18, CW, 0.27,
              ["F. Liu, et al. Integrated Sensing and Communications: "
               "Toward Dual-Functional Wireless Networks for 6G and Beyond. "
               "IEEE JSAC, 40(6), 2022."], size=12.5, color=GRAY, line=1.0)


# ------------------------------------------------------------------ p4 metrics + fig
SUB = {"size": 13, "baseline": -25000}


def slide_tradeoff(slide):
    set_active_tab(slide, "具体工作")
    page_frame(slide, 4, "折中必须量化：通信看速率，感知看检测")

    cx, cy, cw, ch = LM, 1.99, 5.24, 2.51
    row_card(slide, cx, cy, cw, ch)
    add_text(slide, cx + 0.36, cy + 0.26, 2.4, 0.34, "通信侧", size=CARD_PT, bold=True,
             color=BLUE)
    add_lines(slide, cx + 0.36, cy + 0.72, cw - 0.70, 0.62,
              ["可达速率 · 频谱效率 · BER"], size=BODY_PT, color=GRAY, line=1.3)
    hline(slide, cx + 0.36, cy + 1.26, cw - 0.76, color="E1E7F0", width=0.75)
    add_text(slide, cx + 0.36, cy + 1.42, 2.4, 0.34, "感知侧", size=CARD_PT, bold=True,
             color=ORANGE)
    add_lines(slide, cx + 0.36, cy + 1.88, cw - 0.70, 0.62,
              [[("检测概率 P", {}), ("D", SUB), (" · 测距测角 RMSE", {})]],
              size=BODY_PT, color=GRAY, line=1.3)

    # how to read the figure: two short sentences at 15pt
    add_lines(slide, cx + 0.36, 4.72, cw - 0.52, 0.60,
              ["横轴是可达到速率，纵轴是检测概率。曲线上每点是一次联合设计，"
               "两端各是只照顾一方的极端。"],
              size=15, color=GRAY, line=1.45)

    # first idea (was "my model"), one sentence in the dark band
    rrect(slide, cx, 5.55, cw, 0.90, fill=BLUE_DK, radius=0.10)
    add_text(slide, cx + 0.34, 5.55, cw - 0.64, 0.90,
             "初步设想：在总功率约束下同时最大化通信与感知的满意度。",
             size=BODY_PT, bold=False, color=WHITE, anchor=MSO_ANCHOR.MIDDLE, line=1.35)

    # right: Fig. 12, 6.00in wide, caption on one line, bottom edge at 6.45
    fw = 6.00
    fh = fw * 683.0 / 997.0
    fx, fy = 6.42, 1.99
    slide.shapes.add_picture(str(FIG12), Inches(fx), Inches(fy), Inches(fw), Inches(fh))
    rect(slide, fx - 0.05, fy - 0.05, fw + 0.10, fh + 0.10, fill=None, line="E1E7F0",
         line_w=0.75)
    add_lines(slide, fx - 0.02, fy + fh + 0.09, fw - 0.02, 0.26,
              [[("Liu et al. 2022, Fig. 12：速率–检测折中曲线（N", {}), ("t", SUB),
                ("=16，P", {}), ("FA", SUB), ("=1e−7）", {})]],
              size=CAP_PT, color=GRAY, line=1.0)


# ------------------------------------------------------------------ p5 route
def slide_route(slide):
    set_active_tab(slide, "具体工作")
    page_frame(slide, 5, "把任务书翻译成我自己的五步实现路线")

    steps = [
        ("S1", "单节点基线", "导向矢量 → 方向图 → BER–SNR 曲线"),
        ("S2", "波束基线", "MRT / ZF，先有可比的下界"),
        ("S3", "多节点非相干合并", "看空间分集与布局带来的增益"),
        ("S4", "相干协作 + 联合优化", "相位对齐、功率与权重扫描"),
        ("S5", "变量扫描出图", "节点数、SNR、方位、相位误差"),
    ]
    px, py, pw, ph = LM, 2.14, CW, 4.36
    rrect(slide, px, py, pw, ph, fill=WHITE, line="E1E7F0", radius=0.03)
    rh = 0.76
    y = py + 0.22
    for i, (sid, head, body) in enumerate(steps):
        add_text(slide, px + 0.42, y, 0.66, rh, sid, size=CAP_PT + 0.5, bold=True,
                 color=BLUE_MID, anchor=MSO_ANCHOR.MIDDLE)
        add_text(slide, px + 1.12, y, 3.06, rh, head, size=CARD_PT - 1, bold=True,
                 color=BLUE_DK, anchor=MSO_ANCHOR.MIDDLE)
        add_text(slide, px + 4.35, y, pw - 4.75, rh, body, size=BODY_PT - 0.5,
                 color=GRAY, anchor=MSO_ANCHOR.MIDDLE)
        if i < 4:
            hline(slide, px + 0.42, y + rh, pw - 0.84, color="EDF1F7", width=0.75)
        y += rh + 0.05


# ------------------------------------------------------------------ p6 plan
def slide_plan(slide):
    set_active_tab(slide, "计划")
    page_frame(slide, 6, "计划：先把文献读通，再谈建模")

    plan = [
        "继续精读 Liu et al. 2022 剩余章节",
        "再读 2–3 篇相关综述：Cell-free、硬件、频谱共享",
        "边读边记：每篇一页要点卡片，术语补齐",
        "暂不跑仿真，文献读通再定模型",
    ]
    px, py, pw, ph = LM, 2.20, 7.34, 4.25
    rrect(slide, px, py, pw, ph, fill=WHITE, line="E1E7F0", radius=0.03)
    rh, step = 0.92, 0.96
    y = py + 0.24
    for i, text in enumerate(plan):
        add_text(slide, px + 0.38, y, 0.52, rh, "%02d" % (i + 1), size=CAP_PT,
                 bold=True, color=BLUE_MID, anchor=MSO_ANCHOR.MIDDLE)
        add_text(slide, px + 1.02, y, pw - 1.38, rh, text, size=16.5, color=GRAY,
                 anchor=MSO_ANCHOR.MIDDLE)
        if i < 3:
            hline(slide, px + 0.38, y + rh, pw - 0.76, color="EDF1F7", width=0.75)
        y += step

    # right column: next paper to read
    rx, rw = 8.52, 3.95
    row_card(slide, rx, 2.20, rw, 1.80)
    box = textbox(slide, rx + 0.34, 2.20, rw - 0.62, 1.80, anchor=MSO_ANCHOR.MIDDLE)
    tf = box.text_frame
    run(para(tf, first=True, line=1.0), "下一篇精读", size=CAP_PT, bold=True,
        color=BLUE_MID, spc=80)
    run(para(tf, space_before=13, line=1.45), "方志玉 2026 · Cell-free", size=BODY_PT,
        color=GRAY)
    run(para(tf, line=1.45), "满意度最大化 + SOCP", size=BODY_PT, color=GRAY)

    # right column: two open questions
    row_card(slide, rx, 4.25, rw, 2.20, accent=ORANGE)
    box = textbox(slide, rx + 0.34, 4.25, rw - 0.62, 2.20, anchor=MSO_ANCHOR.MIDDLE)
    tf = box.text_frame
    run(para(tf, first=True, line=1.0), "待确认", size=CAP_PT, bold=True, color=ORANGE,
        spc=80)
    p = para(tf, space_before=10, line=1.62)
    run(p, "感知指标取 P", size=16.5, color=GRAY)
    run(p, "D", size=13, color=GRAY, baseline=-25000)
    run(p, " 还是 CRLB？", size=16.5, color=GRAY)
    p = para(tf, line=1.62)
    run(p, "协作按相干还是非相干建模？", size=16.5, color=GRAY)


# ------------------------------------------------------------------ cover / end
def fix_meta_box(slide, reporter_x):
    """Report-date box must not wrap, and the reporter text must clear its icon."""
    for shp in slide.shapes:
        if not shp.has_text_frame:
            continue
        txt = shp.text_frame.text
        if "汇报时间" in txt:
            shp.width = Inches(2.7)
            tf = shp.text_frame
            tf.word_wrap = False
            tf.auto_size = None
            tf.margin_left = 0
            tf.margin_right = 0
        elif "汇报人" in txt:
            shp.left = Inches(reporter_x)


def edit_cover(slide):
    fix_meta_box(slide, 4.02)
    add_text(slide, 0.88, 3.68, 11.64, 0.40,
             "协作通感一体化系统通信感知联合波束成形设计", size=17.5, color="E6EEFA",
             align=PP_ALIGN.CENTER, spc=60)
    add_text(slide, 0.88, 4.16, 11.64, 0.30,
             "主文献：Liu et al., IEEE JSAC 2022", size=13.5, color="CFE0F2",
             align=PP_ALIGN.CENTER)


def strip_notes(prs):
    """Remove every notesSlide part so no speaker notes survive."""
    for slide in prs.slides:
        part = slide.part
        for rId, rel in list(part.rels.items()):
            if rel.reltype.endswith("/notesSlide"):
                part.drop_rel(rId)


def scrub_fonts(path):
    """Rewrite leftover template typefaces so nothing can fall back."""
    import os
    import zipfile
    tmp = str(path) + ".tmp"
    with zipfile.ZipFile(str(path)) as zin, \
            zipfile.ZipFile(tmp, "w", zipfile.ZIP_DEFLATED) as zout:
        for item in zin.infolist():
            data = zin.read(item.filename)
            if item.filename.endswith(".xml"):
                txt = data.decode("utf-8")
                for bad in ("OPPOSans R", "思源黑体 CN Bold"):
                    txt = txt.replace(bad, FONT)
                data = txt.encode("utf-8")
            zout.writestr(item, data)
    os.replace(tmp, str(path))


def main():
    prs = Presentation(str(TEMPLATE))

    cover = prs.slides[0]
    nav_src = prs.slides[1]
    closing = prs.slides[4]

    for _ in range(5):
        clone_slide(prs, nav_src)

    sldIdLst = prs.slides._sldIdLst
    for idx in (3, 2, 1):
        rId = sldIdLst[idx].get(
            "{http://schemas.openxmlformats.org/officeDocument/2006/relationships}id")
        prs.part.drop_rel(rId)
        sldIdLst.remove(sldIdLst[idx])

    ids = list(sldIdLst)
    closing_id = ids[1]
    new_ids = [ids[0]] + ids[2:] + [closing_id]
    for el in ids:
        sldIdLst.remove(el)
    for el in new_ids:
        sldIdLst.append(el)

    edit_cover(cover)
    fix_meta_box(closing, 3.92)
    slide_goals(prs.slides[1])
    slide_takeaways(prs.slides[2])
    slide_tradeoff(prs.slides[3])
    slide_route(prs.slides[4])
    slide_plan(prs.slides[5])

    strip_notes(prs)
    OUT.parent.mkdir(parents=True, exist_ok=True)
    prs.save(str(OUT))
    scrub_fonts(OUT)
    print("saved", OUT, len(prs.slides._sldIdLst), "slides")


if __name__ == "__main__":
    main()







