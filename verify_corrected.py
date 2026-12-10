from pathlib import Path
import re
p=Path(r'D:\辅修毕设\产出\02_Liu_2022_逐段中英对照校正版.md')
t=p.read_text(encoding='utf-8')
print('chars',len(t),'anchors',len(re.findall(r'<a id="C\d{3}"></a>',t)),'original',t.count('**Original**'),'translation',t.count('**中文翻译**'))
for name in ['C001','C005','C008','C011','C014','C030','C031']:
 print(name, f'<a id="{name}"></a>' in t)
