# -*- coding: utf-8 -*-
import sys, io
sys.stdout = io.TextIOWrapper(sys.stdout.buffer, encoding='utf-8')
from pptx import Presentation
prs = Presentation(sys.argv[1])
for i, s in enumerate(prs.slides, 1):
    print(f'===== slide {i}')
    def walk(shapes, ind=' '):
        for sh in shapes:
            if sh.has_table:
                print(ind + '[TABLE]')
                for row in sh.table.rows:
                    print(ind + '  | ' + ' | '.join(c.text.replace('\n', ' ') for c in row.cells))
                continue
            if sh.shape_type == 13:
                print(ind + f'[PIC] {sh.name} y={sh.top/914400:.2f}-{(sh.top+sh.height)/914400:.2f} x={sh.left/914400:.2f}-{(sh.left+sh.width)/914400:.2f}')
                continue
            if sh.has_text_frame and sh.text_frame.text.strip():
                sizes = sorted({r.font.size.pt for p in sh.text_frame.paragraphs for r in p.runs if r.font.size})
                print(ind + f'[{sizes}] ' + sh.text_frame.text.replace('\n', ' ⏎ ')[:160])
    walk(s.shapes)
