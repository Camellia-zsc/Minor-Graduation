from pathlib import Path
import re,json
out=Path(r'D:\辅修毕设\产出')
paper=out/'02_Liu_2022_中英对照全文翻译与解读.md'
text=paper.read_text(encoding='utf-8')
blocks=[]
for m in re.finditer(r'<a id="(S\d{3})"></a>\s+(?:###\s+[^\n]+\n\s*)?\*\*(?:来源|Source)[^\n]*', text):
    bid=m.group(1); line=m.group(0).splitlines()[-1]
    pm=re.search(r'p\.?\s*([0-9]+)',line)
    blocks.append({'id':bid,'page':int(pm.group(1)) if pm else None,'type':'paragraph_or_section','order':len(blocks)+1,'original_text':'','translation':'','confidence':'high','refs':[]})
source_map=json.loads((out/'02_Liu_2022_source_map.json').read_text(encoding='utf-8'))
source_map['blocks']=blocks
pages={}
for b in blocks:
    if b['page'] is not None: pages.setdefault(b['page'],[]).append(b['id'])
source_map['pages']=[{'page':p,'block_ids':ids} for p,ids in sorted(pages.items())]
source_map['glossary']=[{'term':'Integrated Sensing and Communications','translation':'通信感知一体化','note':'ISAC，简称通感一体化'},{'term':'beamforming','translation':'波束成形','note':'与 precoding 区分'},{'term':'precoding','translation':'预编码','note':'发射端空间处理'},{'term':'coherent transmission','translation':'相干传输','note':'节点间时间和载波相位关系校准'},{'term':'coordination gain','translation':'协同增益','note':'感知和通信相互辅助带来的收益'}]
(out/'02_Liu_2022_source_map.json').write_text(json.dumps(source_map,ensure_ascii=False,indent=2),encoding='utf-8')
print('blocks',len(blocks),'pages',len(pages))
