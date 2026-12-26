"""Reference verification without replacement and conductance examples."""
from common import *
from fractions import Fraction as F
from math import comb,floor
from scipy.optimize import brentq

def sample(N,T,t,limit,observed):
    # The smallest number of unverified cases that violates the target sensitivity.
    K=floor(F(T)*(1-t)/t)+1
    assert 0<K<=N and observed<K
    def tail(n):
        return stats.hypergeom.cdf(observed,N,K,n)
    n0=int(np.floor(brentq(lambda z:tail(int(z))-float(limit),observed,N)))
    while tail(n0)>float(limit):n0+=1
    while tail(n0-1)<=float(limit):n0-=1
    def exact(n):
        # Symmetry of the intersection count. The small total K keeps these coefficients short.
        return sum(F(comb(n,k)*comb(N-n,K-k),comb(N,K)) for k in range(observed+1))
    v=exact(n0)
    w=exact(n0-1)
    assert w>limit>=v and abs(tail(n0)-float(v))<1e-10
    return dict(negative_population=N,verified_positive_cases=T,target=float(t),alpha=float(limit),
                first_invalid_total=K,permitted_detections=observed,min_validation_sample=n0,
                fraction=n0/N,tail_at_n=float(v),tail_at_n_minus_one=float(w),rational=str(v))

def reserve():
    # The same R0 and R1 for different amounts of lost parallel bed.
    rows=[]
    for ratio in [1.5,2.,3.]:
        for lost in [0.,.25,.5,.7,.8]:
            factor=1/(ratio*(1-lost))
            rad=factor**.25
            r0=1.5
            r=r0/((1-lost)*rad**4)
            assert abs(r/r0-ratio)<1e-12
            rows.append(dict(initial=r0,post=r,loss=lost,unit_conductance_ratio=factor,radius_ratio=rad,Q=5,wedge=8,mPAP=8+5*r))
    save(rows,"vascular_loss")

if __name__=="__main__":
    save([sample(9700,75,F(t,100),F(1,20),k) for t in (50,80,90,95,99) for k in range(3) if k<floor(F(75)*(100-t)/t)+1],"verification_sample")
    reserve()
