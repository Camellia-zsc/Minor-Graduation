import pdfplumber
from pathlib import Path
p=Path(r'D:\辅修毕设\文献\Liu 等 - 2022 - Integrated Sensing and Communications Toward Dual-Functional Wireless Networks for 6G and Beyond.pdf')
with pdfplumber.open(str(p)) as d:
  for pgno in [2,4,5,6,12,14,17,18,19,20,22,24,25,27,28,29,30,32,33]:
    pg=d.pages[pgno-1]
    print('page',pgno,'images',len(pg.images),'rect',[(round(x['x0']),round(x['top']),round(x['x1']),round(x['bottom'])) for x in pg.images[:10]])
