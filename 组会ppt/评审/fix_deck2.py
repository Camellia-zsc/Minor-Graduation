# -*- coding: utf-8 -*-
"""对《第二次组会汇报_修订版》做 5 处文字微调（保留首 run 格式）。"""
import io, sys
sys.stdout = io.TextIOWrapper(sys.stdout.buffer, encoding='utf-8')
from pptx import Presentation

SRC = r'组会ppt\第二次组会汇报_协作通感一体化_修订版.pptx'

# (页序号0基, 匹配子串, 新文本)
EDITS = [
    (1, '本周目标：', '本周目标：读综述、补基础、形成基线'),
    (1, '重点：波形如何同时承载信息与探测', '本周重点：波形如何同时承载信息与探测'),
    (2, '关键点：波形看秩与旁瓣', '关键点：波形要满秩、旁瓣要低'),
    (5, '对应接收合并，也用于 CSI 获取与回波处理', '对应接收合并，也用于信道状态信息（CSI）获取与回波处理'),
    (6, '单节点 / MRT → 多节点非相干 → 相干协作', '单节点 / 最大比传输（MRT）→ 多节点非相干 → 相干协作'),
]

prs = Presentation(SRC)

def iter_shapes(shapes):
    for sh in shapes:
        if sh.shape_type == 6:
            yield from iter_shapes(sh.shapes)
        else:
            yield sh

changed = []
for idx, needle, new in EDITS:
    slide = prs.slides[idx]
    hit = False
    for sh in iter_shapes(slide.shapes):
        if not sh.has_text_frame:
            continue
        if needle not in sh.text_frame.text:
            continue
        # 找到第一个包含 needle 的 run，替换为整段新文本，其余 run 清空
        done = False
        for p in sh.text_frame.paragraphs:
            for r in p.runs:
                if needle in r.text:
                    r.text = r.text.replace(needle, new)
                    done = True
                    break
            if done:
                break
        if not done:
            # 跨 run：把整段文本塞进第一个 run
            p0 = sh.text_frame.paragraphs[0]
            if p0.runs:
                p0.runs[0].text = new
                for r in p0.runs[1:]:
                    r.text = ''
        hit = True
        changed.append((idx + 1, needle[:18], new[:24]))
        break
    if not hit:
        print('!! not found:', idx + 1, needle)

prs.save(SRC)
print('changed', len(changed))
for c in changed:
    print('  p%d: %s -> %s' % c)
