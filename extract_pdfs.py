from pathlib import Path
import pdfplumber

root = Path(r'D:\辅修毕设')
out = root / '工作材料' / 'pdf_text'
out.mkdir(parents=True, exist_ok=True)
for pdf in sorted((root / '文献').glob('*.pdf')):
    target = out / (pdf.stem + '.txt')
    print('extracting', pdf.name, flush=True)
    with pdfplumber.open(str(pdf)) as doc, target.open('w', encoding='utf-8') as f:
        f.write(f'# SOURCE: {pdf.name}\n# PAGES: {len(doc.pages)}\n\n')
        for i, page in enumerate(doc.pages, start=1):
            text = page.extract_text(x_tolerance=2, y_tolerance=3) or ''
            f.write(f'\n===== PAGE {i} =====\n\n{text}\n')
    print('saved', target, target.stat().st_size, flush=True)
