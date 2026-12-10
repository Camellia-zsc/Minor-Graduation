from pathlib import Path
p=Path(r'D:\辅修毕设\产出\02_波束成形设计方案地图.md')
t=p.read_text(encoding='utf-8')
print('chars',len(t),'sections',t.count('\n## '),'refs',t.count('DOI'))
for term in ['MRT','RZF','零空间投影','波束图匹配','混合模拟-数字','Cell-free','CCP']:
 print(term, term in t)
