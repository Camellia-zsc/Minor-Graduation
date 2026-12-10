# -*- coding: utf-8 -*-
"""轻量 OOXML 完整性检查：关系目标存在、Content_Types 覆盖、notesSlide 残留。"""
import sys, io, zipfile, re, posixpath
sys.stdout = io.TextIOWrapper(sys.stdout.buffer, encoding='utf-8')
p = sys.argv[1]
z = zipfile.ZipFile(p)
names = set(z.namelist())
problems = []

ct = z.read('[Content_Types].xml').decode('utf-8')
defaults = set(re.findall(r'Extension="([^"]+)"', ct))
overrides = set(re.findall(r'PartName="/([^"]+)"', ct))
parts = {n for n in names if not n.endswith('/')}

for part in parts:
    if part == '[Content_Types].xml':
        continue
    ext = part.rsplit('.', 1)[-1].lower()
    if part not in overrides and ext not in defaults:
        problems.append(f'无内容类型: {part}')
for ov in overrides:
    if ov not in names:
        problems.append(f'Override 指向不存在的 part: {ov}')

for rels in [n for n in names if n.endswith('.rels')]:
    base = posixpath.dirname(posixpath.dirname(rels))
    data = z.read(rels).decode('utf-8')
    for target, mode in re.findall(r'Target="([^"]+)"(?:\s+TargetMode="([^"]+)")?', data):
        if mode == 'External':
            continue
        if target.startswith('/'):
            dest = target.lstrip('/')
        else:
            dest = posixpath.normpath(posixpath.join(base, target))
        if dest not in names:
            problems.append(f'{rels} -> 缺失目标 {dest}')

notes_slides = [n for n in names if re.match(r'ppt/notesSlides/notesSlide\d+\.xml$', n)]
slides = [n for n in names if re.match(r'ppt/slides/slide\d+\.xml$', n)]
print('parts:', len(parts))
print('slides:', len(slides), ' notesSlides:', len(notes_slides), ' notesMaster:', any('notesMaster' in n for n in names))
if problems:
    print('PROBLEMS', len(problems))
    for x in problems[:20]:
        print(' -', x)
else:
    print('OK: 关系与内容类型自洽')
