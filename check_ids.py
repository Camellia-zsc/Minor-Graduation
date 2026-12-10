from pathlib import Path
import re,json
text=Path(r'D:\辅修毕设\产出\02_Liu_2022_中英对照全文翻译与解读.md').read_text(encoding='utf-8')
all_ids=re.findall(r'<a id="(S\d{3})"></a>',text)
sm=json.loads(Path(r'D:\辅修毕设\产出\02_Liu_2022_source_map.json').read_text(encoding='utf-8'))
ids=[b['id'] for b in sm['blocks']]
print('missing', [x for x in all_ids if x not in ids])
