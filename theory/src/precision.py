"""Fresh log enclosure by binary digit extraction. Standard library only.
Each call starts with 1 <= a/b / 2^e < 2, then iterates truncated
squaring. Every truncation loses < 2^-B in the normalized mantissa.
"""
from fractions import Fraction as Q
from functools import lru_cache
B=72
D=1<<B
# Rational atanh series *only for the scale constant*. Set a simple
# enclosure of width 10^-30 and prove it contains log_e(2).
L2=Q(693147180559945309417232121458,10**30)
H2=L2+Q(1,10**30)
S=sum(Q(2,j*3**j) for j in range(1,72,2))
assert L2<S<S+Q(3,3**73)<H2
def binary(a,b=1):
    """floor-like lower bound, in units of 2^-72. Add 5 ulps for upper."""
    assert type(a)==int and type(b)==int and a>0 and b>0
    k=a.bit_length()-b.bit_length()
    if k<0:a<<=-k
    else:b<<=k
    if a<b:a*=2;k-=1
    u=(a<<B)//b
    for _ in range(B):
        x=u*u
        c=x>=(2*D*D)
        u=x>>(B+c)
        k=2*k+int(c)
    return k
@lru_cache(None)
def ln(x):
    a=binary(x.numerator,x.denominator)
    return (min(Q(a,D)*L2,Q(a,D)*H2),max(Q(a+5,D)*L2,Q(a+5,D)*H2))
if not __debug__:raise RuntimeError("Do not disable assertion checks")
