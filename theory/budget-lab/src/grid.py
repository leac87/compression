"""Very small cases of Theorem (2). Inputs are exact rational reliabilities.
For example: python src/grid.py 1/2 2 16 --deterministic
This is deliberately exponential. Do not use it for the three-sign certificate.
"""
import argparse, itertools, math
from check import F, lower, upper
def run(r,K,L,det):
    assert r and all(0<=v<=1 for v in r) and K>=1 and L>=1
    d=2**len(r)
    N=d if det else K*d
    t=sum(z*z for z in r)
    states=range(d)
    signs=list(itertools.product([1,-1],repeat=len(r)))
    W=[[math.prod((1+z*a*b)/2 for z,a,b in zip(r,x,y)) for y in signs] for x in signs]
    def eval_law(law):
        den=sum(map(sum,law))
        out=[[sum(A[x]*W[x][y] for x in states) for y in states] for A in law]
        T=list(map(sum,zip(*out)))
        lo=hi=b=F(0)
        for A,U in zip(law,out):
            q=sum(A)
            if not q:continue
            for u,w in zip(U,T):
                if u:
                    ratio=u*den/(w*q)
                    lo+=2*u*lower(ratio);hi+=2*u*upper(ratio)
            for j,z in enumerate(r):
                b+=z*z*sum(a*x[j] for a,x in zip(A,signs))**2/q
        for j,z in enumerate(r):
            b-=z*z*sum(A[i]*x[j] for A in law for i,x in enumerate(signs))**2/den
        return (lo-b)/den,(hi-b)/den
    maps=itertools.product(range(K),repeat=d) if det else [None]
    PL=PH=NL=NH=F(0)
    for m in maps:
        for a in itertools.product(range(L+1),repeat=N):
            if math.gcd(*a)!=1:continue  # excludes zero and proportional duplicates
            weights=[x*x for x in a]
            if det:law=[[weights[x] if m[x]==j else 0 for x in states] for j in range(K)]
            else:law=[weights[j*d:(j+1)*d] for j in range(K)]
            l,h=eval_law(law)
            PL=max(PL,l);PH=max(PH,h);NL=max(NL,-h);NH=max(NH,-l)
    gap=2*(1+t)*N/L**2
    return (PL,PH+gap),(NL,NH+gap)
if __name__=='__main__':
    cli=argparse.ArgumentParser(description=__doc__)
    cli.add_argument('reliabilities',help='comma-separated fractions, e.g. 1/3,2/5')
    cli.add_argument('K',type=int)
    cli.add_argument('L',type=int)
    cli.add_argument('--deterministic',action='store_true')
    z=cli.parse_args()
    for name,(lo,hi) in zip(('P','N'),run([F(x) for x in z.reliabilities.split(',')],z.K,z.L,z.deterministic)):
        print(name,str(lo),str(hi),'(approximate decimals)',float(lo),float(hi))
