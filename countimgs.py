import fitz
from pathlib import Path
p=Path(r'D:\辅修毕设\文献\Liu 等 - 2022 - Integrated Sensing and Communications Toward Dual-Functional Wireless Networks for 6G and Beyond.pdf')
d=fitz.open(p)
for i in range(len(d)):
    page=d[i]
    print(i+1, 'images', len(page.get_images(full=True)), 'rects', len(page.get_image_rects(page.get_images(full=True)[0][0])) if page.get_images(full=True) else 0)
