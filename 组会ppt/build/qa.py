# -*- coding: utf-8 -*-
"""Make a 2/3-scaled copy of a deck so the LibreOffice preview (which paints at 1.5x)
shows the true full-slide layout.  QA only - never deliver this file."""
import sys
from pathlib import Path
from pptx import Presentation
from pptx.enum.shapes import MSO_SHAPE_TYPE

K = 2.0 / 3.0


def sfont(f, k=K):
    if f is not None and f.size is not None:
        f.size = f.size * k


def scale_text_frame(tf):
    for p in tf.paragraphs:
        if p.line_spacing is not None and not isinstance(p.line_spacing, float):
            try:
                p.line_spacing = p.line_spacing * K
            except TypeError:
                pass
        if p.space_before is not None:
            p.space_before = p.space_before * K
        if p.space_after is not None:
            p.space_after = p.space_after * K
        for r in p.runs:
            sfont(r.font)


def scale_shape(shp):
    for attr in ("left", "top", "width", "height"):
        v = getattr(shp, attr, None)
        if v is not None:
            setattr(shp, attr, int(v * K))
    if shp.shape_type == MSO_SHAPE_TYPE.GROUP:
        # child coordinates live in the group's own space: scaling ext is enough
        for child in shp.shapes:
            if child.has_text_frame:
                scale_text_frame(child.text_frame)
        return
    if shp.has_text_frame:
        scale_text_frame(shp.text_frame)
    if getattr(shp, "has_table", False) and shp.has_table:
        tbl = shp.table
        for col in tbl.columns:
            col.width = int(col.width * K)
        for row in tbl.rows:
            row.height = int(row.height * K)
        for row in tbl.rows:
            for cell in row.cells:
                for p in cell.text_frame.paragraphs:
                    for r in p.runs:
                        sfont(r.font)
    try:
        if shp.line.width is not None:
            shp.line.width = shp.line.width * K
    except Exception:
        pass


def main(src, dst):
    prs = Presentation(src)
    for layout in prs.slide_layouts:
        for shp in layout.shapes:
            scale_shape(shp)
    for slide in prs.slides:
        for shp in slide.shapes:
            scale_shape(shp)
    prs.save(dst)
    print("qa copy:", dst)


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
