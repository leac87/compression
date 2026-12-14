"""Portable rational certificate replay. Standard library only, with no numerical optimizer.
Usage from the project root: python src/check.py
"""
from fractions import Fraction as F
from itertools import combinations, permutations, product
from functools import lru_cache as cache
from pathlib import Path
import json
if not __debug__: raise RuntimeError('Assertions must be enabled')
root=Path(__file__).resolve().parents[1]
def read(name):
    return json.loads((root/'results'/name).read_text('utf-8'),parse_float=F)
# 96-bit outward logarithms. For 0<=z<=1/3, after odd term 71,
# 2 sum(z^j/j, odd j>=73) <= 3 z^73.
D=1<<96
def unit(a,b):
    assert 0<=3*a<=b and b>0
    pl=a*D//b;ph=-(-a*D//b)
    A=a*a;B=b*b;lo=hi=0
    for j in range(1,72,2):
        lo+=pl//j;hi+=-(-ph//j)
        pl=pl*A//B;ph=-(-ph*A//B)
    return 2*lo,2*hi+3*ph
L2=unit(1,3)
@cache(None)
def logInt(a):
    assert a>0
    k=a.bit_length()-1
    x,y=unit(a-(1<<k),a+(1<<k))
    return x+k*L2[0],y+k*L2[1]
@cache(None)
def lower(z):
    assert z>0
    return F(logInt(z.numerator)[0]-logInt(z.denominator)[1],D)
@cache(None)
def upper(z):
    return -lower(1/F(z))
def dot(x,y):
    assert len(x)==len(y)
    return sum(i*j for i,j in zip(x,y))
def mid(x,y):
    return tuple((F(a)+b)/2 for a,b in zip(x,y))
def replace(v,i,m):
    return v[:i]+(m,)+v[i+1:]
def sub(a,b):
    return tuple(x-y for x,y in zip(a,b))
def plus(a,b):
    return tuple(x+y for x,y in zip(a,b))
def scale(a,t):
    return tuple(t*x for x in a)
cube=tuple(product([1,-1],repeat=3))
W=tuple(tuple(F(3**(3-(x^y).bit_count()),64) for y in range(8)) for x in range(8))
assert all(sum(row)==1 for row in W)
# Lower bounds by direct evaluation on a joint law.
def example(A,B):
    assert sum(A)==sum(B)==1 and min(A+B)>=0
    def out(v):
        return tuple(dot(v,row) for row in zip(*W))
    a=out(A);b=out(B);m=mid(a,b)
    u=tuple(dot(v,sub(A,B)) for v in zip(*cube))
    penalty=dot(u,u)/16
    def evaluate(log):
        return sum(x*log(x/z) for row in [a,b] for x,z in zip(row,m))-penalty
    return evaluate(lower),evaluate(upper)
def represent(a,b):
    # Remove coordinate relabelings and simultaneous sign flips only.
    return min((tuple(sorted(g[x] for x in a)),tuple(sorted(g[x] for x in b))) for g in group)
group=[]
for pi in permutations(range(3)):
    for m in range(8):
        g=tuple(sum(((i>>z)&1)<<j for j,z in enumerate(pi))^m for i in range(8))
        assert sorted(g)==list(range(8))
        assert all((i^j).bit_count()==(g[i]^g[j]).bit_count() for i in range(8) for j in range(8))
        group.append(g)
