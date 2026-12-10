# -*- coding: utf-8 -*-
"""收尾两处：P2 标题补全、P7 待确认条加分隔。"""
import io, sys
sys.stdout = io.TextIOWrapper(sys.stdout.buffer, encoding='utf-8')
from pptx import Presentation

SRC = r'组会ppt\第二次组会汇报_协作通感一体化_修订版.pptx'
prs = Presentation(SRC)

def iter_shapes(shapes):
    for sh in shapes:
        if sh.shape_type == 6:
            yield from iter_shapes(sh.shapes)
        else:
            yield sh

EDITS = [
    (1, '本周目标：', '本周目标：读综述、补基础、建基线'),
    (6, '相干协作 增益高但依赖同步 非相干合并 更稳健但上限低',
        '相干协作：增益高但依赖同步；非相干合并：更稳健但上限低'),
]

for idx, old, new in EDITS:
    hit = False
    for sh in iter_shapes(prs.slides[idx].shapes):
        if not sh.has_text_frame:
            continue
        for p in sh.text_frame.paragraphs:
            for r in p.runs:
                if old in r.text:
                    r.text = r.text.replace(old, new)
                    hit = True
                    break
            if hit:
                break
        if hit:
            break
    print(('ok  ' if hit else 'MISS'), idx + 1, new[:30])

prs.save(SRC)
print('saved')
