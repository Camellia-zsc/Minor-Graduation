import pdfplumber
import pathlib
root = pathlib.Path(r'D:\辅修毕设\文献')
for p in sorted(root.glob('*.pdf')):
    with pdfplumber.open(str(p)) as d:
        txt = '\n'.join((pg.extract_text() or '') for pg in d.pages)
    print(p.name, 'pages=', len(d.pages), 'chars=', len(txt))
    print('first=', repr(txt[:400].replace('\n', ' ')))
    print('last=', repr(txt[-300:].replace('\n', ' ')))