def positive():
    proof=read('positive.json');cap=F(proof['num'],10**8)
    assert cap==F(10285360,10**8)
    covered=set()
    for a,b,tr in proof['rows']:
        assert len(a) in [1,2] and len(a)+len(b)==5
        assert len(set(a))==len(a) and len(set(b))==len(b)
        assert set(a+b)<=set(range(8))
        covered.add(represent(a,b))
    expected={represent(a,b) for k in (1,2) for a in combinations(range(8),k)
        for b in combinations(range(8),5-k)}
    assert expected==covered and len(covered)==len(proof['rows'])
    # Store the channel-output vector and input means divided by two.
    vertices=tuple(W[i]+scale(cube[i],F(1,2)) for i in range(8))
    @cache(None)
    def divs(x,y,p):
        M=plus(scale(x,p),scale(y,1-p))
        return (2*sum(a*upper(a/b) for a,b in zip(x,M)),
                2*sum(a*upper(a/b) for a,b in zip(y,M)))
    bound=F(-100);n=0;local=0
    def visit(l,h,A,B):
        nonlocal n,bound,local
        node=next(nodes);t=(l+h)/2
        if node==-1:
            visit(l,t,A,B);visit(t,h,A,B)
        elif type(node)==int:
            assert 0<=node<32
            side=node//16;i,j=divmod(node%16,4)
            V=B if side else A
            assert 0<=i<j<len(V)
            w=mid(V[i],V[j])
            for k in (i,j):
                if side:visit(l,h,A,replace(B,k,w))
                else:visit(l,h,replace(A,k,w),B)
        else:
            n+=1
            leaf=F(-100)
            assert len(node)==2
            for x,y in product(A,B):
                u,v=divs(x[:8],y[:8],t)
                d=sub(x[8:],y[8:])
                for p,c in zip((l,h),node):
                    assert len(c)==3 and all(type(a)==int for a in c)
                    z=scale(c,F(1,1<<26))
                    h0=p*u+(1-p)*v+p*(1-p)*(dot(z,z)-2*dot(d,z))
                    assert h0<=cap,(float(h0),float(cap))
                    bound=max(bound,h0);leaf=max(leaf,h0)
            if leaf>F(1028535981,10**10):
                local+=1
                # Local face of two antipodal pairs with one possible extra point.
                assert a==[0,7] and b in [[0,1,6],[1,2,5]]
                assert F(499,1000)<=l<=h<=F(501,1000)
                assert all(abs(2*z)<=F(1,2000) for v in A+B for z in v[8:])
                j=b[1]
                C=mid(W[0],W[7]);E=mid(W[j],W[7-j]);R=mid(C,E)
                U=scale(sub(W[0],W[7]),F(1,2));V=scale(sub(W[j],W[7-j]),F(1,2))
                def form(a0,b0,m0):return sum(u*v/z for u,v,z in zip(a0,b0,m0))
                assert form(U,U,C)==form(V,V,E)==F(29,56)
                assert form(U,U,R)==form(V,V,R)==F(13,20)
                assert form(U,V,R)==F(3,20) and dot(cube[0],cube[j])==1
                assert max(W[b[0]][i]/E[i] for i in range(8))<=F(9,2)
                delta=sub(W[b[0]],E)
                slope=sum(dx*(upper if dx>=0 else lower)(x/y) for dx,x,y in zip(delta,E,R))
                assert slope< -F(2,25)
                # Entries of the signed mean are <= 1/2000. The two output signs
                # in which the patterns agree/disagree determine the extra weight.
                assert F(1001,1000)*F(501,1000)*F(29,56)-F(499,1000)**2*(F(13,20)/F(1002,1000)+F(3,4)) < -F(2,25)
                assert F(1,2)*(F(1,4)-F(3,20)/F(1002,1000)) < F(3,50)
    for a,b,tr in proof['rows']:
        nodes=iter(tr)
        visit(F(0),F(1),tuple(vertices[i] for i in a),tuple(vertices[i] for i in b))
        assert next(nodes,'end')=='end'
    A=tuple(F(int(i in (0,7)),2) for i in range(8))
    B=tuple(F(int(i in (1,6)),2) for i in range(8))
    lo=example(A,B)[0]
    assert F(1028535981,10**10)<lo<=bound<=cap
    return {'analyticLeaves':local,'representatives':len(covered),'leaves':n,'lowerNumerator':10285359,
            'upperNumerator':proof['num'],'witnessApprox':float(lo),'upperCheckApprox':float(bound)}
