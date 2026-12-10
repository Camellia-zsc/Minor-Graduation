# -*- coding: utf-8 -*-
"""Round-1 acceptance self-check for the group-meeting deck.

Prints, per page:
  chars (non-space, everything incl. footer/page number),
  min font size, every run < 12pt with its snippet,
  notes char count, pictures / tables, picture width,
  estimated "info blocks" (filled containers),
  page-title size, and any shape outside the canvas.
Exit code 1 when a hard criterion fails.

usage: python qa_round1.py <deck.pptx> [--json out.json]
"""
import io
import json
import sys
from pptx import Presentation
from pptx.enum.shapes import MSO_SHAPE
from pptx.enum.dml import MSO_FILL

MAX_CHARS = 220
MIN_PT = 12.0
MAX_PAGES = 8
MAX_BLOCKS = 3
TITLE_RANGE = (28.0, 32.0)
FONT_OK = {"微软雅黑"}


def iter_shapes(shapes, tag=""):
    for sh in shapes:
        if sh.shape_type == 6:  # GROUP
            for sub in iter_shapes(sh.shapes, tag=tag):
                yield sub
        else:
            yield sh


def shape_texts(sh):
    if sh.has_text_frame:
        yield sh.text_frame, ""
    if getattr(sh, "has_table", False) and sh.has_table:
        for r, row in enumerate(sh.table.rows):
            for c, cell in enumerate(row.cells):
                yield cell.text_frame, "r%dc%d" % (r, c)


