# -*- coding: utf-8 -*-
"""Revise the 2nd group-meeting deck (2026-12-08 19:20 version).

1) In-place Chinese full names for SINR / MRT / ZF / RIS / UAV / BER / RMSE /
   CRB / CSI / ULA.
2) The null-space projector retyped as Q = I − Hᴴ(HHᴴ)⁻¹H in Cambria Math
   italic instead of the literal "^H" / "^−1".
3) One extra short line (≤18 chars, 12.5–13.5 pt) per content page.
4) Layout hygiene: body text frames get word_wrap=True / auto_size=NONE with a
   width clamped to their card, and the OMML equation boxes (invisible to
   python-pptx because they sit inside mc:AlternateContent) are widened so
   LibreOffice stops breaking them at the operator.

The original deck is never modified.
"""
import copy
import sys
from pathlib import Path

from lxml import etree
from pptx import Presentation
from pptx.dml.color import RGBColor
from pptx.enum.shapes import MSO_SHAPE
from pptx.enum.text import MSO_ANCHOR, MSO_AUTO_SIZE, PP_ALIGN
from pptx.oxml.ns import qn
from pptx.text.text import _Run
from pptx.util import Emu, Inches, Pt

sys.path.insert(0, str(Path(__file__).parent))
from deck_lib import FONT  # noqa

BASE = Path(r"D:\辅修毕设\组会ppt\评审\work\base_r2deck.pptx")
OUT = Path(r"D:\辅修毕设\组会ppt\第二次组会汇报_协作通感一体化_修订版.pptx")

NAV = "六青原创高端设计"
NOTE_GRAY = RGBColor(0x5A, 0x63, 0x6E)
BLUE_DK = RGBColor(0x0B, 0x2B, 0x52)

REPLACEMENTS = [
    ("波束权重和 SINR", "波束权重和信干噪比（SINR）"),
    ("形成 MRT、ZF 与零空间投影的可比较基线",
     "形成最大比传输（MRT）、迫零（ZF）与零空间投影的可比较基线"),
    ("边缘智能、RIS、UAV 是延伸方向",
     "边缘智能、可重构智能表面（RIS）、无人机（UAV）是延伸方向"),
    ("指标 SINR / 速率 / BER", "指标 信干噪比（SINR） / 速率 / 误比特率（BER）"),
    ("指标 P_D / RMSE / CRB",
     "指标 检测概率（P_D） / 均方根误差（RMSE） / 克拉美-罗下界（CRB）"),
    ("依赖 CSI，信道相关时不稳", "依赖信道状态信息（CSI），信道相关时不稳"),
    ("SNR 与 SINR", "信噪比（SNR）与信干噪比（SINR）"),
    ("下行、ULA、理想 CSI、单用户单目标",
     "下行、均匀线阵（ULA）、理想信道状态信息（CSI）、单用户单目标"),
    ("SNR 只看信号与噪声", "信噪比（SNR）只看信号与噪声"),
    ("SINR 还计入其他用户和感知信号干扰",
     "信干噪比（SINR）还计入其他用户和感知信号干扰"),
]

CARD_TITLES = [("MRT", "最大比传输 MRT"), ("ZF", "迫零 ZF")]

ADDITIONS = [
    (2, "bar", "重点：波形如何同时承载信息与探测"),
    (3, "append", "关键点：波形看秩与旁瓣"),
    (4, "append", "上下行都服务于 CSI 获取与回波处理"),
    (5, "append", "选择依据：看哪种条件下更优"),
    (6, "inline", (1.05, 3.14, 3.30), "波束 = 权矢量在空间上的能量分配"),
    (7, "inline", (4.70, 2.50, 4.60), "先固定假设，再逐项放松"),
]


# ---------------------------------------------------------------- helpers
def iter_shapes(shapes, group="", gbox=None):
    for sh in shapes:
        if sh.shape_type == 6:
            box = (sh.left / 914400.0, sh.width / 914400.0)
            for item in iter_shapes(sh.shapes, sh.name, box):
                yield item
        else:
            yield sh, group, gbox


