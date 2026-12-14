"""Exhaustive rational comparison under a fixed uniform source and hard bit."""
from check import F,cube,W,lower,upper,root
import json
def endpoint(mask):
    lo=hi=B=F(0)
    for t in (0,1):
        cells=[x for x in range(8) if (mask>>x)&1==t]
        if not cells:continue
        q=F(len(cells),8)
        B+=q*sum((F(sum(cube[x][j] for x in cells),len(cells)))**2 for j in range(3))/4
        for y in range(8):
            v=sum(W[x][y] for x in cells)/len(cells)
            lo+=2*q*v*lower(8*v)
            hi+=2*q*v*upper(8*v)
    return (lo-B,hi-B),(B-hi,B-lo),(lo/2,hi/2)
a=[endpoint(mask) for mask in range(0,256,2)]
data={}
for j,k in enumerate(('P','N','MI')):
    l=max(row[j][0] for row in a)
    h=max(row[j][1] for row in a)
    assert h-l<F(1,10**22)
    data[k]={'lower':str(l),'upper':str(h),'approx':float(l),
             'possibleMasks':[2*i for i,row in enumerate(a) if row[j][1]>=l]}
assert max(row[0][1] for row in a)<F(10285359,10**8)
assert max(row[1][1] for row in a)<F(1311492672,10**10)
dest=root/'results'/'uniform.json'
dest.write_text(json.dumps(data,indent=2)+'\n')
print({k:d['approx'] for k,d in data.items()})
