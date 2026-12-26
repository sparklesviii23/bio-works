"""Finite library size. Sharp endpoint masses for the moments of a uniform fraction."""
from common import np,stats,save
from scipy.special import roots_jacobi,betainc
from fractions import Fraction as Q
import math

def rational(m,odd):
    # Solve for the minimum of integral (1-x)^odd times q(x)^2 over q(0)=1.
    def moment(j):return Q(1,(1+j)*(j+2 if odd else 1))
    v=[[moment(i+j) for j in range(m+1)]+[Q(int(i==0))] for i in range(m+1)]
    for i in range(m+1):
        den=v[i][i]
        assert den>0
        v[i]=[x/den for x in v[i]]
        for k in range(m+1):
            if k!=i:
                v[k]=[x-v[k][i]*y for x,y in zip(v[k],v[i])]
    K=v[0][-1]
    assert K==(m+1)*(m+1+odd)
    return K

def grid(n):
    m,odd=divmod(n,2)
    if m:
        u,g=roots_jacobi(m,odd,1.)
        x=(1+u)/2
        w=g/(2**(2+odd)*x*(1-x)**odd)
    else:x=np.array([]);w=np.array([])
    endpoints=np.array([0.,1.]) if odd else np.array([0.])
    atom=1/((m+1)*(m+1+odd))
    a=np.r_[endpoints,x]
    b=np.r_[np.full(len(endpoints),atom),w]
    assert (b>0).all() and abs(b.sum()-1)<2.e-10
    return a,b,atom

def check(n,scale):
    a,b,p=grid(n)
    r=np.arange(n+1)
    exact=np.max(np.abs(b@(a[:,None]**r)-1/(r+1)))
    prob=stats.binom.pmf(r[None,:],n,scale*a[:,None])
    compare=betainc(r+1,n-r+1,scale)/((n+1)*scale)
    delta=abs(b@prob-compare)
    assert exact<5.e-10 and delta.max()<2.e-10
    if n<=32:assert np.isclose(1/float(rational(n//2,n%2)),p,rtol=1.e-14)
    return dict(depth=n,max_fraction=scale,nodes=len(b),uniform_zero=0.,max_latent_zero=p,observed_zero=compare[0],max_moment_error=exact,max_probability_error=delta.max(),probability_l1=delta.sum(),exact_rational=n<=32)
if __name__=='__main__':
    rows=[check(n,b) for n in list(range(1,33))+[49,50,99,100,499,500,999,1000] for b in [.01,1.]]
    save(rows,'count_moments')
    print(len(rows),max(q['max_probability_error'] for q in rows))
