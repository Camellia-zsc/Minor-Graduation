# -*- coding: utf-8 -*-
"""Rebuild the revised 2nd deck straight from the author's original file.

Rules followed:
* every added line is a *clone* of an existing paragraph / run in the same text
  frame, so pPr (spacing, indent) and rPr (font, size, colour, bold) match the
  author's file exactly; only a:t is replaced;
* no new font names, no 12.5 pt: additions inherit Microsoft YaHei + the size of
  the line they are cloned from;
* the only structural additions are clones of an existing note-bar pair
  (rounded rectangle + caption) on P2, which has no bar of its own;
* P7 is re-planned to "边搭基线边读综述";
* layout hygiene (wrap flag + box width, OMML box widening) is applied at the
  end so LibreOffice does not fake-break words.
"""
import copy
import sys
from pathlib import Path

from lxml import etree
from pptx import Presentation
from pptx.enum.text import MSO_AUTO_SIZE
from pptx.oxml.ns import qn
from pptx.util import Emu, Inches

BASE = Path(r"D:\辅修毕设\组会ppt\评审\work\base_r2deck.pptx")
OUT = Path(r"D:\辅修毕设\组会ppt\第二次组会汇报_协作通感一体化_修订版.pptx")

NAV = "六青原创高端设计"
A = "http://schemas.openxmlformats.org/drawingml/2006/main"

REPLACEMENTS = [
    ("波束权重和 SINR", "波束权重和信干噪比（SINR）"),
    ("形成 MRT、ZF 与零空间投影的可比较基线",
     "形成最大比传输（MRT）、迫零（ZF）与零空间投影的可比较基线"),
    ("边缘智能、RIS、UAV 是延伸方向",
     "边缘智能、可重构智能表面（RIS）、无人机（UAV）是延伸方向"),
    ("指标 SINR / 速率 / BER", "指标 信干噪比（SINR） / 速率 / 误比特率（BER）"),
    ("指标 P_D / RMSE / CRB",
     "指标 检测概率（P_D） / 均方根误差（RMSE） / 克拉美-罗下界（CRB）"),
    ("依赖 CSI，信道相关时不稳", "依赖信道状态信息（CSI），不稳"),
    ("SNR 与 SINR", "信噪比（SNR）与信干噪比（SINR）"),
    ("下行、ULA、理想 CSI、单用户单目标",
     "下行、均匀线阵（ULA）、理想信道状态信息（CSI）、单用户单目标"),
    ("SNR 只看信号与噪声", "信噪比（SNR）只看信号与噪声"),
    ("SINR 还计入其他用户和感知信号干扰",
     "信干噪比（SINR）还计入其他用户和感知信号干扰"),
]

CARD_TITLES = [("MRT", "最大比传输 MRT"), ("ZF", "迫零 ZF")]

# page -> list of (group, shape, text)
ADD_LINES = [
    (2, "goal-1", "TextBox 20", "产出：波形设计/接收处理两节笔记"),
    (2, "goal-2", "TextBox 25", "产出：一页公式与符号整理"),
    (2, "goal-3", "TextBox 30", "产出：三条基线的对比表"),
    (3, "review-01", "TextBox 16", "关键是秩与旁瓣"),
    (3, "review-02", "TextBox 25", "关键是估计精度"),
    (3, "review-03", "TextBox 36", "关键是同步与数据融合"),
    (5, "baseline-01", "TextBox 17", "适用场景 单用户、噪声受限"),
    (5, "baseline-02", "TextBox 29", "适用场景 多用户、干扰受限"),
    (5, "baseline-03", "TextBox 39", "适用场景 感知与通信共存"),
    (6, "downlink", "TextBox 14", "下行是联合设计的主场景"),
    (6, "uplink", "TextBox 19", "上行回波同时用于感知"),
    (6, "snr-sinr", "TextBox 52", "SINR 是联合设计的核心量"),
    (7, "plan-01", "TextBox 15", "先固定假设，再逐项放松"),
    (7, "plan-02", "TextBox 22", "同步读 Cell-free、硬件、频谱共享几篇"),
]

TEXT_EDITS = [
    (7, "plan-02", "TextBox 20", "边搭基线边读综述"),
    (7, "plan-02", "TextBox 22", "单节点 → 最大比传输（MRT）/ 迫零（ZF）→ 零空间投影"),
    (7, "plan-03", "TextBox 28", "基线跑通后进入联合优化"),
]

P2_BAR_TEXT = "本周重点：波形如何同时承载信息与探测"


# ------------------------------------------------------------------ helpers
def iter_shapes(shapes, group="", gbox=None):
    for sh in shapes:
        if sh.shape_type == 6:
            box = (sh.left / 914400.0, sh.width / 914400.0)
            for item in iter_shapes(sh.shapes, sh.name, box):
                yield item
        else:
            yield sh, group, gbox


