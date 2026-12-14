"""Serial, interleaved comparison on T01. Only standalone JPEG payloads.
Read published JPEGs from an explicit directory. Run as one process on an idle machine.
"""
from pathlib import Path
from tempfile import TemporaryDirectory
from time import perf_counter_ns
from statistics import median
import json,sys,os,hashlib,subprocess as sp
if not __debug__:raise RuntimeError("Enable assertions")
repo=Path(__file__).resolve().parents[1]
folder=Path(sys.argv[1])
tools=repo/'tools'
index=json.loads((repo/'results/sources.json').read_text('utf8'))
sha=lambda b:hashlib.sha256(b).hexdigest()
images=[]
for key in ['T01_01','T01_02']:
    b=(folder/(key+'.jpg')).read_bytes()
    assert sha(b)==next(x['sha256'] for x in index['rows'] if x['id']==key)
    images.append(b)
env=os.environ.copy()
for k in ['ALBJ_REPLAY','PJA_NOASM','PJA_NOAVX2','RPA_AUDIT']:env.pop(k,None)
def trial(model):
    exe=tools/('pja.exe' if model=='pja' else 'model'+model+'.exe')
    def call(*args):
        t=perf_counter_ns()
        sp.run([exe,*args],cwd=d,env=env,stdout=sp.DEVNULL,stderr=sp.PIPE,check=True,timeout=300,
            creationflags=getattr(sp,'CREATE_NO_WINDOW',0))
        return perf_counter_ns()-t
    e=x=n=0
    for blob in images:
        with TemporaryDirectory() as t:
            d=Path(t);(d/'in.jpg').write_bytes(blob)
            e+=call('a','--threads=1','in.jpg','-o','out.pja')
            x+=call('x','--threads=1','out.pja','-o','restored.jpg')
            assert (d/'restored.jpg').read_bytes()==blob
            n+=(d/'out.pja').stat().st_size
    return dict(bytes=n,encodeSec=e/1e9,decodeSec=x/1e9)
models=['pja','5','9','40']
orders=[models[shift:]+models[:shift] for shift in [0,2,1,3]]
out={k:[] for k in models}
for order in orders:
    for k in order:out[k].append(trial(k))
summary={}
for k,r in out.items():
    assert len(set(x['bytes'] for x in r))==1
    summary[k]={v:median(t[v] for t in r) for v in ('encodeSec','decodeSec','bytes')}
print(json.dumps({"group":"T01","inputBytes":sum(map(len,images)),"repeats":len(orders),"orders":orders,
   "scope":"One PJA thread, two independent files, launches and codec I/O included. No field fitting, projection or wrapper.",
   "median":summary,"trials":out},indent=2))
