"""Check the rendered article and its linked reading edition. Needs pypdf."""
import json,re
from pathlib import Path
from pypdf import PdfReader
if not __debug__:raise RuntimeError('Enable assertions')
root=Path(__file__).resolve().parents[1]
pdf=PdfReader(root/'paper/when-jpeg-sign-predictors-agree.pdf',strict=True)
assert pdf.metadata.author=='Leandro Cota'
assert pdf.metadata.title=='When JPEG sign predictors agree'
assert len(pdf.pages)==len(pdf.outline)==15
md=(root/'paper/README.md').read_text('utf8')
pages=[p.extract_text() for p in pdf.pages]
s='\n'.join(pages)
for content in (md,s):
    for bad in ('pending','LAYOUT DRAFT','et al..','\ufffd','\x00','TODO','FIXME'):
        assert bad not in content,bad
    for required in ['5,516,167','589,824','730,147','Leandro Cota','OpenAI Codex','608','480/0/0']:
        assert required in content,required
    for i in range(1,13):assert f"Table {i}." in content
    for i in range(1,22):assert f"[{i}] " in content
    read=lambda p:json.loads((root/p).read_text('utf-8-sig'))
    for cohort in read('study/aggregate.json').values():
        for v in [cohort['raw'],cohort['solo']['pja_9']['actual'],cohort['paired']['9']['same']['actual']]:
            assert f'{v:,}' in content
    assert "{:,}".format(read('study/search.json')['vsFixed']['saved']) in content
assert all('RESEARCH PREPRINT' in t and len(t)>1800 for t in pages)
assert len(re.findall(r'\\tag\{[0-9]+\}',md))==13
urls=set()
for p in pdf.pages:
    for a in p.get('/Annots',[]):
        u=a.get_object()['/A']['/URI']
        assert u.startswith('https://') and u in md
        urls.add(u)
assert len(urls)>=22
print('OK: PDF metadata, 15 pages and bookmarks, 13 numbered equations in Markdown, 12 tables, 21 references and aggregate counts')
