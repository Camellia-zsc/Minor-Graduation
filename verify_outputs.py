from pathlib import Path
import re,json
out=Path(r'D:\辅修毕设\产出')
text=(out/'02_Liu_2022_中英对照全文翻译与解读.md').read_text(encoding='utf-8')
anchors=list(re.finditer(r'<a id="(S\d{3})"></a>',text))
issues=[]
for n,m in enumerate(anchors):
    chunk=text[m.start():anchors[n+1].start() if n+1<len(anchors) else len(text)]
    if '**Original**' not in chunk or '**中文翻译**' not in chunk:
        issues.append(m.group(1))
sm=json.loads((out/'02_Liu_2022_source_map.json').read_text(encoding='utf-8'))
print('anchor_blocks',len(anchors),'issues',issues)
print('source_map_blocks',len(sm['blocks']))
for f in [out/'00_毕设入门说明.md',out/'01_通感一体化领域知识库与术语表.md',out/'02_Liu_2022_中英对照全文翻译与解读.md',out/'02_Liu_2022_source_map.json',out/'02_Liu_2022_translation_notes.md',out/'README.md']:
 print(f.name,f.stat().st_size)
