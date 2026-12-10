from pathlib import Path
import json,re
out=Path(r'D:\辅修毕设\产出')
p=out/'02_Liu_2022_中英对照全文翻译与解读.md'
t=p.read_text(encoding='utf-8')
print('paper chars',len(t),'Original',t.count('**Original**'),'Chinese',t.count('**中文翻译**'),'anchors',len(re.findall(r'<a id="S\d{3}"></a>',t)))
for h in ['## I 引言','## II 应用与产业进展','## III 通信感知一体化中的性能折中','## IV 通感一体化波形设计','## V 接收信号处理','## VI 通信辅助感知：感知网络','## VII 感知辅助通信','## VIII 通感一体化与其他新兴技术的结合','## IX 结论']:
 print(h, h in t)
sm=json.loads((out/'02_Liu_2022_source_map.json').read_text(encoding='utf-8'))
print('source blocks',len(sm['blocks']),'pages',len(sm['pages']),'figures',len(sm['figures']))
print('json ok')