def is_wide(ch):
    o = ord(ch)
    return (0x2E80 <= o <= 0x9FFF or 0xFF00 <= o <= 0xFF60 or
            o in (0x3001, 0x3002, 0xFF0C, 0xFF1A, 0xFF08, 0xFF09, 0xFF0F,
                  0x201C, 0x201D, 0x2192, 0x00B7, 0x2212, 0x2248, 0x2264,
                  0x2265, 0x221D, 0x2261))


def visual_lines(tf):
    lines, cur = [], []
    for p in tf.paragraphs:
        for r in p.runs:
            size = r.font.size.pt if r.font.size else 12.0
            bold = bool(r.font.bold)
            for ch in r.text:
                if ch == "\x0b":
                    lines.append(cur)
                    cur = []
                else:
                    cur.append((ch, size, bold))
    lines.append(cur)
    return lines


def width_of(line):
    return sum(size / 72.0 * (1.0 if is_wide(ch) else 0.56) * (1.04 if bold else 1.0)
               for ch, size, bold in line)


def normalize(shape, gbox=None, title=False):
    tf = shape.text_frame
    tf.word_wrap = not title
    tf.auto_size = MSO_AUTO_SIZE.NONE
    if title:
        shape.width = Inches(11.40)
        return
    lines = visual_lines(tf)
    widths = [width_of(l) for l in lines]
    if not widths:
        return
    need = max(widths) * 1.12 + 0.14
    left = shape.left / 914400.0
    avail = (gbox[0] + gbox[1] - 0.14 - left) if gbox else (13.02 - left)
    new_w = min(need, max(avail, 0.4))
    old_w = shape.width / 914400.0
    if abs(new_w - old_w) > 0.02:
        if any(p.alignment == PP_ALIGN.CENTER for p in tf.paragraphs):
            shape.left = Emu(int(shape.left - (new_w - old_w) * 914400.0 / 2))
        shape.width = Inches(new_w)
    size = max((r.font.size.pt if r.font.size else 12.0)
               for p in tf.paragraphs for r in p.runs)
    need_h = len(lines) * size * 1.32 / 72.0 + 0.08
    old_h = shape.height / 914400.0
    if need_h > old_h:
        if tf.vertical_anchor == MSO_ANCHOR.MIDDLE:
            shape.top = Emu(int(shape.top - (need_h - old_h) * 914400.0 / 2))
        shape.height = Inches(need_h)


def widen_math(slide, factor=1.8):
    """Widen text boxes that hold OMML equations (inside mc:AlternateContent)."""
    n = 0
    for el in slide._element.iter():
        if not isinstance(el.tag, str):
            continue
        if etree.QName(el).localname != "AlternateContent":
            continue
        for ext in el.iter():
            if (isinstance(ext.tag, str) and etree.QName(ext).localname == "ext"
                    and ext.get("cx") and ext.get("cy")):
                cx, cy = int(ext.get("cx")), int(ext.get("cy"))
                if 0 < cy < 900000 and cx < 1600000:   # short equations only
                    ext.set("cx", str(int(cx * factor)))
                    n += 1
    return n


def add_run(p, text, size, color, font=FONT):
    r = p.add_run()
    r.text = text
    r.font.size = Pt(size)
    r.font.name = font
    r.font.color.rgb = color
    return r


def append_note_line(slide, text):
    """Append a second visual line to the page's bottom note; grow its bar."""
    for sh, g, _ in iter_shapes(slide.shapes):
        if "note" not in g or not sh.has_text_frame:
            continue
        p = sh.text_frame.paragraphs[0]
        if not p.runs:
            continue
        last = p.runs[-1]
        br = etree.SubElement(p._p, qn("a:br"))
        new_el = copy.deepcopy(last._r)
        br.addnext(new_el)
        p._p.remove(br)
        p._p.insert(list(p._p).index(new_el), br)
        run = _Run(new_el, p)
        run.text = text
        run.font.size = Pt(12.5)

        for sib in slide.shapes:
            if sib.shape_type == 6 and sib.name == g:
                bars = [c for c in sib.shapes if not c.has_text_frame]
                if bars and bars[0].height < Inches(0.64):
                    dy = Inches(0.64) - bars[0].height
                    bars[0].top = Emu(int(bars[0].top - dy))
                    bars[0].height = Inches(0.64)
                sh.top = Emu(int(sh.top - Inches(0.07)))
                sh.height = Inches(0.62)
        return True
    return False


