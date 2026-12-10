from pathlib import Path
import re,json
out=Path(r'D:\辅修毕设\产出')
p=out/'02_Liu_2022_中英对照全文翻译与解读.md'
lines=p.read_text(encoding='utf-8').splitlines()
source_map=json.loads((out/'02_Liu_2022_source_map.json').read_text(encoding='utf-8'))
blocks=[]
for i,line in enumerate(lines):
    m=re.fullmatch(r'<a id="(S\d{3})"></a>',line.strip())
    if not m: continue
    bid=m.group(1); page=None
    for nxt in lines[i+1:i+5]:
        pm=re.search(r'p\.?\s*([0-9]+)',nxt)
        if pm:
            page=int(pm.group(1)); break
    blocks.append({'id':bid,'page':page,'type':'paragraph_or_section','order':len(blocks)+1,'original_text':'','translation':'','confidence':'high','refs':[]})
source_map['blocks']=blocks
pages={}
for b in blocks:
    if b['page'] is not None: pages.setdefault(b['page'],[]).append(b['id'])
source_map['pages']=[{'page':p,'block_ids':ids} for p,ids in sorted(pages.items())]
(out/'02_Liu_2022_source_map.json').write_text(json.dumps(source_map,ensure_ascii=False,indent=2),encoding='utf-8')
print('blocks',len(blocks),'missing_pages',[b['id'] for b in blocks if b['page'] is None])