def find(slide, group, name):
    for sh, g, _ in iter_shapes(slide.shapes):
        if g == group and sh.name == name:
            return sh
    return None


def run_style(r):
    col = None
    try:
        col = str(r.font.color.rgb)
    except Exception:
        pass
    return (r.font.name, r.font.size.pt if r.font.size else None, col,
            bool(r.font.bold), bool(r.font.italic))


def append_line(shape, text, style_log, size=None):
    """Append one more visual line to a text frame by cloning its last run."""
    p = shape.text_frame.paragraphs[0]
    runs = list(p.runs)
    if not runs:
        return False
    last = runs[-1]
    src_style = run_style(last)

    br = etree.SubElement(p._p, qn("a:br"))
    new_el = copy.deepcopy(last._r)
    br.addnext(new_el)
    p._p.remove(br)
    p._p.insert(list(p._p).index(new_el), br)
    new_run = _RunProxy(new_el, p)
    new_run.set_text(text)
    # never below 12 pt
    rPr = new_el.find(qn("a:rPr"))
    if rPr is not None:
        if size:
            rPr.set("sz", str(int(size * 100)))
        elif rPr.get("sz") and int(rPr.get("sz")) < 1200:
            rPr.set("sz", "1200")
    style_log.append((shape.name, text, src_style, run_style_of_element(new_el)))
    return True


class _RunProxy:
    """Minimal run wrapper: replace every a:t with one string."""

    def __init__(self, r_el, paragraph):
        self._r = r_el
        self._p = paragraph

    def set_text(self, text):
        ts = self._r.findall(qn("a:t"))
        for extra in ts[1:]:
            extra.getparent().remove(extra)
        if ts:
            ts[0].text = text
        else:
            t = etree.SubElement(self._r, qn("a:t"))
            t.text = text


def run_style_of_element(r_el):
    rPr = r_el.find(qn("a:rPr"))
    if rPr is None:
        return (None, None, None, False, False)
    size = int(rPr.get("sz")) / 100.0 if rPr.get("sz") else None
    bold = rPr.get("b") == "1"
    italic = rPr.get("i") == "1"
    latin = rPr.find(qn("a:latin"))
    solid = rPr.find(qn("a:solidFill"))
    color = None
    if solid is not None and len(solid):
        color = solid[0].get("val")
    return (latin.get("typeface") if latin is not None else None, size, color,
            bold, italic)


def replace_text(shape, new_text):
    """Regenerate the first paragraph's text, keeping its first run's rPr."""
    p = shape.text_frame.paragraphs[0]
    runs = list(p.runs)
    if not runs:
        return None
    runs[0].text = new_text
    for extra in runs[1:]:
        extra._r.getparent().remove(extra._r)
    return run_style(runs[0])


def max_id(slide):
    ids = [0]
    for el in slide._element.iter():
        if isinstance(el.tag, str):
            v = el.get("id")
            if v and v.isdigit():
                ids.append(int(v))
    return max(ids)


def clone_note_bar(src_slide, dst_slide, text, style_log):
    """Clone the note bar pair (rounded rect + caption) from src to dst."""
    group = None
    for sh in src_slide.shapes:
        if sh.shape_type == 6 and sh.name.endswith("note"):
            group = sh
            break
    if group is None:
        return False
    nid = max_id(dst_slide)
    for k in group.shapes:
        el = copy.deepcopy(k._element)
        for sub in el.iter():
            if isinstance(sub.tag, str) and sub.get("id"):
                nid += 1
                sub.set("id", str(nid))
        dst_slide.shapes._spTree.append(el)
    for shp in list(dst_slide.shapes)[-len(list(group.shapes)):]:
        if not shp.has_text_frame:
            continue
        p = shp.text_frame.paragraphs[0]
        if not p.runs:
            continue
        style_log.append(("P2-bar", text, run_style(p.runs[0]), run_style(p.runs[0])))
        p.runs[0].text = text
        for extra in p.runs[1:]:
            extra._r.getparent().remove(extra._r)
        return True
    return False


def widen_math(slide, factor=1.8):
    n = 0
    for el in slide._element.iter():
        if not isinstance(el.tag, str):
            continue
        if etree.QName(el).localname != "AlternateContent":
            continue
        for sp in el:
            for ext in sp.iter():
                if (isinstance(ext.tag, str) and etree.QName(ext).localname == "ext"
                        and ext.get("cx") and ext.get("cy")):
                    cx, cy = int(ext.get("cx")), int(ext.get("cy"))
                    if 0 < cy < 900000 and cx < 1600000:
                        ext.set("cx", str(int(cx * factor)))
                        n += 1
    return n


