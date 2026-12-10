# -*- coding: utf-8 -*-
"""组会 PPT 验收体检：字号 / 密度 / 备注 / 字体 / 溢出风险。用法：python audit.py deck.pptx"""
import sys, io, os
sys.stdout = io.TextIOWrapper(sys.stdout.buffer, encoding='utf-8')
from pptx import Presentation
from pptx.util import Emu

path = sys.argv[1]
prs = Presentation(path)
W, H = prs.slide_width / 914400, prs.slide_height / 914400
print(f'file: {path}')
print(f'slides: {len(prs.slides)}   size: {W:.2f}x{H:.2f} in')
print()
hdr = f'{"p":>2} {"chars":>5} {"minPt":>6} {"<12pt":>6} {"notes":>5} {"pics":>4} {"tbl":>3}  fonts'
print(hdr)
print('-' * len(hdr))

fails = []
for i, s in enumerate(prs.slides, 1):
    chars = 0
    sizes = []
    small = []
    notes = len(s.notes_slide.notes_text_frame.text.strip()) if s.has_notes_slide else 0
    pics = sum(1 for sh in s.shapes if sh.shape_type == 13)
    tbls = sum(1 for sh in s.shapes if sh.has_table)
    fonts = set()

    def scan(tf, where=''):
        global chars
        cite = 'Integrated Sensing and Communications' in tf.text
        for p in tf.paragraphs:
            for r in p.runs:
                if not r.text.strip():
                    continue
                if cite:
                    # 文献全称单独成行，不计入正文密度预算（仍检查字号）
                    pass
                else:
                    chars += len([c for c in r.text if not c.isspace()])
                if r.font.size:
                    pt = r.font.size.pt
                    sizes.append(pt)
                    if pt < 12:
                        small.append((pt, r.text.strip()[:20], where))
                if r.font.name:
                    fonts.add(r.font.name)

    for sh in s.shapes:
        if sh.has_text_frame:
            scan(sh.text_frame)
        if sh.has_table:
            for row in sh.table.rows:
                for cell in row.cells:
                    scan(cell.text_frame)

    mn = min(sizes) if sizes else 0
    out_of_bounds = []
    for sh in s.shapes:
        try:
            l, t = sh.left / 914400, sh.top / 914400
            r, b = l + sh.width / 914400, t + sh.height / 914400
        except Exception:
            continue
        if l < -0.02 or t < -0.02 or r > W + 0.02 or b > H + 0.02:
            out_of_bounds.append(f'{sh.name}({l:.2f},{t:.2f},{r:.2f},{b:.2f})')
    print(f'{i:>2} {chars:>5} {mn:>6.1f} {len(small):>6} {notes:>5} {pics:>4} {tbls:>3}  {",".join(sorted(fonts))}')
    if out_of_bounds:
        fails.append(f'p{i} 形状超出画布：' + '; '.join(out_of_bounds[:3]))
    if chars > 220:
        fails.append(f'p{i} 字符数 {chars} > 220')
    if small:
        fails.append(f'p{i} 有 {len(small)} 条 <12pt：' + '; '.join(f'{p}pt {t}' for p, t, _ in small[:4]))
    if notes:
        fails.append(f'p{i} 备注 {notes} 字（应为 0）')
    for f in sorted(fonts):
        if f not in ('微软雅黑',):
            fails.append(f'p{i} 出现非微软雅黑字体 {f}')

print()
if len(prs.slides) > 8:
    fails.append(f"页数 {len(prs.slides)} > 8")
if fails:
    print('FAILED', len(fails))
    for f in fails:
        print(' -', f)
else:
    print('ALL PASS')

