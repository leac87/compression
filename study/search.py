"""Exercise the actual RPJA 0.9.1 --best search client on all native pairs.
Run only inside the private study directory after the M9 payload study.
Argument 1 is the extracted client directory. Argument 2 is the worker count.
A local cache enables resumption. Share only the final summary after review.
"""
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
from tempfile import TemporaryDirectory
import hashlib,json,os,struct,sys,subprocess as sp
from report import rates,stat
if not __debug__:raise RuntimeError("Enable assertions")
exe=Path(sys.argv[1]).resolve()/'rpja.exe'
assert exe.is_file() and Path(os.environ['RPJA_PYTHON']).is_file()
meta={r['id']:r for r in json.loads(Path('nativeMeta.json').read_text())}
pairs=json.loads(Path('nativePairs.json').read_text())
m=rates('native','9')
cache=Path('search-private')
cache.mkdir(exist_ok=True)
def fixed(i,j):
    def n(a,b=None):return m[a,b]['n']+m[a,b]['side']
    return 142+min(n(i)+n(j),n(i)+n(j,i),n(j)+n(i,j))
def run(pair):
    i,j=pair
    key=hashlib.sha256(exe.read_bytes()+''.join(meta[k]['digest'] for k in pair).encode()).hexdigest()
    log=cache/(key+'.json')
    if log.exists():return json.loads(log.read_text())
    with TemporaryDirectory(dir=cache.resolve()) as td:
        tmp=Path(td)
        def call(*args):
            env=os.environ.copy()
            env['TEMP']=env['TMP']=td
            for k in ('ALBJ_REPLAY','PJA_NOASM','PJA_NOAVX2','RPA_AUDIT','PYTHONPATH'):env.pop(k,None)
            q=sp.run([exe,*args],env=env,cwd=td,capture_output=True,timeout=1800,
                     creationflags=getattr(sp,'CREATE_NO_WINDOW',0))
            if q.returncode:raise ValueError('client command failed')
            return q.stderr
        for name,k in zip(['a.jpg','b.jpg'],pair):
            blob=(Path('native')/(k+'.jpg')).read_bytes()
            assert hashlib.sha256(blob).hexdigest()==meta[k]['digest']
            (tmp/name).write_bytes(blob)
        msg=call('--best','search','trial.rpa','a.jpg','b.jpg')
        assert msg.count(b'Testing reference')==12
        call('unpack','trial.rpa','restored')
        for name in ['a.jpg','b.jpg']:assert (tmp/name).read_bytes()==(tmp/'restored'/name).read_bytes()
        b=(tmp/'trial.rpa').read_bytes()
        assert b[:8] in (b'RPJA0040',b'RPJA0009') and b[8:12]==struct.pack('<I',2)
        assert hashlib.sha256(b[:-32]).digest()==b[-32:]
        off=12
        step=0
        for index in (0,1):
            size,kind,parent,raw,n=struct.unpack_from('<BBHII',b,off)
            assert size==5 and kind in (21,22)
            off+=44+size
            if kind==22:
                assert index==1 and parent==0
                side=off+4
                q=side+1+128*b[side].bit_count()
                assert b[q:q+3]==b'MS2'
                step=b[q+7]
                assert step in (40,64,96)
            off+=n
        assert off+32==len(b)
        r=dict(model=int(b[4:8]),size=len(b),step=step,skipped=msg.count(b'Skipping unavailable'))
        log.write_text(json.dumps(r))
        return r
with ThreadPoolExecutor(max_workers=int(sys.argv[2])) as workers:
    results=[]
    for k,t in enumerate(workers.map(run,pairs)):
        results.append(t)
        if (k+1)%5==0 or not k:print('verified',k+1,file=sys.stderr,flush=True)
rows=[(int(meta[i]['sec']//86400),fixed(i,j),v['size']) for (i,j),v in zip(pairs,results,strict=True)]
def histogram(k,values):return {str(x):sum(v[k]==x for v in results) for x in values}
out=dict(archives=len(results),restored=2*len(results),allExact=True,attemptedFields=12*len(results),
         skippedFields=sum(v['skipped'] for v in results),model=histogram('model',[9,40]),
         step=histogram('step',[0,40,64,96]),vsFixed=stat(rows))
print(json.dumps(out,indent=2))
