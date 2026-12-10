# -*- coding: utf-8 -*-
"""R11: (1) P4 shot #2 re-cut to include Eq. (12) -> the three rows are re-flowed
so nothing overlaps and the content bottom stays at 6.45; (2) Chinese full names
added in place for BER / SNR / MRT / ZF / SINR / RMSE / CSI / CRLB / SOCP / CRB.

Works on 评审/work/base_r11.pptx (a copy of the author's file); the official file
is never touched.
"""
from pathlib import Path

from pptx import Presentation
from pptx.util import Inches, Pt
from pptx.enum.text import PP_ALIGN, MSO_ANCHOR
from pptx.dml.color import RGBColor

BASE = Path(r"D:\辅修毕设\组会ppt\评审\work\base_r11.pptx")
OUT = Path(r"D:\辅修毕设\组会ppt\第一次组会汇报_协作通感一体化_R11.pptx")
IMG_EQ = Path(r"D:\辅修毕设\组会ppt\评审\preview\round1\assets\sec3_tradeoff_eq.png")

FONT = "微软雅黑"
PIC_W = 4.03

# P4 vertical plan (inches)
Y1 = 1.95
H1 = PIC_W / 4.692            # shots 1 and 3 keep the 4.692 aspect
H2 = PIC_W / 2.7266           # shot 2 now carries Eq. (12)
T1, T2, T3 = 0.48, 0.48, 0.26  # translation heights (2, 2, 1 lines)


def by_name(slide):
    return {sh.name: sh for sh in slide.shapes}


def set_single(slide, name, text):
    sh = by_name(slide)[name]
    p = sh.text_frame.paragraphs[0]
    p.runs[0].text = text
    for extra in p.runs[1:]:
        extra._r.getparent().remove(extra._r)


def rebuild_para(shape, idx, parts, default_size=None):
    """Replace paragraph `idx` with runs [(text, opts)], keeping the old style."""
    p = shape.text_frame.paragraphs[idx]
    old = p.runs[0] if p.runs else None
    name = old.font.name if old is not None else FONT
    size = old.font.size if old is not None else Pt(default_size or 16.5)
    color = None
    bold = None
    if old is not None:
        bold = old.font.bold
        try:
            color = old.font.color.rgb
        except Exception:
            color = None
    for r in list(p.runs):
        r._r.getparent().remove(r._r)
    for text, opts in parts:
        r = p.add_run()
        r.text = text
        r.font.name = name
        r.font.size = Pt(opts.get("size", size.pt))
        r.font.bold = bold
        if color is not None:
            r.font.color.rgb = color
        if opts.get("sub"):
            r.font._rPr.set("baseline", "-25000")