def main():
    prs = Presentation(str(BASE))

    # ---- 1) Chinese full names
    hits = {old: 0 for old, _ in REPLACEMENTS}
    for slide in prs.slides:
        for sh, _, _ in iter_shapes(slide.shapes):
            if not sh.has_text_frame:
                continue
            for p in sh.text_frame.paragraphs:
                for r in p.runs:
                    for old, new in REPLACEMENTS:
                        if old in r.text:
                            r.text = r.text.replace(old, new)
                            hits[old] += 1
    for old, new in REPLACEMENTS:
        print("  %-26s -> %-32s %s" % (old[:26], new[:32],
                                       "%dx" % hits[old] if hits[old] else "MISSING"))

    for slide in prs.slides:
        for sh, g, _ in iter_shapes(slide.shapes):
            if g not in ("baseline-01", "baseline-02") or not sh.has_text_frame:
                continue
            for p in sh.text_frame.paragraphs:
                for r in p.runs:
                    for old, new in CARD_TITLES:
                        if r.text.strip() == old:
                            r.text = new
                            print("  card title %s -> %s" % (old, new))

    # ---- 2) the projector formula
    fixed = False
    for slide in prs.slides:
        for sh, g, _ in iter_shapes(slide.shapes):
            if g != "baseline-03" or not sh.has_text_frame:
                continue
            for p in sh.text_frame.paragraphs:
                for r in p.runs:
                    if r.text.startswith("Q = I"):
                        r.text = "Q = I − Hᴴ(HHᴴ)⁻¹H"
                        r.font.name = "Cambria Math"
                        r.font.italic = True
                        fixed = True
    print("  formula retyped:", fixed)

    # ---- 2b) P4: lift both card rules so the longer 指标 line fits
    p4 = prs.slides[3]
    for sh, g, _ in iter_shapes(p4.shapes):
        if g in ("beam-comm", "beam-sensing"):
            if sh.name.startswith("Line"):
                sh.top = Inches(4.58)
            elif sh.name in ("TextBox 73", "TextBox 79"):
                sh.top = Inches(4.72)
                sh.height = Inches(0.74)

    # ---- 3) layout hygiene
    math_boxes = 0
    for slide in prs.slides:
        math_boxes += widen_math(slide)
        for sh, g, gbox in iter_shapes(slide.shapes):
            if not sh.has_text_frame or not sh.text_frame.text.strip():
                continue
            if sh.name.startswith(NAV) or g == "page-footer":
                continue
            normalize(sh, gbox, title=(g == "page-title"))
    print("  equation boxes widened:", math_boxes)

    # ---- 4) one extra line per page
    for page, kind, *rest in ADDITIONS:
        slide = prs.slides[page - 1]
        if kind == "bar":
            bar = slide.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, Inches(0.85),
                                         Inches(6.06), Inches(11.62), Inches(0.52))
            bar.adjustments[0] = 0.12
            bar.fill.solid()
            bar.fill.fore_color.rgb = RGBColor(0xEE, 0xF3, 0xFA)
            bar.line.fill.background()
            bar.shadow.inherit = False
            box = slide.shapes.add_textbox(Inches(1.12), Inches(6.11),
                                           Inches(10.9), Inches(0.40))
            tf = box.text_frame
            tf.word_wrap = True
            tf.auto_size = MSO_AUTO_SIZE.NONE
            add_run(tf.paragraphs[0], rest[0], 12.5, BLUE_DK)
            print("  p%d bar: %s" % (page, rest[0]))
        elif kind == "append":
            ok = append_note_line(slide, rest[0])
            print("  p%d append: %-22s %s" % (page, rest[0], ok))
        else:
            x, y, w = rest[0]
            box = slide.shapes.add_textbox(Inches(x), Inches(y), Inches(w), Inches(0.28))
            tf = box.text_frame
            tf.word_wrap = True
            tf.auto_size = MSO_AUTO_SIZE.NONE
            tf.margin_top = 0
            tf.margin_bottom = 0
            add_run(tf.paragraphs[0], rest[1], 12.5, NOTE_GRAY)
            print("  p%d inline: %s" % (page, rest[1]))

    prs.save(str(OUT))
    print("saved", OUT, len(prs.slides), "slides")


if __name__ == "__main__":
    main()


