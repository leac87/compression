"""Check the rendered article and its linked reading edition. Needs pypdf."""
import json,re
from pathlib import Path
from pypdf import PdfReader
if not __debug__:raise RuntimeError('Enable assertions')
root=Path(__file__).resolve().parents[1]
pdf=PdfReader(root/'paper/when-jpeg-sign-predictors-agree.pdf',strict=True)
assert pdf.metadata.author=='Leandro Cota'
assert pdf.metadata.title=='When JPEG sign predictors agree'
assert len(pdf.pages)==8 and len(pdf.outline)==11
assert pdf.outline[-1].title=='References' and not pdf.is_encrypted and not pdf.attachments
tex=(root/'paper/when-jpeg-sign-predictors-agree.tex').read_text('utf8')
assert tex.count(r'\begin{equation}')==13 and tex.count(r'\begin{table}')==12
assert tex.count(r'\begin{figure}')==2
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
assert all(len(t)>2300 for t in pages) and 'Preprint' in pages[0] and '??' not in s
assert all('('+str(i)+')' in s for i in range(1,14))
assert all(f'Figure {i}.' in s for i in (1,2))
assert all(re.search(rf'\[{i}\] ',s) for i in range(1,22))
assert len(re.findall(r'\\tag\{[0-9]+\}',md))==13
urls=set()
for p in pdf.pages:
    for a in p.get('/Annots',[]):
        action=a.get_object().get('/A')
        if action is None or action.get('/S')=='/GoTo':continue
        assert action.get('/S')=='/URI'
        u=action['/URI']
        assert u.startswith('https://') and (u in md or u in tex)
        urls.add(u)
assert set(re.findall(r'\]\((https://[^)]+)\)',md)).issubset(urls)
assert len(urls)>=22
print('OK: PDF metadata, 8 pages, 11 bookmarks, 13 equations, 2 figures, 12 tables, 21 references, links and counts')
