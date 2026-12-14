"""Separate replay of both one-bit proof trees and the disjoint-support relaxation.
Only the untrusted proof data are shared with the original Python checker.
Uses positive input barycentric laws, a different symmetry enumeration, and
binary-log digit extraction. No optimizer, NumPy or original verifier imports.
"""
import json,hashlib
from itertools import combinations,permutations,product
from pathlib import Path
from functools import lru_cache
from precision import Q,ln
base=Path(__file__).resolve().parents[1]
digits=range(8)
X=[tuple(1 if c=='0' else -1 for c in format(i,'03b')) for i in digits]
def dot(A,B):
    return sum(a*b for a,b in zip(A,B,strict=True))
W=[tuple(Q((2+x*u)*(2+y*v)*(2+z*w),64) for u,v,w in X) for x,y,z in X]
assert all(sum(w)==1 and min(w)==Q(1,64) for w in W)
def read(name):
    return json.loads((base/'budget-lab'/'results'/(name+'.json')).read_text('utf-8'),parse_float=Q)
def blend(a,b,t=Q(1,2)):
    return tuple(x*t+y*(1-t) for x,y in zip(a,b,strict=True))
def diff(a,b):return tuple(x-y for x,y in zip(a,b,strict=True))
def squared(a):return dot(a,a)
def loglo(z):return ln(z)[0]
def loghi(z):return ln(z)[1]
@lru_cache(None)
def project(a):
    assert sum(a)==1 and min(a)>=0
    return tuple(dot(a,col) for col in zip(*X)),tuple(dot(a,col) for col in zip(*W))
@lru_cache(None)
def js_upper(x,y,t):
    v=blend(x,y,t)
    return tuple(dot(row,[loghi(a/b) for a,b in zip(row,v)]) for row in (x,y))
unit=[tuple(Q(i==j) for i in digits) for j in digits]
def example(a,b,positive):
    ma,u=project(a);mb,v=project(b)
    mix=blend(u,v);g=loglo if positive else loghi
    value=sum(x*g(x/y) for row in (u,v) for x,y in zip(row,mix))-squared(diff(ma,mb))/16
    return value if positive else -value
def expand(program,interval,domains,positive):
    # Interpret prefix codes using a stack of regions still to cover.
    todo=[(interval,domains)]
    for ins in program:
        (l,h),simp=todo.pop()
        if type(ins)==list:
            assert len(ins)==2 and all(len(v)==3 and all(type(x)==int for x in v) for v in ins)
            yield l,h,simp,ins
        elif ins==(-1 if positive else 'p'):
            t=(h+l)/2
            todo.extend([((t,h),simp),((l,t),simp)])
        else:
            assert type(ins)==int and ins>=0
            side=ins>>4;i=(ins>>2)&3;j=ins&3
            assert side<len(simp) and i<j<len(simp[side])
            mid=blend(simp[side][i],simp[side][j])
            for k in [j,i]:
                child=[list(D) for D in simp]
                child[side][k]=mid
                todo.append(((l,h),child))
    assert not todo
def positive(proof):
    # Derive cube symmetries from equality of the Gram matrix without
    # assuming a particular flip or permutation group implementation.
    perms=[g for g in permutations(digits) if all(dot(X[i],X[j])==dot(X[g[i]],X[g[j]]) for i,j in combinations(digits,2))]
    assert len(perms)==48
    universe={(a,b) for k in [1,2] for a in combinations(digits,k) for b in combinations(digits,5-k)}
    assert len(universe)==2128
    Plo=Q('0.1028535981');Phi=Q('0.10285360')
    witness=example(blend(unit[0],unit[7]),blend(unit[1],unit[6]),True)
    assert Plo<witness<Phi
    worst=Q(-1);leaves=hot=0;shapes=set()
    for a,b,program in proof['rows']:
        orbit={(tuple(sorted(g[i] for i in a)),tuple(sorted(g[i] for i in b))) for g in perms}
        assert orbit and orbit<=universe
        universe-=orbit
        for l,h,(A,C),cs in expand(program,(Q(0),Q(1)),[[unit[i] for i in row] for row in (a,b)],True):
            leaves+=1;maxval=Q(-20)
            for x,y in product(A,C):
                mx,u=project(x);my,v=project(y)
                d=diff(mx,my)
                a0,a1=js_upper(u,v,(l+h)/2)
                for i,p in enumerate((l,h)):
                    c=[Q(z,2**26) for z in cs[i]]
                    # Direct expansion of a tangent to -norm^2/4 in original input units
                    T=2*(a0*p+a1*(1-p))+p*(1-p)*(squared(c)-dot(c,d))
                    assert T<=Phi
                    maxval=max(maxval,T)
            worst=max(worst,maxval)
            if maxval>Plo:
                hot+=1
                assert Q('0.499')<=l<=h<=Q('0.501')
                assert a==[0,7] and b in [[0,1,6],[1,2,5]]
                assert all(max(map(abs,project(t)[0]))<=Q('0.0005') for t in A+C)
                shapes.add(tuple(b))
    assert not universe and witness<=worst
    for e,j,k in shapes:
        D=blend(W[0],W[7]);E=blend(W[j],W[k]);M=blend(D,E)
        u=diff(W[0],D);v=diff(W[j],E)
        assert j+k==7 and dot(X[j],X[0])==1 and abs(dot(X[e],X[j]))==1
        assert min(D+E)>=Q(6,64) and max(D+E)<=Q(14,64)
        assert all(x<=Q(9,2)*y for x,y in zip(W[e],E))
        assert sum(max(t*loglo(s/m),t*loghi(s/m)) for t,s,m in zip(diff(W[e],E),E,M)) < Q('-.08')
        G=lambda A,B,P:sum(a*b/p for a,b,p in zip(A,B,P))
        assert G(u,u,D)==G(v,v,E)==Q(29,56)
        assert G(u,u,M)==G(v,v,M)==Q(13,20)
        assert G(u,v,M)==Q(3,20)
        # Check negativity by strict diagonal dominance in the stated neighborhood
        diag=Q('1.001')*Q('.501')*G(u,u,D)-Q('.499')**2*(G(u,u,M)/Q('1.002')+Q(3,4))
        cross=Q(1,4)*(Q(1,2)-2*G(u,v,M)/Q('1.002'))
        assert diag<Q('-.08') and 0<cross<Q('.06')
    assert (leaves,hot)==(6767,128)
    return dict(leaves=leaves,local=hot,representatives=len(proof['rows']),trial=str(witness),outer=str(worst))