def main():
    prs = Presentation(str(BASE))

    # ---------------- P3 route: BER / SNR / MRT / ZF full names
    s = prs.slides[2]
    set_single(s, "TextBox 15", "导向矢量 → 方向图 → 误比特率 BER–信噪比 SNR 曲线")
    set_single(s, "TextBox 19", "最大比传输 MRT / 迫零 ZF，先有可比的下界")
    set_single(s, "TextBox 31", "节点数 / 信噪比 SNR / 方位 / 相位误差 → 性能曲线")

    # ---------------- P4 conclusions: SINR full name + re-flow the three rows
    s = prs.slides[3]
    sh = by_name(s)
    set_single(s, "TextBox 24", "信干噪比 SINR 同时连两类指标")

    pics = ["Picture 15", "Picture 20", "Picture 25"]
    frames = ["Rectangle 16", "Rectangle 21", "Rectangle 26"]
    trans = ["TextBox 28", "TextBox 29", "TextBox 30"]
    labels = ["TextBox 12", "TextBox 17", "TextBox 22"]
    titles = ["TextBox 13", "TextBox 18", "TextBox 23"]
    bodies = ["TextBox 14", "TextBox 19", "TextBox 24"]

    # shot 2 gets the new image (same width, taller): replace the old picture
    old2 = sh[pics[1]]
    left, top = old2.left, old2.top
    old2._element.getparent().remove(old2._element)
    new_pic = s.shapes.add_picture(str(IMG_EQ), left, top,
                                   Inches(PIC_W), Inches(H2))

    ys, hs = [], []
    y = Y1
    for i in range(3):
        h = H2 if i == 1 else H1
        ys.append(y)
        hs.append(h)
        y += h + 0.02 + (T1, T2, T3)[i] + 0.01

    for i in range(3):
        if i == 1:
            new_pic.left, new_pic.top = Inches(7.76), Inches(ys[i])
            new_pic.width, new_pic.height = Inches(PIC_W), Inches(hs[i])
        else:
            p = sh[pics[i]]
            p.left, p.top = Inches(7.76), Inches(ys[i])
            p.width, p.height = Inches(PIC_W), Inches(hs[i])
        f = sh[frames[i]]
        f.left, f.top = Inches(7.72), Inches(ys[i] - 0.01)
        f.width, f.height = Inches(PIC_W + 0.04), Inches(hs[i] + 0.02)
        t = sh[trans[i]]
        t.left, t.top = Inches(7.76), Inches(ys[i] + hs[i] + 0.02)
        t.width = Inches(PIC_W)
        t.height = Inches((T1, T2, T3)[i])
        lb = sh[labels[i]]
        lb.top = Inches(ys[i] + 0.04)
        ti = sh[titles[i]]
        ti.top = Inches(ys[i] + 0.30)
        bd = sh[bodies[i]]
        bd.top = Inches(ys[i] + 0.76)

    # T3 becomes one line
    t3 = sh[trans[2]]
    tf = t3.text_frame
    for extra in list(tf.paragraphs[1:]):
        extra._p.getparent().remove(extra._p)
    rebuild_para(t3, 0, [("SINR 起关键作用：它同时连接通信与感知两类指标。", {})])

    # ---------------- P5 metrics page: RMSE / BER / N_t / P_FA
    s = prs.slides[4]
    sh = by_name(s)
    p = sh["TextBox 15"].text_frame.paragraphs[0]
    p.runs[1].text = "误比特率 "
    rebuild_para(sh["TextBox 18"], 0,
                 [("检测概率 P", {}), ("D", {"sub": True, "size": 13}),
                  (" · 测距测角误差 RMSE（均方根误差）", {})])
    cap = sh["TextBox 24"]
    tf = cap.text_frame
    for extra in list(tf.paragraphs[1:]):
        extra._p.getparent().remove(extra._p)
    rebuild_para(cap, 0, [("Liu et al. 2022, Fig. 12：速率–检测折中曲线", {})])
    p2 = tf.add_paragraph()
    p2.alignment = PP_ALIGN.LEFT
    p2.line_spacing = 1.0
    for text, opts in [("（N", {}), ("t", {"sub": True, "size": 13}), ("=16 阵元，P", {}),
                       ("FA", {"sub": True, "size": 13}), ("=1e−7 虚警概率）", {})]:
        r = p2.add_run()
        r.text = text
        r.font.name = FONT
        r.font.size = Pt(opts.get("size", 12.5))
        r.font.color.rgb = RGBColor.from_string("40474F")
        if opts.get("sub"):
            r.font._rPr.set("baseline", "-25000")
    cap.top = Inches(6.14)
    cap.height = Inches(0.46)

    # ---------------- P6 coherence page: CSI full name + column re-balance
    s = prs.slides[5]
    sh = by_name(s)
    csi = sh["TextBox 24"]
    tf = csi.text_frame
    rebuild_para(csi, 0, [("相位与时频同步、", {})])
    p2 = tf.add_paragraph()
    p2.alignment = PP_ALIGN.LEFT
    p2.line_spacing = 1.1
    r = p2.add_run()
    r.text = "已知信道状态信息 CSI"
    r.font.name = FONT
    r.font.size = Pt(16.5)
    r.font.color.rgb = RGBColor.from_string("40474F")
    for nm in ("TextBox 15", "TextBox 19", "TextBox 23", "TextBox 27"):
        sh[nm].width = Inches(0.95)
    for nm in ("TextBox 13", "TextBox 16", "TextBox 20", "TextBox 24", "TextBox 28"):
        sh[nm].left = Inches(2.15)
        sh[nm].width = Inches(2.35)
    for nm in ("TextBox 14", "TextBox 17", "TextBox 21", "TextBox 25", "TextBox 29"):
        sh[nm].left = Inches(4.55)
        sh[nm].width = Inches(1.95)
    # caption: 3 lines with the expanded ppm
    cap = sh["TextBox 33"]
    tf = cap.text_frame
    for extra in list(tf.paragraphs[1:]):
        extra._p.getparent().remove(extra._p)
    rebuild_para(cap, 0, [("20 ppm（百万分之二十）时钟误差 →", {})])
    for line in ("1 ms 内 20 ns 定时偏移 → 约 6 m 测距误差，", "相干处理显著退化。"):
        pp = tf.add_paragraph()
        pp.alignment = PP_ALIGN.LEFT
        pp.line_spacing = 1.35
        r = pp.add_run()
        r.text = line
        r.font.name = FONT
        r.font.size = Pt(12.5)
        r.font.color.rgb = RGBColor.from_string("40474F")
    cap.height = Inches(0.72)

    # ---------------- P7 plan page: CRLB / SOCP full names
    s = prs.slides[6]
    sh = by_name(s)
    t26 = sh["TextBox 26"]
    rebuild_para(t26, 2, [("满意度最大化 +", {})])
    p3 = t26.text_frame.add_paragraph()
    p3.alignment = PP_ALIGN.LEFT
    p3.line_spacing = 1.45
    r = p3.add_run(); r.text = "二阶锥规划 SOCP"
    r.font.name = FONT; r.font.size = Pt(17)
    r.font.color.rgb = RGBColor.from_string("40474F")
    # rebuild the open-question card in the right order
    t29 = sh["TextBox 29"]
    tf29 = t29.text_frame
    for extra in list(tf29.paragraphs[1:]):
        extra._p.getparent().remove(extra._p)
    rebuild_para(t29, 0, [("待研究", {"size": 12.5})])
    lines = [
        ([("感知指标：检测概率 P", {}), ("D", {"sub": True, "size": 13}), (" /", {})], 1.62),
        ([("克拉美-罗下界 CRLB？", {})], 1.62),
        ([("协作方式：相干 / 非相干建模？", {})], 1.62),
    ]
    for parts, spacing in lines:
        pp = tf29.add_paragraph()
        pp.alignment = PP_ALIGN.LEFT
        pp.line_spacing = spacing
        for text, opts in parts:
            r = pp.add_run()
            r.text = text
            r.font.name = FONT
            r.font.size = Pt(opts.get("size", 16.5))
            r.font.color.rgb = RGBColor.from_string("40474F")
            if opts.get("sub"):
                r.font._rPr.set("baseline", "-25000")

    prs.save(str(OUT))
    print("saved", OUT, len(prs.slides), "slides")


if __name__ == "__main__":
    main()


