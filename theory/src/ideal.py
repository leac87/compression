"""Independent ideal adaptive lengths vs literal packets, from joint counts alone."""
from itertools import combinations
from pathlib import Path
from precision import D,binary
import json
base=Path(__file__).resolve().parents[1]
read=lambda f:json.loads((base/'budget-lab'/'results'/(f+'.json')).read_text(encoding='utf8'))
pairs=read('counts')['pairs']
bank={r['id']:r for r in read('streams')}
# Restricted growth string enumeration, not the encoder's bitmask recursion.
def gen(prefix=(0,)):
    if len(prefix)==8:
        yield tuple(sum(1<<i for i,x in enumerate(prefix) if x==v) for v in range(1+max(prefix)))
    else:
        for y in range(max(prefix)+2):yield from gen(prefix+(y,))
P=list(gen())
assert len(set(P))==4140
N=max(x['n'] for x in pairs)
a=[0];b=[0]
for i in range(N):
    a.append(a[-1]+binary(2*i+1))
    b.append(b[-1]+binary(i+4)+D)
result=[]
for row in pairs:
    n=row['n'];name=row['id']
    H=[x+y for x,y in zip(row['train'],row['test'])]
    assert sum(H)==n
    sizes=bank[name]['lengths']
    kt=[0];buckets=[0,0]
    for mask in range(1,256):
        h=[sum(H[8*x+y] for x in range(8) if mask&(1<<x)) for y in range(8)]
        m=sum(h)
        cost=b[m]-sum(a[x] for x in h)
        kt.append(cost)
        # Absolute length error bound for the particular implementation.
        # 8 frequency sums <=9 each, 1/ln2 adjusted for range error <1.5
        err=(D*108*(2*m+6)+(1<<30)-1)//(1<<30)
        def up(x):return -(-x//(8*D))
        lo=max(1,up(cost-5*m-err))
        hi=max(1,up(cost+5*m+err+2*D))
        assert lo<=sizes[mask]<=hi<=lo+1
        buckets[hi-lo]+=1
    def size(c):return 42+3*(len(c)-1)+sum(sizes[s] for s in c)
    def score(c):return (42+3*(len(c)-1))*8*D+sum(kt[s] for s in c)
    def rounded(c):return 42+3*(len(c)-1)+sum(-(-(kt[s]+D)//(8*D)) for s in c)
    def canonical(c):return tuple(-s for s in c)
    order=sorted(P,key=lambda c:(score(c),canonical(c)))
    caps=[]
    for k in range(1,9):
        v=[c for c in order if len(c)<=k]
        g=v[0]
        assert len(v)==1 or score(v[1])-score(g)>10*n
        champion=min(v,key=lambda c:(size(c),canonical(c)))
        actual=size(champion)
        assert actual==bank[name]['capped'][k-1]['bytes']
        plus=min(v,key=lambda c:(rounded(c),canonical(c)))
        caps.append(dict(cap=k,ideal=g,ideal_bytes=size(g),exact=champion,actual=actual,
            lost=size(g)-actual,midpoint_lost=size(plus)-actual,different=champion!=g))
    result.append(dict(id=name,group=row['split'],known=buckets[0],ambiguous=buckets[1],caps=caps))
related=[x for x in result if x['group']!='control']
def total(g):
    out=[]
    for k in range(8):
        h=[r['caps'][k] for r in g]
        out.append(dict(k=k+1,bytes=sum(t['actual'] for t in h),gap=sum(t['lost'] for t in h),
           misses=sum(t['lost']>0 for t in h),different=sum(t['different'] for t in h),
           roundedLoss=sum(t['midpoint_lost'] for t in h)))
    return dict(known=sum(r['known'] for r in g),ambiguous=sum(r['ambiguous'] for r in g),caps=out)
totals={'related':total(related),'all':total(result)}
print(totals['related'])
(base/'results'/'ideal.json').write_text(json.dumps(dict(summary=totals,rows=result),indent=1)+'\n')
