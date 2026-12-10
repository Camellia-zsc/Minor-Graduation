# -*- coding: utf-8 -*-
"""Per-page text diff: new deck vs the author's base, page by page.

Mapping (0-based): new[0..2] == base[0..2]; new[3] is the brand-new 背景 page
(skipped); new[4..5] == base[3..4]; new[6..7] == base[6..7].
The page-number text box is excluded because it is renumbered on purpose.
"""
import sys
from pptx import Presentation

BASE = r"D:\辅修毕设\组会ppt\评审\work\base_r13.pptx"
NEW = r"D:\辅修毕设\组会ppt\第一次组会汇报_协作通感一体化_R13.pptx"
MAP = {0: 0, 1: 1, 2: 2, 4: 3, 5: 4, 6: 6, 7: 7}
SKIP = {"TextBox 11"}


def texts(slide):
    out = {}
    for sh in slide.shapes:
        if sh.name in SKIP:
            continue
        if sh.has_text_frame and sh.text_frame.text.strip():
            out[(sh.name, round(sh.left / 914400.0, 2), round(sh.top / 914400.0, 2))] = \
                sh.text_frame.text
    return out


def main():
    base = Presentation(BASE)
    new = Presentation(NEW)
    if len(new.slides) != 8:
        print("ERROR: expected 8 slides, got", len(new.slides))
        return 1
    total = 0
    for ni, bi in sorted(MAP.items()):
        a, b = texts(base.slides[bi]), texts(new.slides[ni])
        diffs = []
        for k in sorted(set(a) | set(b)):
            if a.get(k) != b.get(k):
                diffs.append((k, a.get(k), b.get(k)))
        total += len(diffs)
        print("page %d (new) vs page %d (base): %d diff(s)" %
              (ni + 1, bi + 1, len(diffs)))
        for k, av, bv in diffs:
            print("   %s\n     base: %r\n     new : %r" % (k[0], av, bv))
    print("\nTOTAL TEXT DIFFS:", total)
    return 0 if total == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