def negative(k=-1):
    proof=read('negative.json') if k<0 else read('hard.json')[k]
    cap=F(proof['num'],10**8)
    assert proof['num']==(13421842 if k<0 else 13114927)
    support=lambda i,arm: k<0 or (0<i<7) or bool(k&(1 if i==0 else 2))==arm
    prior={tuple(a):v for a,v in proof['dual']}
    nodes=iter(proof['tree']);bound=F(-100);n=0;local=0
    @cache(None)
    def price(p,b):
        if p==0:return F(0)
        q=1-p
        v=prior[(p,*b)]
        assert len(v)==8 and all(type(x)==int and 0<x<1<<40 for x in v)
        s=scale(v,F(1,1<<40))
        a=tuple(lower(x/p) for x in s)
        c=tuple(lower((1-x)/q) for x in s)
        return p*max(q*dot(x,b)-2*dot(w,a) for i,(x,w) in enumerate(zip(cube,W)) if support(i,True))+q*max(-p*dot(x,b)-2*dot(w,c) for i,(x,w) in enumerate(zip(cube,W)) if support(i,False))
    def visit(l,h,V):
        nonlocal n,bound,local
        node=next(nodes)
        if node=='p':
            t=(l+h)/2
            visit(l,t,V);visit(t,h,V)
        elif type(node)==int:
            i,j=divmod(node,4)
            assert 0<=i<j<4
            w=mid(V[i],V[j])
            visit(l,h,replace(V,i,w));visit(l,h,replace(V,j,w))
        else:
            n+=1
            leaf=F(-100)
            assert len(node)==2
            for p,c in zip((l,h),node):
                assert len(c)==3 and all(type(a)==int for a in c)
                z=scale(c,F(1,1<<28))
                for b in V:
                    val=price(p,b)+p*(1-p)*(dot(z,z)-2*dot(z,b))+3*(h-l)**2/4
                    assert val<=cap,(float(val),float(cap))
                    bound=max(bound,val);leaf=max(leaf,val)
            if leaf>(F(13421841,10**8) if k<0 else F(1311492672,10**10)):
                assert k in (-1,1)
                local+=1
                assert F(49,100)<=l<=h<=F(1,2) and h-l<=F(1,1000)
                if k==-1:assert all(F(95,100)<=i<=F(96,100) for j in V for i in j)
                else:
                    assert h-l<=F(1,5000)
                    assert all(F(99,100)<=i<=1 for j in V for i in j)
                for p in (l,h):
                    for b in V:
                        s=scale(prior[(p,*b)],F(1,1<<40))
                        edge=F(1,25) if k<0 else F(3,100)
                        assert all(edge<=x<=1-edge for x in s)
                        eps=F(4,10000)+F(101,100)*(h-l)
                        assert 6*(F(51,100)*F(1,100)+(h-l))+4*eps/(edge-eps)<(F(1,4) if k<0 else F(1,5))
                        for sign,posterior,weight in [(1,s,1-p),(-1,tuple(1-x for x in s),p)]:
                            low=tuple(lower(y) for y in posterior)
                            high=tuple(upper(y) for y in posterior)
                            ref=max(sign*weight*dot(b,cube[i])-2*dot(W[i],high) for i in [0,7] if support(i,sign==1))
                            outside=max(sign*weight*dot(b,cube[i])-2*dot(W[i],low) for i in range(1,7))
                            assert ref-outside>=(F(1,4) if k==-1 else F(1,5))
    visit(F(0),F(1,2),tuple(tuple(F(int(i<j)) for i in range(3)) for j in range(4)))
    assert next(nodes,'end')=='end'
    assert n>0
    assert cap<=F(13421842,10**8)
    if k>=0:
        law=(F(1),)+(F(0),)*7
        low=-example(law,law[::-1])[1]
        assert low>F(1311492672,10**10)
        return {'arm':k,'dualWitnesses':len(prior),'leaves':n,'analyticLeaves':local,
                'witnessApprox':float(low),'upperCheckApprox':float(bound)}
    def psiU(v):return ((1+v)*upper(1+v)+(1-v)*upper(1-v))/2
    def derivative(v):return (lower(1+v)-upper(1-v))/2
    assert 2*(F(7,16)*psiU(F(13,14))+F(9,16)*psiU(F(1,2)))<F(3,4)
    assert F(7,16)*F(13,14)*derivative(F(13,14))+F(9,16)*F(1,2)*derivative(F(1,2))>F(3,4)
    bias=F(95383349,10**8)
    A=((1+bias)/2,)+(F(0),)*6+((1-bias)/2,)
    lo=-example(A,A[::-1])[1]
    assert F(13421841,10**8)<lo<=bound<=cap
    return {'analyticLeaves':local,'dualWitnesses':len(prior),'leaves':n,'lowerNumerator':13421841,
            'upperNumerator':proof['num'],'witnessApprox':float(lo),'upperCheckApprox':float(bound)}
if __name__=='__main__':
    print(json.dumps({'denominator':10**8,'positive':positive(),'negativeMagnitude':negative(),'deterministicNegative':[negative(i) for i in range(4)]},indent=2))
