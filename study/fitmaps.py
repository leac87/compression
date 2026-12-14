"""Fit each public or private pairing locally. Side maps are private outputs."""
import sys,time,json,subprocess as sp
from pathlib import Path
from tempfile import TemporaryDirectory
from benchmark import call
root=Path(sys.argv[1]).resolve();python=Path(sys.argv[2]).resolve()
maps=Path('maps');maps.mkdir(exist_ok=True)
t0=time.monotonic()
for alias in ['native','derived']:
    pairs=json.loads(Path(alias+'Pairs.json').read_text())
    n=0;fails=0
    for i,j in [d for a,b in pairs for d in [(b,a),(a,b)]]:
        dest=maps/(i+'-'+j+'.field')
        if dest.exists(): continue
        src=Path(alias)/(i+'.jpg');ref=Path(alias)/(j+'.jpg')
        with TemporaryDirectory(dir=Path.cwd()) as d:
            grid=Path(d)/'grid'
            try:
                call(python,root/'scripts/align.py',src,ref,grid,320)
                call(root/'tools/projector.exe','field',src,Path(d)/'f','mesh',ref,grid)
                (Path(d)/'f').replace(dest)
            except Exception:fails+=1
        n+=1
        if n%20==0 or n==2*len(pairs):print(alias,n,fails,round(time.monotonic()-t0,2),flush=True)
