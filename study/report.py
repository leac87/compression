"""Aggregate the private ledger. Emit no image identity, device type, hash or timestamp."""
import sys,pathlib,json,hashlib,statistics,math,collections
import numpy as np
from pathlib import Path
from functools import lru_cache
N=10000
@lru_cache(None)
def rates(f,m):
    rows={}
    src=Path('rates')/(f+'-'+m+'.jsonl')
    if not src.exists():return {}
    for line in src.read_text().splitlines():
        r=json.loads(line);assert r['mode']==m
        if 'error' in r:continue
        key=(r['id'],r['ref'])
        if key in rows:assert r['hash']==rows[key]['hash']
        assert 0<r['n']<134217728
        rows[key]=r
    return rows
def stat(rows):
    # Each tuple is bucket, baseline bytes, experimental bytes. Resample days.
    assert rows
    a=np.array([(b,x) for d,b,x in rows],dtype=np.int64)
    clusters=collections.defaultdict(lambda:[0,0])
    for d,b,x in rows:
        clusters[d][0]+=b;clusters[d][1]+=x
    v=np.array(list(clusters.values()),dtype=np.int64)
    rng=np.random.default_rng(20261213)
    n=len(v);idx=rng.integers(n,size=(N,n),dtype=np.int32)
    r=100*(1-v[:,1][idx].sum(axis=1)/v[:,0][idx].sum(axis=1))
    base,new=map(int,a.sum(axis=0)); delta=a[:,0]-a[:,1]
    vals=100*delta/a[:,0]
    return dict(count=len(a),clusters=n,baseline=base,actual=new,saved=base-new,
        percent=round(100*(base-new)/base,6),win=int((delta>0).sum()),tie=int((delta==0).sum()),loss=int((delta<0).sum()),
        p10MedianP90=np.quantile(vals,[.1,.5,.9]).round(6).tolist(),day95=np.quantile(r,[.025,.975]).round(6).tolist())
