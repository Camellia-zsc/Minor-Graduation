# -*- coding: utf-8 -*-
"""Layout audit for the revised 2nd deck: chars, min font, <12pt, off-canvas,
text overlaps, fonts."""
import sys
import zipfile

from pptx import Presentation

PATH = sys.argv[1] if len(sys.argv) > 1 else \
    r"D:\辅修毕设\组会ppt\第二次组会汇报_协作通感一体化_修订版.pptx"
E = 914400.0
W, H = 13.333, 7.5


def walk(shapes, group=""):
    for sh in shapes:
        if sh.shape_type == 6:
            for item in walk(sh.shapes, sh.name):
                yield item
        else:
            yield sh, group


def main():
    z = zipfile.ZipFile(PATH)
    names = z.namelist()
    print("parts %d  notesSlide %d  dup %d" %
          (len(names), len([n for n in names if "notesSlide" in n]),
           len(names) - len(set(names))))
    prs = Presentation(PATH)
    print("slides", len(prs.slides))
    total_bad = 0
    for i, slide in enumerate(prs.slides, 1):
        mins, fonts, boxes, off, chars = [], set(), [], [], 0
        for sh, g in walk(slide.shapes):
            l, t = sh.left / E, sh.top / E
            r, b = l + sh.width / E, t + sh.height / E
            if (l < -0.02 or t < -0.02 or r > W + 0.02 or b > H + 0.02) \
                    and not sh.name.startswith("任意多边形"):
                off.append(sh.name)
            if not (sh.has_text_frame and sh.text_frame.text.strip()):
                continue
            chars += len(sh.text_frame.text.replace("\x0b", ""))
            boxes.append((l, t, r, b, sh.text_frame.text.replace("\x0b", " ")[:8]))
            for para in sh.text_frame.paragraphs:
                for run in para.runs:
                    if run.text.strip() and run.font.size:
                        mins.append(run.font.size.pt)
                    if run.font.name:
                        fonts.add(run.font.name)
        pairs = []
        for a in range(len(boxes)):
            for b2 in range(a + 1, len(boxes)):
                x0, y0, x1, y1, n0 = boxes[a]
                u0, v0, u1, v1, n1 = boxes[b2]
                if min(x1, u1) - max(x0, u0) > 0.05 and min(y1, v1) - max(y0, v0) > 0.05:
                    pairs.append((n0, n1))
        low = [m for m in mins if m < 12]
        total_bad += len(low) + len(off) + len(pairs)
        print("p%d chars=%3d minPt=%.1f <12pt=%d off=%d %s overlaps=%d %s fonts=%s"
              % (i, chars, min(mins) if mins else 0.0, len(low), len(off),
                 off[:3], len(pairs), pairs[:3], ",".join(sorted(fonts))))
    print("TOTAL ISSUES:", total_bad)


if __name__ == "__main__":
    main()