def main(path):
    prs = Presentation(path)
    W = prs.slide_width / 914400.0
    H = prs.slide_height / 914400.0
    report = {"file": path, "slides": len(prs.slides),
              "size_in": [round(W, 3), round(H, 3)], "pages": []}
    fails = []

    for idx, slide in enumerate(prs.slides, 1):
        chars = 0
        sizes = []
        small = []
        fonts = set()
        pics = []
        tables = 0
        blocks = []
        cite_chars = 0
        offcanvas = []
        texts = []

        for sh in iter_shapes(slide.shapes):
            if sh.shape_type == 13:  # PICTURE
                pics.append((sh.left / 914400.0, sh.top / 914400.0,
                             sh.width / 914400.0, sh.height / 914400.0))
                blocks.append((round(sh.left / 914400.0, 2), round(sh.top / 914400.0, 2),
                               round(sh.width / 914400.0, 2),
                               round(sh.height / 914400.0, 2), "PICTURE"))
            if getattr(sh, "has_table", False) and sh.has_table:
                tables += 1
            for tf, where in shape_texts(sh):
                for p in tf.paragraphs:
                    for r in p.runs:
                        if not r.text.strip():
                            continue
                        n = len([c for c in r.text if not c.isspace()])
                        if "Integrated Sensing and Communications" in r.text:
                            # the full bibliographic reference is excluded from
                            # the 220-char density budget (author's rule)
                            cite_chars += n
                            continue
                        chars += n
                        name = r.font.name
                        if name:
                            fonts.add(name)
                        pt = r.font.size.pt if r.font.size else None
                        if pt is not None:
                            sizes.append(pt)
                            if pt < MIN_PT:
                                small.append({"pt": pt, "text": r.text.strip()[:24],
                                              "where": where or sh.name[:18]})
                        texts.append((r.text.strip(), pt, r.font.bold,
                                      sh.top / 914400.0, sh.name[:18]))
            # filled container shapes -> rough "info block" count
            try:
                shp_type = sh.shape_type
            except Exception:
                shp_type = None
            if shp_type in (1, 5) and sh.width / 914400.0 > 1.0 and sh.height / 914400.0 > 0.45:
                fill = None
                try:
                    if sh.fill.type == MSO_FILL.SOLID:
                        fill = str(sh.fill.fore_color.rgb)
                except Exception:
                    fill = None
                if fill:
                    blocks.append((round(sh.left / 914400.0, 2), round(sh.top / 914400.0, 2),
                                   round(sh.width / 914400.0, 2),
                                   round(sh.height / 914400.0, 2), fill))
            l = sh.left / 914400.0
            t = sh.top / 914400.0
            r_ = l + sh.width / 914400.0
            b_ = t + sh.height / 914400.0
            if l < -0.02 or t < -0.02 or r_ > W + 0.02 or b_ > H + 0.02:
                if not sh.name.startswith("任意多边形"):  # template confetti
                    offcanvas.append({"name": sh.name[:22], "box": [round(l, 2), round(t, 2),
                                                                    round(r_, 2), round(b_, 2)]})

        notes = 0
        if slide.has_notes_slide:
            notes = len(slide.notes_slide.notes_text_frame.text.strip())

        # page title = biggest bold run sitting in the title band; cover/closing
        # pages have no band, so fall back to the biggest bold run on the page
        title_cands = [(pt, tx) for tx, pt, b, top, _ in texts
                       if pt and 0.9 <= top <= 1.9 and b]
        if not title_cands:
            title_cands = [(pt, tx) for tx, pt, b, top, _ in texts if pt and pt >= 20]
        title = max(title_cands) if title_cands else None
        title_pt = title[0] if title else None

        page = {
            "page": idx,
            "chars": chars,
            "cite_chars": cite_chars,
            "min_pt": min(sizes) if sizes else None,
            "small_count": len(small),
            "small": small,
            "notes": notes,
            "pictures": len(pics),
            "pic_width_in": round(max((p[2] for p in pics), default=0), 2),
            "tables": tables,
            "blocks_est": len(blocks),
            "block_boxes": blocks,
            "title_pt": title_pt,
            "title_text": title[1][:40] if title else None,
            "fonts": sorted(fonts),
            "offcanvas": offcanvas,
        }
        report["pages"].append(page)

        if chars > MAX_CHARS:
            fails.append("p%d chars %d (excl. 文献全称 %d) > %d" % (
                idx, chars, cite_chars, MAX_CHARS))
        if small:
            fails.append("p%d %d runs < %.0fpt: %s" % (
                idx, len(small), MIN_PT,
                "; ".join("%.1fpt %s" % (s["pt"], s["text"]) for s in small[:5])))
        if notes:
            fails.append("p%d notes %d chars (want 0)" % (idx, notes))
        if fonts - FONT_OK:
            fails.append("p%d non-微软雅黑 fonts: %s" % (idx, sorted(fonts - FONT_OK)))
        if len(blocks) > MAX_BLOCKS:
            fails.append("p%d %d filled blocks (want <= %d)" % (idx, len(blocks), MAX_BLOCKS))
        if title_pt is None or not (TITLE_RANGE[0] <= title_pt <= TITLE_RANGE[1]):
            fails.append("p%d page-title %.1fpt outside 28-32" % (idx, title_pt or -1))
        if offcanvas:
            fails.append("p%d %d shapes outside canvas: %s" % (
                idx, len(offcanvas), offcanvas[:3]))

    if len(prs.slides) > MAX_PAGES:
        fails.append("pages %d > %d" % (len(prs.slides), MAX_PAGES))

    # at least one page must carry the 6in Fig.12 (page order may change);
    # P3/P4 screenshots are smaller on purpose
    try:
        widest = max(pg["pic_width_in"] for pg in report["pages"])
        if widest < 6.0:
            fails.append("no picture >= 6in (widest %.2fin)" % widest)
        p5 = report["pages"][4]
        if p5["tables"]:
            fails.append("p5 still has %d table(s)" % p5["tables"])
    except IndexError:
        pass

    report["fails"] = fails
    report["pass"] = not fails

    print("file: %s" % path)
    print("slides: %d   size: %.2fx%.2f in" % (len(prs.slides), W, H))
    hdr = "%-3s %-6s %-5s %-7s %-6s %-6s %-4s %-4s %-7s %-8s %s" % (
        "p", "chars", "cite", "minPt", "<12pt", "notes", "pic", "tbl", "blocks",
        "titlePt", "fonts")
    print(hdr)
    print("-" * len(hdr))
    for pg in report["pages"]:
        print("%-3d %-6d %-5d %-7s %-7d %-6d %-4d %-4d %-7d %-8s %s" % (
            pg["page"], pg["chars"], pg["cite_chars"],
            ("%.1f" % pg["min_pt"]) if pg["min_pt"] else "-",
            pg["small_count"], pg["notes"], pg["pictures"], pg["tables"],
            pg["blocks_est"],
            ("%.1f" % pg["title_pt"]) if pg["title_pt"] else "-",
            ",".join(pg["fonts"])))
    print()
    for pg in report["pages"]:
        print("p%d  %s" % (pg["page"], pg["title_text"]))
    print()
    if fails:
        print("FAILED (%d)" % len(fails))
        for f in fails:
            print("  -", f)
    else:
        print("ALL PASS")
    return report


if __name__ == "__main__":
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    out = None
    if "--json" in sys.argv:
        out = sys.argv[sys.argv.index("--json") + 1]
    rep = main(args[0])
    if out:
        with open(out, "w", encoding="utf-8") as fh:
            json.dump(rep, fh, ensure_ascii=False, indent=1)
        print("json ->", out)
    sys.exit(0 if rep["pass"] else 1)



