"""Apply the published 32-image rule to the local selection set. Does not fit weights."""
from pathlib import Path
import json,sys
from report import rates
if not __debug__:raise RuntimeError('Assertions are required')
rows=json.loads(Path('nativeMeta.json').read_text())
assert [r['digest'] for r in rows]==sorted(r['digest'] for r in rows)
assert len(rows)>=129
def total(model):
    d=rates('native',model)
    return sum(d[x['id'],None]['n'] for x in rows[:32])
choices=['36','37','38','39','40']
totals={k:total(k) for k in ['9',*choices]}
selected=min(choices,key=lambda k:(totals[k],int(k)))
if '--id' in sys.argv:print(selected)
else:print(json.dumps({'totals':totals,'chosen':selected},indent=2))
