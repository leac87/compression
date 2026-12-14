"""Offline cross-check of released numerical evidence, using the standard library.
No personal images or third-party packages are required. These are consistency
checks. They cannot reconstruct private observations or the bootstrap samples.
"""
from pathlib import Path
import json,math,statistics
from tables import data
if not __debug__:raise RuntimeError('Enable assertions')
root=Path(__file__).resolve().parents[1]
read=lambda p:json.loads((root/p).read_text('utf-8-sig'))
def contrast(r,n):
    assert r['count']==r['win']+r['tie']+r['loss']==n
    assert r['saved']==r['baseline']-r['actual']
    assert r['actual']>0 and 0<r['clusters']<=n
    assert round(100*r['saved']/r['baseline'],6)==r['percent']
    assert sorted(r['p10MedianP90'])==r['p10MedianP90'] and len(r['p10MedianP90'])==3
    assert sorted(r['day95'])==r['day95'] and len(r['day95'])==2
def comparisons(rows,n):
    totals={}
    for name,r in rows.items():
        contrast(r,n)
        x,y=name.split('_')
        for k,t in ((x,'baseline'),(y,'actual')):
            assert totals.setdefault(k,r[t])==r[t]
    return totals
def verify():
    public=data()
    assert public==read('results/public_summary.json')
    assert public['evaluation']['comparisons']['5_9']['saved']==1155197
    assert public['evaluation']['comparisons']['9_40']['saved']==6313
    counters=read('results/calibration.json')['table']['all']
    c=counters['counters']
    assert counters['images']==46 and c[36][0]==121739538 and c[37][0]==730147
    assert sum(n for n,w,z in c[38:46])==5516167 and c[62][0]==0
    assert all(c[j+38][0]==c[j+46][0]==c[j+46][1] for j in range(8))
    for k,(n,w,z) in enumerate(c[:46]):
        if n==0:continue
        q=w/n;p=z/(n*65536)
        bits=n*(q*math.log2(q/p)+(1-q)*math.log2((1-q)/(1-p)))
        assert abs(bits-counters['lowerBits'][k])<0.000006
    signs=read('study/signs.json')
    for k,count in [('native',32),('public',46)]:
        r=signs[k];a=r['primary'];b=r['auxiliary'];t=r['codec']
        assert a['files']==count
        assert t['events']==a['events']+b['events'] and t['negative']==a['negative']+b['negative']
        assert sum(y for x,y in a['byMagnitude'])==a['negative']
        assert sum(x+y for x,y in a['byMagnitude'])==a['events']
        if k=='public':assert [t['events'],t['negative'],t['sumForecast']]==c[36]
        else:
            assert t['observed']==t['negative']/t['events']
            assert t['forecast']==t['sumForecast']/(65536*t['events'])
    print("OK: public byte ledgers, sign counts, vote agreement and refit bounds")
    study=read('study/aggregate.json')
    audit=read('study/audit.json')
    for k,n,m in [('native',608,39),('derived',400,200)]:
        d=study[k]
        assert (d['images'],d['pairs'])==(n,m)
        assert all(not r['errors'] and r['attempts']==r['unique'] for r in d['trials'].values())
        totals=comparisons(d['solo'],n)
        assert totals['jpeg']==d['raw'] and totals['9framed']==totals['9']+93*n
        assert d['trials']['9']['unique']==n+2*m and d['trials']['0']['unique']==2*m
        paired=d['paired'];old=paired['old_new'];contrast(old,m)
        for model,key in [('0','baseline'),('9','actual')]:
            x=paired[model];s=x['same']
            for t in ('jpeg','pja','same_bare','same','force','one_way','counterfactual'):contrast(x[t],m)
            assert x['headerBytes']==142*m
            assert s['baseline']==x['same_bare']['baseline']+142*m
            assert s['baseline']==x['force']['baseline']==x['counterfactual']['baseline']
            assert x['one_way']['baseline']==x['counterfactual']['actual']
            assert s['actual']==old[key]==x['one_way']['actual']==x['same_bare']['actual']==x['jpeg']['actual']==x['pja']['actual']
            assert s['loss']==x['one_way']['loss']==x['counterfactual']['loss']==0
            assert s['win']==x['forward']+x['backward'] and s['tie']==x['noReference']
        a=audit[k];assert a['allExact'] and a['archives']==m and a['restored']==2*m
        assert a['references']==paired['9']['same']['win'] and a['archivesBytes']==old['actual']
    d=study['native'];subset=comparisons(d['subset'],128)
    assert subset['34']-subset['35']==2360 and subset['2']-subset['31']==250709
    s=d['secondary'];p=s['selection']
    assert p['9']-p['39']==195759 and p['9']-p['40']==197388
    assert sum(u['attempts'] for d in study.values() for u in d['trials'].values())==5964
    assert s['winner']==min((k for k in p if k!='9'),key=lambda k:(p[k],int(k)))=='40'
    for k,v in [('9','vs9'),('pja','vsPJA'),('jpeg','vsJPEG')]:
        contrast(s[v],480)
        assert s[v]['actual']==s['vs9']['actual']
        assert subset[k]+s[v]['baseline']==comparisons(d['solo'],608)[k]
    out=read('study/search.json')
    assert out['allExact'] and out['archives']==39 and out['restored']==78
    assert out['attemptedFields']==39*12 and sum(out['model'].values())==sum(out['step'].values())==39
    assert out['model']['40']==39 and out['step']['96']==29 and out['skippedFields']==0
    contrast(out['vsFixed'],39)
    assert out['vsFixed']['baseline']==audit['native']['archivesBytes']
    print("OK: aggregate relationships, paired costs, archive totals, secondary splits and search")
    speed=read('timings/serial.json')
    assert speed['inputBytes']==6049096 and len(speed['orders'])==speed['repeats']==4
    for k,trials in speed['trials'].items():
        assert len(trials)==4 and sorted(order.index(k) for order in speed['orders'])==list(range(4))
        assert len(set(r['bytes'] for r in trials))==1
        for metric in ['bytes','encodeSec','decodeSec']:
            assert speed['median'][k][metric]==statistics.median(v[metric] for v in trials)
    import hashlib
    digest=lambda p:hashlib.sha256((root/p).read_bytes()).hexdigest()
    catalogue=read('proofs/catalogue/record.json')
    assert catalogue['tableSHA256']==digest('src/basis.h')
    assert [r['plane'] for r in catalogue['planes']]==list(range(4))
    for m,r in enumerate(catalogue['planes']):
        assert r['verified']==144
        assert r['sourceSHA256']==digest(f'proofs/catalogue/Plane{m}.lean')
    checks=read('proofs/kernels.json')['checks']
    assert len(set(x['program'] for x in checks))==6 and all(x['code']==0 for x in checks)
    ax=(root/'proofs/build/axioms.txt').read_text('utf-8-sig')
    assert ax.count('depends on axioms:')+ax.count('does not depend on any axioms')==56 and 'sorryAx' not in ax
    print("OK: timing medians and proof check records")
if __name__=='__main__':verify()
