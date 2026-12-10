# -*- coding: utf-8 -*-
import sys, io
sys.stdout = io.TextIOWrapper(sys.stdout.buffer, encoding='utf-8')
from pptx import Presentation
prs = Presentation(sys.argv[1])
for i, s in enumerate(prs.slides, 1):
    print(f'===== slide {i}')
    def walk(shapes, ind=' ', depth=0):
        for sh in shapes:
            if sh.shape_type == 6:  # group
                print(ind + f'[GROUP {sh.name}]')
                if depth < 4:
                    walk(sh.shapes, ind + '  ', depth + 1)
                continue
            if sh.has_table:
                print(ind + '[TABLE]')
                for row in sh.table.rows:
                    print(ind + '  | ' + ' | '.join(c.text.replace('\n', ' ') for c in row.cells))
                continue
            if sh.shape_type == 13:
                print(ind + f'[PIC] {sh.name}')
                continue
            if sh.has_text_frame and sh.text_frame.text.strip():
                sizes = sorted({r.font.size.pt for p in sh.text_frame.paragraphs for r in p.runs if r.font.size})
                print(ind + f'[{sizes}] ' + sh.text_frame.text.replace('\n', ' ⏎ ')[:200])
    walk(s.shapes)
