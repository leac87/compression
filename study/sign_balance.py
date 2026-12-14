"""Count sign outcomes on the 32 exploratory camera files. Publish only totals."""
import json,sys,tempfile,hashlib,os,math,struct,subprocess
from pathlib import Path
if not __debug__:raise RuntimeError("Enable assertions")
base=Path(sys.argv[1]).resolve()
samples=json.loads(Path('nativeMeta.json').read_text())[:32]
output=[]
def loss(n,b,p):
    q=b/n
    return n*(q*math.log2(q/p)+(1-q)*math.log2((1-q)/(1-p)))
for r in samples:
    with tempfile.TemporaryDirectory(dir=Path.cwd()) as d:
        path=Path(d)
        source=(Path('native')/(r['id']+'.jpg')).read_bytes()
        assert hashlib.sha256(source).hexdigest()==r['digest']
        (path/'in.jpg').write_bytes(source)
        env=os.environ.copy();env.pop('ALBJ_REPLAY',None);env.pop('RPA_AUDIT',None)
        for m,args in [(33,['a','--threads=1','in.jpg','-o','a.pja']),(1,['x','--threads=1','a.pja','-o','check.jpg'])]:
            e=env.copy()
            if m==33:e['RPA_AUDIT']='stat.bin'
            q=subprocess.run([base/'tools'/('model%d.exe'%m),*args],env=e,cwd=path,timeout=300,capture_output=True,
                             creationflags=getattr(subprocess,'CREATE_NO_WINDOW',0))
            assert q.returncode==0
        assert (path/'check.jpg').read_bytes()==source
        n,w,s=struct.unpack_from('<QQQ',(path/'stat.bin').read_bytes(),36*24)
        assert n>0 and 0<w<n and 0<s<65536*n
        output.append((n,w,s))
n,w,s=map(sum,zip(*output))
print(json.dumps(dict(images=len(samples),events=n,negative=w,sumForecast=s,observed=w/n,forecast=s/(65536*n),
      excessNegativeFiles=sum(w/n>.5 for n,w,s in output),
      pooledHindsightBits=loss(n,w,s/(65536*n)),imageHindsightBits=sum(loss(a,b,c/(65536*a)) for a,b,c in output),
      imageBiasBits=sum(loss(a,b,.5) for a,b,c in output)),indent=2))
