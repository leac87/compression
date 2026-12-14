"""Enclose the proposed *symbolic* optima and run negative controls on the second checker.
The symbolic step still depends on the ordinary arguments in the one-bit manuscript.
"""
from precision import Q,ln,L2,H2
from alternate import positive,negative,read,example,blend,unit,base
import json
def interval(lo,hi,places=14):
    assert 0<=lo<=hi
    D=10**places
    def fmt(a):return str(a//D)+'.'+str(a%D).zfill(places)
    return [fmt(int(lo*D)),fmt(-((-hi*D)//1))]
def score(u):
    A=blend(unit[0],unit[7],(1+u)/2)
    return example(A,A[::-1],False),-example(A,A[::-1],True)
def report(l,h):
    return dict(twiceNats=interval(l,h),bits=interval(l/(2*H2),h/(2*L2)))
def derivative(x):
    # g'(x)/2
    def D(j):
        return sum(w*c*ln((1+c*x)/(1-c*x))[j]/2 for w,c in [(Q(7,16),Q(13,14)),(Q(9,16),Q(1,2))])-Q(3,4)*x
    return D(0),D(1)
out={}
A=blend(unit[0],unit[7]);B=blend(unit[1],unit[6])
out['positive']=report(example(A,B,True),-example(A,B,False))
out['detNegative']=report(*score(Q(1)))
l=Q('0.95383348623932');h=Q('0.95383348623934')
assert derivative(l)[1]<0 and derivative(h)[0]>0
# g'(x)/x is increasing by the power series; inside this interval
# the derivative has magnitude below 1e-12.
assert derivative(l)[0]/l>-Q(1,2*10**12) and derivative(h)[1]/h<Q(1,2*10**12)
a,b=score(l)
out['softNegative']=report(a,b+Q(1,10**12)*(h-l))
out['bias']=[str(l),str(h)]
# Corrupt a certificate in memory, expect the alternative check to reject it.
def reject(f):
    try:f()
    except (AssertionError,KeyError,IndexError,TypeError):return True
    raise AssertionError('corrupt witness accepted')
tests=[]
p=read('positive');p['rows'].pop(0)
p['rows'].insert(0,p['rows'][0])
tests.append(reject(lambda:positive(p)))
p=read('positive');p['rows'][0][2].pop()
tests.append(reject(lambda:positive(p)))
p=read('positive')
next(x for x in p['rows'][0][2] if type(x)==list)[1][0]=10**20
tests.append(reject(lambda:positive(p)))
n=read('negative');n['dual'].pop(0)
tests.append(reject(lambda:negative(n,-1)))
n=read('negative');n['dual'][0][1]=[2**39]*8
tests.append(reject(lambda:negative(n,-1)))
d=read('hard')
tests.append(reject(lambda:negative(d[0],1)))
out['corruptionsRejected']=sum(tests)
print(out)
(base/'results'/'tight.json').write_text(json.dumps(out,indent=2)+'\n')
