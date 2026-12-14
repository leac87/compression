"""Offline, resumable experiment. Only use controlled, local JPEG directories.
The job ledger is private. Every measured payload must decode in a new process."""
import os,sys,time,json,subprocess as sp,concurrent.futures as cf,hashlib,struct,shutil
from pathlib import Path
from tempfile import TemporaryDirectory
H=lambda b:hashlib.sha256(b).hexdigest()
def call(*args,projection=None):
    env=os.environ.copy();env.pop('ALBJ_REPLAY',None)
    if projection:env['ALBJ_REPLAY']=str(projection)
    q=sp.run([str(i) for i in args],env=env,stdout=sp.DEVNULL,stderr=sp.DEVNULL,timeout=300,creationflags=getattr(sp,'CREATE_NO_WINDOW',0))
    if q.returncode:raise RuntimeError(Path(args[0]).stem+' '+str(q.returncode))
def task(work):
    i,j=work
    path=(originals/(i+'.jpg')).resolve()
    with TemporaryDirectory(dir=base) as t:
        tmp=Path(t).resolve()
        src=tmp/'in.jpg';src.write_bytes(path.read_bytes())
        if H(src.read_bytes())!=info[i]['digest']:raise ValueError('input changed')
        flow=None;nb=0;fdig=None
        if j:
            parent=(originals/(j+'.jpg')).resolve()
            if H(parent.read_bytes())!=info[j]['digest']:raise ValueError('parent changed')
            field=maps/(i+'-'+j+'.field')
            if os.environ.get('WAIT_FOR_MAP')=='1':
                deadline=time.monotonic()+900
                while not field.exists() and time.monotonic()<deadline:time.sleep(2)
            if not field.exists():
                grid=tmp/'flow'
                call(python,root/'scripts'/'align.py',src,parent,grid,320)
                call(tools/'projector.exe','field',src,tmp/'mesh','mesh',parent,grid)
                shutil.copy(tmp/'mesh',field)
            nb=4+field.stat().st_size
            fdig=H(field.read_bytes())
            flow=tmp/'proj'
            call(tools/'projector.exe','project',field,flow,'mesh',parent)
        pack=tmp/'out.pja';fresh=tmp/'out.jpg'
        a=time.perf_counter()
        if mode=='jxl':
            call(engine,src,tmp/'out.jxl','-j','1','-e','9','--num_threads=1')
            pack=tmp/'out.jxl';b=time.perf_counter()
            call(engine.with_name('djxl.exe'),pack,fresh,'--num_threads=1')
        else:
            call(engine,'a','--threads=1',src,'-o',pack,projection=flow)
            b=time.perf_counter()
            call(engine,'x','--threads=1',pack,'-o',fresh,projection=flow)
        c=time.perf_counter()
        if fresh.read_bytes()!=src.read_bytes():raise ValueError('decode mismatch')
        if mode=='9' and (i in pairids or j):
            o=base/'raw';o.mkdir(exist_ok=True)
            (o/(i+'-'+(j or 'solo')+'.pja')).write_bytes(pack.read_bytes())
        return dict(id=i,ref=j,mode=mode,engine=checksum,n=pack.stat().st_size,side=nb,field=fdig,hash=H(pack.read_bytes()),enc=round(b-a,5),dec=round(c-b,5))
def safe(work):
    try:return task(work)
    except Exception as e:return dict(id=work[0],ref=work[1],mode=mode,engine=checksum,error=str(e) if type(e)==RuntimeError else type(e).__name__)
if __name__=='__main__':
    family,modenames,direction,jobs,root,python=sys.argv[1:7]
    root=Path(root).resolve();tools=root/'tools'
    base=Path.cwd()
    originals=base/family
    info={x['id']:x for x in json.loads(Path(family+'Meta.json').read_text())}
    pairs=json.loads(Path(family+'Pairs.json').read_text())
    pairids={i for p in pairs for i in p}
    maps=base/'maps';maps.mkdir(exist_ok=True)
    logs=base/'rates';logs.mkdir(exist_ok=True)
    if direction=='solo':work=[(i,None) for i in info]
    elif direction=='confirmation':work=[(i,None) for i in list(info)[128:]]
    elif direction=='subset':work=[(i,None) for i in list(info)[:int(sys.argv[7])]]
    elif direction=='both':work=[(x,y) for a,b in pairs for x,y in [(a,b),(b,a)]]
    elif direction=='forward':work=[(b,a) for a,b in pairs]
    elif direction=='pairs':work=[(i,None) for p in pairs for i in p]
    else:raise ValueError('direction')
    for mode in modenames.split(','):
        engine=tools/('pja.exe' if mode=='pja' else 'model'+mode+'.exe')
        if mode=='jxl':engine=Path(os.environ['CJXL']).resolve()
        checksum=H(engine.read_bytes())
        log=logs/(family+'-'+mode+'.jsonl')
        old=[json.loads(l) for l in log.read_text().splitlines()] if log.exists() else []
        if not all(r['engine']==checksum for r in old):raise ValueError('different executable')
        done={(r['id'],r['ref']) for r in old if 'error' not in r}
        todo=[w for w in work if w not in done]
        print(family,mode,direction,'to do',len(todo),time.strftime('%H%M%S'),flush=True)
        a=time.monotonic();errors=0
        with log.open('a') as f,cf.ThreadPoolExecutor(max_workers=int(jobs)) as pool:
            for k,r in enumerate(pool.map(safe,todo),1):
                print(json.dumps(r),file=f,flush=True)
                errors+=int('error' in r)
                if k%20==0 or k==len(todo) or k==1:print(mode,k,'errors',errors,'elapsed',round(time.monotonic()-a,1),flush=True)
