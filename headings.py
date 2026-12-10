from pathlib import Path
import re
for p in sorted((Path(r'D:\辅修毕设')/'工作材料'/'pdf_text').glob('*.txt')):
    if 'Liu 等 - 2022' in p.name: continue
    print('\n---', p.name, '---')
    lines=p.read_text(encoding='utf-8').splitlines()
    for i,line in enumerate(lines):
        s=line.strip()
        if re.match(r'^(\d+(?:\.\d+)*\s+|第\s*\d+\s*章|参考文献|结论|展望|总结|3 结束语|4 结语|5 结论)', s) and len(s)<160:
            print(i+1, s)