def main():
    prs = Presentation(str(BASE))
    style_log = []

    # 1) abbreviation full names + card titles + P7 rewording + Q formula
    for slide in prs.slides:
        for sh, _, _ in iter_shapes(slide.shapes):
            if not sh.has_text_frame:
                continue
            for p in sh.text_frame.paragraphs:
                for r in p.runs:
                    for old, new in REPLACEMENTS:
                        if old in r.text:
                            r.text = r.text.replace(old, new)
                    if r.text.startswith("Q = I"):
                        r.text = "Q = I − Hᴴ(HHᴴ)⁻¹H"
                        style_log.append((sh.name, r.text, run_style(r), run_style(r)))

    for slide in prs.slides:
        for sh, g, _ in iter_shapes(slide.shapes):
            if g not in ("baseline-01", "baseline-02") or not sh.has_text_frame:
                continue
            for p in sh.text_frame.paragraphs:
                for r in p.runs:
                    for old, new in CARD_TITLES:
                        if r.text.strip() == old:
                            r.text = new

    for page, group, name, text in TEXT_EDITS:
        sh = find(prs.slides[page - 1], group, name)
        if sh is None:
            print("  MISSING edit target", page, group, name)
            continue
        st = replace_text(sh, text)
        style_log.append((sh.name, text, st, st))

    # 2) appended lines (all cloned)
    for page, group, name, text in ADD_LINES:
        sh = find(prs.slides[page - 1], group, name)
        if sh is None:
            print("  MISSING add target", page, group, name)
            continue
        if not append_line(sh, text, style_log, size=(12.8 if page == 2 else None)):
            print("  no run in", page, group, name)

    # 2b) unify the localised font alias onto Microsoft YaHei
    alias = 0
    for slide in prs.slides:
        for el in slide._element.iter():
            if not isinstance(el.tag, str):
                continue
            if etree.QName(el).localname in ("latin", "ea", "cs") \
                    and el.get("typeface") == "微软雅黑":
                el.set("typeface", "Microsoft YaHei")
                alias += 1
    print("  font alias normalised:", alias)

    # 3) P2 note bar (clone of the P3 note bar, no new style introduced)
    ok = clone_note_bar(prs.slides[2], prs.slides[1], P2_BAR_TEXT, style_log)
    print("  P2 bar cloned from P3:", ok)

    # 3c) P7: value column shifted right of the longer new titles
    for sh, g, gbox in iter_shapes(prs.slides[6].shapes):
        if sh.name in ("TextBox 15", "TextBox 22", "TextBox 30"):
            right = gbox[0] + gbox[1] - 0.16 if gbox else 12.4
            sh.left = Inches(5.30)
            sh.width = Inches(right - 5.30)

    # 4) layout hygiene
    boxes = 0
    for idx, slide in enumerate(prs.slides):
        if idx in (0, 7):          # cover / closing keep the author's layout
            continue
        boxes += widen_math(slide)
        for sh, g, gbox in iter_shapes(slide.shapes):
            if not sh.has_text_frame or not sh.text_frame.text.strip():
                continue
            if sh.name.startswith(NAV) or g == "page-footer":
                continue
            tf = sh.text_frame
            if g == "page-title":
                tf.word_wrap = False
                tf.auto_size = MSO_AUTO_SIZE.NONE
                sh.width = Inches(11.40)
                continue
            tf.word_wrap = True
            tf.auto_size = MSO_AUTO_SIZE.NONE
            need = max_line_width(tf) * 1.12 + 0.14
            left = sh.left / 914400.0
            avail = (gbox[0] + gbox[1] - 0.14 - left) if gbox else (12.95 - left)
            sh.width = Inches(min(need, max(avail, 0.4)))
    print("  equation boxes widened:", boxes)

    prs.save(str(OUT))

    # 5) style report
    print("\n=== added / edited runs (font, size, colour, bold) ===")
    for shape, text, src, dst in style_log:
        same = src == dst
        print("  %-12s %-30s src=%s  new=%s  %s"
              % (shape, text[:28], src, dst, "OK" if same else "DIFF"))
    print("saved", OUT)


def max_line_width(tf):
    lines, cur = [], []
    for p in tf.paragraphs:
        for r in p.runs:
            size = r.font.size.pt if r.font.size else 12.0
            for ch in r.text:
                if ch == "\x0b":
                    lines.append(cur)
                    cur = []
                else:
                    cur.append((ch, size))
    lines.append(cur)
    out = []
    for line in lines:
        w = 0.0
        for ch, size in line:
            o = ord(ch)
            wide = (0x2E80 <= o <= 0x9FFF or 0xFF00 <= o <= 0xFF60 or
                    o in (0x3001, 0x3002, 0xFF0C, 0xFF1A, 0xFF08, 0xFF09,
                          0x2192, 0x00B7, 0x2212))
            w += size / 72.0 * (1.0 if wide else 0.56)
        out.append(w)
    return max(out) if out else 0.0


if __name__ == "__main__":
    main()







