from pathlib import Path
import re, json
out=Path(r'D:\辅修毕设\产出')
paper=out/'02_Liu_2022_中英对照全文翻译与解读.md'
text=paper.read_text(encoding='utf-8')
blocks=[]
for m in re.finditer(r'<a id="(S\d{3})"></a>\s*###?[^\n]*\n?\s*\*\*(?:来源|Source)[^\n]*', text):
    bid=m.group(1)
    start=m.start()
    heading=text[start:text.find('\n', start)]
    source_line=text[m.start():text.find('\n',m.start())]
    page_match=re.search(r'p\.?\s*([0-9]+)', source_line)
    blocks.append({'id':bid,'page':int(page_match.group(1)) if page_match else None,'type':'section_or_paragraph','order':len(blocks)+1,'original_text':'','translation':'','confidence':'high','refs':[]})
# captions
figs=[
('F001',2,'Fig. 1','图 1','未来无线网络中的通信感知一体化技术'),
('F002',4,'Fig. 2','图 2','感知与通信的相互作用及历史演进'),
('F003',5,'Fig. 3','图 3','通感一体化技术框架与本文结构'),
('F004',11,'Fig. 4','图 4','状态相关信道中的信息传输与单基地 ISAC 信道'),
('F005',12,'Fig. 5','图 5','联合无源感知与通信、联合有源感知与多用户通信'),
('F006',14,'Fig. 6','图 6','雷达感知分辨单元'),
('F007',15,'Fig. 7','图 7','感知与通信信道中的非视距路径折中'),
('F008',16,'Fig. 8','图 8','时分方式下的目标识别与通信'),
('F009',18,'Fig. 9','图 9','基于旁瓣控制的 ISAC 波束成形'),
('F010',18,'Fig. 10','图 10','基于索引调制的 ISAC 信令'),
('F011',19,'Fig. 11','图 11','基于 OFDM 的 ISAC 信令处理流程'),
('F012',21,'Fig. 12','图 12','联合设计下的感知与通信性能折中'),
('F013',22,'Fig. 13','图 13','通感一体化接收机的一般结构'),
('F014',24,'Fig. 14','图 14','5G NR 中的 SSB 模式和信号结构'),
('F015',27,'Fig. 15','图 15','用于网络化感知的 C-RAN 架构'),
('F016',28,'Fig. 16','图 16','反馈式波束训练与 ISAC 波束预测帧结构'),
('F017',29,'Fig. 17','图 17','ISAC 赋能的车路协同下行系统'),
('F018',30,'Fig. 18','图 18','ISAC 波束跟踪与纯通信波束跟踪的可达速率对比'),
('F019',32,'Fig. 19','图 19','ISAC 与边缘智能结合'),
('F020',33,'Fig. 20','图 20','RIS 支持的 ISAC'),
('F021',33,'Fig. 21','图 21','无人机与 ISAC')]
source_map={'paper':{'title':'Integrated Sensing and Communications: Toward Dual-Functional Wireless Networks for 6G and Beyond','venue':'IEEE Journal on Selected Areas in Communications, 2022, 40(6): 1728-1767','source_type':'pdf','language':'en','source_path':r'D:\辅修毕设\文献\Liu 等 - 2022 - Integrated Sensing and Communications Toward Dual-Functional Wireless Networks for 6G and Beyond.pdf'},'blocks':blocks,'pages':[],'figures':[{'id':fid,'page':page,'caption_id':f'C{idx:03d}','image_path':'','bbox':[],'placement_hint':'near_first_mention','placed_after':'','alt_text':f'{figid} {zh}'} for idx,(fid,page,figid,zh,title) in enumerate(figs,1)],'glossary':[]}
# pages from anchors
pages={}
for b in blocks:
    if b['page'] is not None: pages.setdefault(b['page'],[]).append(b['id'])
source_map['pages']=[{'page':p,'block_ids':ids} for p,ids in sorted(pages.items())]
(out/'02_Liu_2022_source_map.json').write_text(json.dumps(source_map,ensure_ascii=False,indent=2),encoding='utf-8')
notes='''# 翻译与阅读说明\n\n- 输入文件为用户提供的可提取文本 PDF，共 40 页。正文主体覆盖第 1 至 33 页。\n- 已建立中英对照正文、专业术语基准、章节锚点和图表标题阅读提示。\n- 论文正文中的公式、变量、缩写和引用编号尽量保持原样。PDF 的双栏文本提取在少数公式和图表附近存在阅读顺序混杂，公式以可读形式重新排版。\n- 原论文第 34 页起的参考文献保留英文书目信息，未逐条翻译参考文献标题。作者简介、基金信息和投稿元数据未纳入正文学习主线。\n- 图表暂以标题、中文译名、来源页码和阅读提示呈现，图像仍可直接回看用户提供的原 PDF。\n- 后续如果需要把全文排版成 Word，可据本 Markdown 的稳定锚点继续制作。\n'''
(out/'02_Liu_2022_translation_notes.md').write_text(notes,encoding='utf-8')
print('blocks',len(blocks),'figs',len(figs),'paper chars',len(text))
