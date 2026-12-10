# -*- coding: utf-8 -*-
"""Helpers for drawing the group-meeting deck with python-pptx (vector shapes, editable text)."""
from pptx.util import Inches, Pt, Emu
from pptx.dml.color import RGBColor
from pptx.enum.text import PP_ALIGN, MSO_ANCHOR
from pptx.enum.shapes import MSO_SHAPE
from lxml import etree

A_NS = "http://schemas.openxmlformats.org/drawingml/2006/main"
NSMAP = {"a": A_NS}

# ---------------------------------------------------------------- palette
BLUE      = "003F88"   # accent1 of the template theme
BLUE_DK   = "0B2B52"
BLUE_MID  = "2C6CB0"
BLUE_LT   = "9FBFE4"
BLUE_TINT = "EEF3FA"
BLUE_TINT2 = "E2EBF7"
GRAY      = "40474F"
GRAY_MID  = "6B7480"
GRAY_LT   = "939BA6"
LINE_LT   = "DCE3EC"
WHITE     = "FFFFFF"
ORANGE    = "C55A11"
GOLD      = "BF8F00"

FONT = "微软雅黑"


def rgb(h):
    return RGBColor.from_string(h)


# ---------------------------------------------------------------- text
def _set_spacing_run(run, spc):
    if spc is None:
        return
    run.font._rPr.set("spc", str(int(spc)))


def textbox(slide, x, y, w, h, anchor=MSO_ANCHOR.TOP, wrap=True):
    box = slide.shapes.add_textbox(Inches(x), Inches(y), Inches(w), Inches(h))
    tf = box.text_frame
    tf.word_wrap = wrap
    tf.auto_size = None
    tf.margin_left = 0
    tf.margin_right = 0
    tf.margin_top = 0
    tf.margin_bottom = 0
    tf.vertical_anchor = anchor
    return box


def para(tf, first=False, align=PP_ALIGN.LEFT, space_before=0, space_after=0,
         line=None, level=0):
    p = tf.paragraphs[0] if first else tf.add_paragraph()
    p.alignment = align
    p.level = level
    if space_before:
        p.space_before = Pt(space_before)
    if space_after:
        p.space_after = Pt(space_after)
    if line is not None:
        p.line_spacing = line
    return p


def run(p, text, size=11, bold=False, color=GRAY, font=FONT, italic=False,
        spc=None, underline=False, baseline=None):
    r = p.add_run()
    r.text = text
    r.font.size = Pt(size)
    r.font.bold = bold
    r.font.italic = italic
    r.font.name = font
    r.font.color.rgb = rgb(color)
    r.font.underline = underline
    if baseline:
        r.font._rPr.set("baseline", str(int(baseline)))
    # east-asian + complex-script faces as well, so the glyphs do not fall back
    rPr = r.font._rPr
    for tag in ("ea", "cs"):
        el = rPr.find("{%s}%s" % (A_NS, tag))
        if el is None:
            el = etree.SubElement(rPr, "{%s}%s" % (A_NS, tag))
        el.set("typeface", font)
    _set_spacing_run(r, spc)
    return r


def set_bullet(p, char="▪", color=BLUE, indent=0.17, size_pct=80):
    pPr = p._p.get_or_add_pPr()
    pPr.set("marL", str(int(Inches(indent))))
    pPr.set("indent", str(-int(Inches(indent))))
    for tag in ("buClrTx", "buSzTx", "buSzPct", "buFontTx", "buFont",
                "buNone", "buAutoNum", "buChar"):
        for el in pPr.findall("{%s}%s" % (A_NS, tag)):
            pPr.remove(el)
    frag = (
        '<a:buClr xmlns:a="%s"><a:srgbClr val="%s"/></a:buClr>'
        '<a:buSzPct xmlns:a="%s" val="%d"/>'
        '<a:buFont xmlns:a="%s" typeface="Arial"/>'
        '<a:buChar xmlns:a="%s" char="%s"/>'
    ) % (A_NS, color, A_NS, size_pct * 1000, A_NS, A_NS, char)
    wrapper = etree.fromstring('<root xmlns:a="%s">%s</root>' % (A_NS, frag))
    for child in list(wrapper):
        pPr.append(child)


def add_text(slide, x, y, w, h, text, size=11, bold=False, color=GRAY,
             align=PP_ALIGN.LEFT, anchor=MSO_ANCHOR.TOP, line=1.25,
             font=FONT, italic=False, spc=None):
    box = textbox(slide, x, y, w, h, anchor=anchor)
    p = para(box.text_frame, first=True, align=align, line=line)
    run(p, text, size=size, bold=bold, color=color, font=font, italic=italic, spc=spc)
    return box


def add_lines(slide, x, y, w, h, items, size=11, color=GRAY, line=1.35,
              space_after=3, align=PP_ALIGN.LEFT, anchor=MSO_ANCHOR.TOP):
    """items: list of str or (list-of-(text, style-dict)) paragraphs."""
    box = textbox(slide, x, y, w, h, anchor=anchor)
    tf = box.text_frame
    k = 0
    for it in items:
        p = para(tf, first=(k == 0), align=align, line=line, space_after=space_after)
        k += 1
        if isinstance(it, str):
            run(p, it, size=size, color=color)
        else:
            for text, st in it:
                st = dict(st or {})
                st.setdefault("size", size)
                st.setdefault("color", color)
                run(p, text, **st)
    return box