def summary(f):
    raw=json.loads(Path(f+'Meta.json').read_text())
    pairs=json.loads(Path(f+'Pairs.json').read_text())
    ids=[r['id'] for r in raw]
    meta={r['id']:r for r in raw}
    day={k:int(r['sec']//86400) for k,r in meta.items()}
    assert len(set(i for pair in pairs for i in pair))==2*len(pairs)
    assert len(ids)==len(set(r['digest'] for r in raw))==len(meta)
    def n(m,i,j=None):return meta[i]['size'] if m=='jpeg' else rates(f,m)[i,j]['n']
    def ready(m,seq):return m=='jpeg' or all((i,None) in rates(f,m) for i in seq)
    def compare(a,b,items):return stat([(day[i],n(a,i),n(b,i)) for i in items])
    def report(a,b,items,res):
        if ready(a,items) and ready(b,items):res[a+'_'+b]=compare(a,b,items)
    out=dict(images=len(ids),pairs=len(pairs),days=len(set(day.values())),raw=sum(n('jpeg',i) for i in ids),
         cameraModels=len(set(x['model'] for x in raw)),mostFrequentModel=max(collections.Counter(x['model'] for x in raw).values()),
         trials={},solo={},subset={},paired={})
    for fn in sorted(Path('rates').glob(f+'-*.jsonl')):
        m=fn.stem[len(f)+1:]
        data=[json.loads(l) for l in fn.read_text().splitlines()]
        assert len(set(x['engine'] for x in data))==1
        out['trials'][m]=dict(attempts=len(data),errors=sum('error' in t for t in data),unique=len(rates(f,m)))
    for a,b in [('jpeg','pja'),('pja','5'),('jpeg','9'),('pja','9'),('5','9')]:report(a,b,ids,out['solo'])
    if ready('9',ids):
        out['solo']['jpeg_9framed']=stat([(day[i],n('jpeg',i),n('9',i)+93) for i in ids])
    if f=='native':
        for a,b in [('jpeg','jxl'),('jxl','pja'),('jxl','9'),('pja','5'),('pja','9'),('pja','31'),('pja','2'),
          ('8','2'),('30','2'),('32','2'),('31','2'),('5','31'),('31','9'),('29','9'),('2','34'),('2','35'),('35','34'),
          ('9','36'),('9','37')]:
            report(a,b,ids[:128],out['subset'])
        arms=['36','37','38','39','40']
        if all(ready(k,ids[:32]) for k in ['9']+arms):
            size={k:sum(n(k,i) for i in ids[:32]) for k in ['9']+arms}
            winner=min(arms,key=lambda k:(size[k],int(k)))
            out['secondary']=dict(nPilot=32,selection=size,winner=winner)
            if ready(winner,ids[128:]) and ready('9',ids[128:]):
                out['secondary']['vs9']=compare('9',winner,ids[128:])
                out['secondary']['vsPJA']=compare('pja',winner,ids[128:])
                out['secondary']['vsJPEG']=compare('jpeg',winner,ids[128:])
    selected=[i for p in pairs for i in p]
    for m in ['0','9']:
        solo='pja' if m=='0' else m
        A=rates(f,m)
        if not ready(solo,selected) or not all((j,i) in A for x,y in pairs for i,j in [(x,y),(y,x)]): continue
        def rate(i,j):
            r=A[i,j];assert r['side']>=5
            return r['n']+r['side']
        matched=[];sides=0;nforward=0;nback=0;floss=0;fall=0
        for i,j in pairs:
            a,b=n(solo,i),n(solo,j)
            u=a+b;v=a+rate(j,i);w=b+rate(i,j)
            if min(v,w)<u:
                if v<=w:nforward+=1;sides+=A[j,i]['side']
                else:nback+=1;sides+=A[i,j]['side']
            else: fall+=1
            if v>u:floss+=1
            matched.append(dict(d=day[i],raw=n('jpeg',i)+n('jpeg',j),stock=n('pja',i)+n('pja',j),
               bare=u,ind=u+142,best=min(u,v,w)+142,fwd=v+142,bwd=w+142,policy=min(u,v)+142))
        def tab(a,b):
            return stat([(x['d'],x[a],x[b]) for x in matched])
        out['paired'][m]=dict(forward=nforward,backward=nback,noReference=fall,sideBytes=sides,headerBytes=142*len(pairs),
           jpeg=tab('raw','best'),pja=tab('stock','best'),same_bare=tab('bare','best'),same=tab('ind','best'),
           force=tab('ind','fwd'),one_way=tab('policy','best'),counterfactual=tab('ind','policy'))
        if m=='0':prev=matched
        if m=='9' and '0' in out['paired']:
            out['paired']['old_new']=stat([(x['d'],x['best'],y['best']) for x,y in zip(prev,matched,strict=True)])
            for x,y in pairs:
                for i,j in [(x,y),(y,x)]:assert rates(f,'0')[i,j]['field']==rates(f,'9')[i,j]['field']
    return out
if __name__=='__main__':
    out={f:summary(f) for f in ['native','derived']}
    if '--final' in sys.argv:
        for f,t in out.items():
            assert all(v['errors']==0 for v in t['trials'].values())
            assert 'old_new' in t['paired'] and '5_9' in t['solo']
        assert len(out['native']['subset'])>=19 and 'vs9' in out['native']['secondary']
    if '--write' in sys.argv:
        Path('aggregate.json').write_text(json.dumps(out,indent=2)+'\n',encoding='utf8')
    for f,t in out.items():
        print(f)
        for k in ('solo','subset'):
            for m,s in t[k].items():print(k,m,s['saved'],s['percent'],s['win'],s['tie'],s['loss'])
        for k in ('0','9'):
            if k in t['paired']:
                d=t['paired'][k];print(k,'pairs',d['same']['percent'],d['forward'],d['backward'],d['noReference'])
