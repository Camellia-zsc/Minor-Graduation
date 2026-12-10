import re
from pathlib import Path
p=Path(r'D:\辅修毕设\工作材料\pdf_text\Liu 等 - 2022 - Integrated Sensing and Communications Toward Dual-Functional Wireless Networks for 6G and Beyond.txt')
for i,line in enumerate(p.read_text(encoding='utf-8').splitlines(),1):
    if re.search(r'\b(?:I|II|III|IV|V|VI|VII|VIII|IX)\.', line):
        print(i, line)