# ---------------------------------------------------------------- shapes
def rect(slide, x, y, w, h, fill=None, line=None, line_w=1.0, radius=None,
         shape=MSO_SHAPE.RECTANGLE, shadow=False, adj=None):
    shp = slide.shapes.add_shape(shape, Inches(x), Inches(y), Inches(w), Inches(h))
    if adj is not None:
        shp.adjustments[0] = adj
    if fill:
        shp.fill.solid()
        shp.fill.fore_color.rgb = rgb(fill)
    else:
        shp.fill.background()
    if line:
        shp.line.color.rgb = rgb(line)
        shp.line.width = Pt(line_w)
    else:
        shp.line.fill.background()
    if not shadow:
        # kill the inherited preset shadow
        spPr = shp._element.spPr
        el = etree.SubElement(spPr, "{%s}effectLst" % A_NS)
    shp.text_frame.word_wrap = True
    shp.text_frame.margin_left = 0
    shp.text_frame.margin_right = 0
    shp.text_frame.margin_top = 0
    shp.text_frame.margin_bottom = 0
    return shp


def rrect(slide, x, y, w, h, fill=None, line=None, line_w=1.0, radius=0.08, **kw):
    return rect(slide, x, y, w, h, fill=fill, line=line, line_w=line_w,
                shape=MSO_SHAPE.ROUNDED_RECTANGLE, adj=radius, **kw)


def hline(slide, x, y, w, color=LINE_LT, width=0.75):
    from pptx.enum.shapes import MSO_CONNECTOR
    ln = slide.shapes.add_connector(MSO_CONNECTOR.STRAIGHT, Inches(x), Inches(y),
                                    Inches(x + w), Inches(y))
    ln.line.color.rgb = rgb(color)
    ln.line.width = Pt(width)
    return ln


def arrow_right(slide, x, y, w, h, color=BLUE_LT):
    shp = slide.shapes.add_shape(MSO_SHAPE.RIGHT_ARROW, Inches(x), Inches(y),
                                 Inches(w), Inches(h))
    shp.fill.solid()
    shp.fill.fore_color.rgb = rgb(color)
    shp.line.fill.background()
    spPr = shp._element.spPr
    etree.SubElement(spPr, "{%s}effectLst" % A_NS)
    return shp


def number_badge(slide, x, y, d, text, fill=BLUE, color=WHITE, size=11):
    shp = slide.shapes.add_shape(MSO_SHAPE.OVAL, Inches(x), Inches(y), Inches(d), Inches(d))
    shp.fill.solid()
    shp.fill.fore_color.rgb = rgb(fill)
    shp.line.fill.background()
    etree.SubElement(shp._element.spPr, "{%s}effectLst" % A_NS)
    tf = shp.text_frame
    tf.word_wrap = False
    tf.margin_left = 0; tf.margin_right = 0; tf.margin_top = 0; tf.margin_bottom = 0
    tf.vertical_anchor = MSO_ANCHOR.MIDDLE
    p = tf.paragraphs[0]
    p.alignment = PP_ALIGN.CENTER
    run(p, text, size=size, bold=True, color=color)
    return shp


def shape_text(shp, lines, anchor=MSO_ANCHOR.MIDDLE, align=PP_ALIGN.CENTER,
               margins=(0.06, 0.04, 0.06, 0.04)):
    """lines: list of (text, style) or (list of (text, style), para-style)."""
    tf = shp.text_frame
    tf.word_wrap = True
    tf.vertical_anchor = anchor
    tf.margin_left = Inches(margins[0]); tf.margin_right = Inches(margins[2])
    tf.margin_top = Inches(margins[1]); tf.margin_bottom = Inches(margins[3])
    first = True
    for item in lines:
        p = tf.paragraphs[0] if first else tf.add_paragraph()
        first = False
        p.alignment = align
        p.line_spacing = 1.15
        if isinstance(item, tuple) and isinstance(item[0], list):
            for text, st in item[0]:
                run(p, text, **st)
            st2 = item[1] or {}
            if st2.get("space_before"):
                p.space_before = Pt(st2["space_before"])
        else:
            text, st = item
            run(p, text, **st)
    return shp


def set_no_style_table(tbl_shape):
    """Drop the default table style (fills + borders are set per cell)."""
    tbl = tbl_shape._element.graphic.graphicData.tbl
    tblPr = tbl.tblPr
    for el in tblPr.findall("{%s}tableStyleId" % A_NS):
        tblPr.remove(el)
    el = etree.SubElement(tblPr, "{%s}tableStyleId" % A_NS)
    el.text = "{2D5ABB26-0587-4C30-8999-92F81FD0307C}"  # No Style, No Grid


def fill_cell(cell, color):
    cell.fill.solid()
    cell.fill.fore_color.rgb = rgb(color)


def cell_text(cell, paragraphs, align=PP_ALIGN.LEFT, anchor=MSO_ANCHOR.MIDDLE,
              margins=(0.09, 0.05, 0.09, 0.05)):
    cell.vertical_anchor = anchor
    cell.margin_left = Inches(margins[0]); cell.margin_right = Inches(margins[2])
    cell.margin_top = Inches(margins[1]); cell.margin_bottom = Inches(margins[3])
    tf = cell.text_frame
    tf.word_wrap = True
    first = True
    for item in paragraphs:
        p = tf.paragraphs[0] if first else tf.add_paragraph()
        first = False
        p.alignment = align
        p.line_spacing = 1.1
        for text, st in item:
            run(p, text, **st)
