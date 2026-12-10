# -*- coding: utf-8 -*-
"""R8: two precise edits on the author's own deck (no rebuild).

1. P3 (five-step route) S5 row: plain "变量扫描出图" -> research phrasing.
2. P4 (three conclusions): shrink the three screenshots a little and put a
   12.5pt Chinese translation under each one; the full reference moves to the
   line above the footer rule.

Everything else (page order, P2 two rows, P6 two rows, footers) is untouched.
"""
from pathlib import Path

from pptx import Presentation
from pptx.util import Inches, Pt
from pptx.enum.text import PP_ALIGN, MSO_ANCHOR
from pptx.dml.color import RGBColor

BASE = Path(r"D:\辅修毕设\组会ppt\评审\work\base_r8.pptx")
OUT = Path(r"D:\辅修毕设\组会ppt\第一次组会汇报_协作通感一体化_R8.pptx")

FONT = "微软雅黑"
GRAY = "40474F"
SUB = "-25000"

ROWS_Y = (1.95, 3.45, 4.95)         # 1.52 pitch: shot 1.00 + gap + 2-line translation
PIC_W, PIC_H = 4.692, 1.00          # keeps the 4.692 source aspect (no stretch)
TRANS_DY, TRANS_H = 1.02, 0.48
PIC_X = 7.76                       # right edge 12.45 keeps the page margin

# each translation is a list of explicit lines; each line is text or a list of
# (text, opts) runs so P_D / R_th can be real subscripts
TRANS = [
    [("ISAC 定义为设计方法与技术：集成感知与通信，高效利用无线资源，"
      "二者受益。", {})],
    [[("式 (12)：感知指标 P", {}), ("D", {"sub": True}),
      (" 与速率门限 R", {}), ("th", {"sub": True}),
      (" 直接相关", {})],
     [("——功率共享时，通信与感知必然折中。", {})]],
    [[("SINR 起关键作用：", {})],
     [("它同时连接通信与感知两类指标。", {})]],
]

SHAPES = [  # per row: label, title, body, picture, frame
    ("TextBox 12", "TextBox 13", "TextBox 14", "Picture 15", "Rectangle 16"),
    ("TextBox 17", "TextBox 18", "TextBox 19", "Picture 20", "Rectangle 21"),
    ("TextBox 22", "TextBox 23", "TextBox 24", "Picture 25", "Rectangle 26"),
]


def set_run_text(shape, text):
    p = shape.text_frame.paragraphs[0]
    runs = p.runs
    if not runs:
        r = p.add_run()
        r.font.name = FONT
        r.font.size = Pt(19)
    runs[0].text = text
    for extra in runs[1:]:
        extra._r.getparent().remove(extra._r)


def set_geom(shape, x=None, y=None, w=None, h=None):
    if x is not None:
        shape.left = Inches(x)
    if y is not None:
        shape.top = Inches(y)
    if w is not None:
        shape.width = Inches(w)
    if h is not None:
        shape.height = Inches(h)


def add_translation(slide, y, lines):
    box = slide.shapes.add_textbox(Inches(PIC_X), Inches(y), Inches(PIC_W),
                                   Inches(TRANS_H))
    tf = box.text_frame
    tf.word_wrap = True
    tf.auto_size = None
    tf.margin_left = 0
    tf.margin_right = 0
    tf.margin_top = 0
    tf.margin_bottom = 0
    tf.vertical_anchor = MSO_ANCHOR.TOP
    first = True
    for line in lines:
        p = tf.paragraphs[0] if first else tf.add_paragraph()
        first = False
        p.alignment = PP_ALIGN.LEFT
        p.line_spacing = 1.0
        p.space_before = Pt(0)
        p.space_after = Pt(0)
        items = [line] if isinstance(line, tuple) else line
        for text, st in items:
            r = p.add_run()
            r.text = text
            r.font.name = FONT
            r.font.size = Pt(12.5)
            r.font.bold = False
            r.font.color.rgb = RGBColor.from_string(GRAY)
            if st.get("sub"):
                r.font._rPr.set("baseline", SUB)
    return box


def main():
    prs = Presentation(str(BASE))

    # ---- 1. P3 five-step: S5 row -> research phrasing
    s3 = prs.slides[2]
    by_name = {sh.name: sh for sh in s3.shapes}
    set_run_text(by_name["TextBox 30"], "性能评估：多参数仿真")
    set_run_text(by_name["TextBox 31"], "节点数 / SNR / 方位 / 相位误差 → 性能曲线")

    # ---- 2. P4 three conclusions: shrink shots + add translations
    s4 = prs.slides[3]
    by_name = {sh.name: sh for sh in s4.shapes}
    for i, (lbl, ttl, bdy, pic, frm) in enumerate(SHAPES):
        y = ROWS_Y[i]
        set_geom(by_name[lbl], y=y + 0.04, h=0.24)
        set_geom(by_name[ttl], y=y + 0.30, h=0.40)
        set_geom(by_name[bdy], y=y + 0.76, h=0.32)
        set_geom(by_name[pic], x=PIC_X, y=y, w=PIC_W, h=PIC_H)
        set_geom(by_name[frm], x=PIC_X - 0.04, y=y - 0.01, w=PIC_W + 0.04, h=PIC_H + 0.02)
        add_translation(s4, y + TRANS_DY, TRANS[i])

    # full reference moves to the line above the footer rule
    set_geom(by_name["TextBox 27"], y=6.52, h=0.23)

    prs.save(str(OUT))
    print("saved", OUT)


if __name__ == "__main__":
    main()




