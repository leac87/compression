"""Join aggregate independent DCT counts with the public and 32-file probe."""
from pathlib import Path
import sys,json
if not __debug__:raise RuntimeError('Assertions must be enabled')
root=Path(__file__).resolve().parents[1]
load=lambda p:json.loads(Path(p).read_text('utf-8-sig'))
probe=load('balance.json')
lib=load('independentsigns.json')
aux=load('auxiliary.json')
c=load(root/'results/calibration.json')['table']['all']['counters'][36]
pub=dict(events=c[0],negative=c[1],sumForecast=c[2])
out={'jpeglib':lib['binding'],'libjpeg':lib['libjpeg']}
for label,p in [('native',probe),('public',pub)]:
    a=lib[label];b=aux[label]
    for key in ('events','negative'):
        assert a[key]+b[key]==p[key]
    assert sum(sum(z) for z in a['byMagnitude'])==a['events']
    assert sum(z[1] for z in a['byMagnitude'])==a['negative']
    out[label]=dict(codec=p,primary=a,auxiliary=b)
print(json.dumps(out,indent=2))