def negative(proof,arm):
    # Mask -1 is the unrestricted problem, the others assign the two poles
    # to distinct allowed support sets while relaxing the six remaining words.
    soft=arm<0
    allowed=[set(digits),set(digits)]
    if not soft:
        for flag,i in [(1,0),(2,7)]:allowed[int(bool(arm&flag))].remove(i)
    low=Q('0.13421841' if soft else '0.1311492672')
    high=Q('0.13421842' if soft else '0.13114927')
    bias=Q('0.95383349') if soft else Q(1)
    law=blend(unit[0],unit[7],(1+bias)/2)
    trial=example(law,law[::-1],False)
    assert low<trial<high
    guess={}
    for key,values in proof['dual']:
        key=tuple(key)
        assert key not in guess and len(values)==8 and all(type(x)==int and 0<x<2**40 for x in values)
        guess[key]=tuple(Q(x,2**40) for x in values)
    visited=set()
    @lru_cache(None)
    def score(p,b):
        key=(p,)+b
        visited.add(key)
        s=guess[key]
        total=Q(0);gaps=[]
        for j,weight in enumerate([p,1-p]):
            probs=s if j==0 else tuple(1-v for v in s)
            lin=1-p-j
            f=[ln(x/weight) for x in probs]
            # Intervals at each input, computed including the prior terms.
            L={x:lin*dot(b,X[x])-2*dot(W[x],[y[1] for y in f]) for x in allowed[j]}
            H={x:lin*dot(b,X[x])-2*dot(W[x],[y[0] for y in f]) for x in allowed[j]}
            total+=weight*max(H.values())
            gap=max((v for i,v in L.items() if i in (0,7)),default=Q(-100))-max(H[i] for i in range(1,7))
            gaps.append(gap)
        return total,min(gaps),min(min(s),1-max(s))
    vertices=[tuple(map(Q,r)) for r in [(0,0,0),(1,0,0),(1,1,0),(1,1,1)]]
    hot=num=0;outer=Q(-20);used=[]
    for l,h,(verts,),cs in expand(proof['tree'],(Q(0),Q(1,2)),[vertices],False):
        u=Q(-20);num+=1
        for prior,vec in zip((l,h),cs):
            z=tuple(Q(w,2**28) for w in vec)
            for b in verts:
                price=score(prior,b)[0] if prior else Q(0)
                adj=prior*(1-prior)*(squared(diff(z,b))-squared(b))
                u=max(u,price+adj+Q(3,4)*(h-l)**2)
        assert u<=high
        outer=max(outer,u)
        if u>low:
            hot+=1
            assert arm in (-1,1) and l>=Q('.49')
            width=h-l
            assert width<=Q('.001' if soft else '.0002')
            assert all((Q('.95')<=x<=Q('.96') if soft else Q('.99')<=x<=1) for b in verts for x in b)
            # Posterior mismatch from one nearby vertex and the entire
            # interval, bounded at rational precision.
            rad=Q(1,2500)+width/(4*l*(1-l))
            assert high-low<=4*min(map(min,W))*Q(1,2500)**2
            for p,b in product([l,h],verts):
                _,gap,smin=score(p,b)
                assert gap>=Q('.25' if soft else '.20')
                assert smin>=Q('.04' if soft else '.03')>rad
                slack=gap-6*((1-l)*Q('.01')+width)-4*rad/(smin-rad)
                assert slack>0
                used.append(slack)
    assert visited==set(guess)
    assert (num,hot)==[(24,0),(105,2),(20,0),(33,0),(938,59)][arm]
    return dict(arm=arm,leaves=num,local=hot,outer=str(outer),usableMargin=float(min(used)) if used else None,trial=str(trial))
def run():
    hard=read('hard')
    assert len(hard)==4
    result={'positive':positive(read('positive')),'random':negative(read('negative'),-1),
       'deterministic':[negative(record,i) for i,record in enumerate(hard)]}
    # g(sqrt z) has derivative sum w_i c_i atanh(c_i sqrt z)/sqrt z - 3/4.
    law=((Q(7,16),Q(13,14)),(Q(9,16),Q(1,2)))
    def derivative(x,log):
        return sum(w*c*log((1+c*x)/(1-c*x))/(2*x) for w,c in law)-Q(3,4)
    a=Q('0.95383348623932');b=Q('0.95383348623934')
    assert derivative(a,loghi)<0<derivative(b,loglo) and derivative(1,loglo)>0
    result['optimalBias']=[str(a),str(b)]
    result['covered']=sum(t['leaves'] for t in [result['positive'],result['random'],*result['deterministic']])
    print('certified leaves',result['covered'])
    for name in ('positive','random','deterministic'):
        val=result[name]
        if name=='deterministic':val=val[1]
        print(name,float(Q(val['trial'])),float(Q(val['outer'])))
    (base/'results'/'alternate.json').write_text(json.dumps(result,indent=2)+'\n')
if __name__=='__main__':run()
