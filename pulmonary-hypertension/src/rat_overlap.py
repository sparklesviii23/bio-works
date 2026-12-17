"""Condition on the numbers in the two published Venn diagrams. No particular universe is assumed."""
from math import comb
from fractions import Fraction as Q
import numpy as np
from common import save
from scipy.stats import hypergeom

H=1840
figures=[("MCT",1318,522,2559),("SuHx",1733,107,731)]
def exact(N,H,n,x):
    k=min(n,H)
    return Q(sum(comb(H,i)*comb(N-H,n-i) for i in range(x,k+1)),comb(N,n))
def first(H,n,x,a):
    low=H+n-x
    high=10*low
    while high>low+1:
        m=(high+low)//2
        if hypergeom.sf(x-1,m,H,n)<a:high=m
        else:low=m
    assert high==low+1
    # Compare both tails with the rational target using an integer recurrence.
    def numerator(N):
        p=comb(H,x)*comb(N-H,n-x)
        total=p
        for i in range(x,min(n,H)):
            p,r=divmod(p*(H-i)*(n-i),(i+1)*(N-H-n+i+1))
            assert r==0
            total+=p
        return Q(total,comb(N,n))
    left=numerator(low)
    right=numerator(high)
    assert right<Q(str(a))<=left
    assert abs(float(left)-hypergeom.sf(x-1,low,H,n))<1e-12
    return high,float(left),float(right)

def run():
    rows=[];sens=[]
    for group,other,x,only in figures:
        assert H==other+x
        n=only+x
        den=H*n//x+1
        for cutoff in [.05,.025,.01]:
            k,z,w=first(H,n,x,cutoff)
            rows.append(dict(group=group,human=H,animal=n,overlap=x,first_above_mean=den,alpha=cutoff,first_significant=k,
                         p_one_below=z,p_at_limit=w))
        for N in [10000,10363,12000,12958,15000,17000,20000,24000]:
            sens.append(dict(group=group,universe=N,mean=n*H/N,ratio=x*N/(H*n),p=hypergeom.sf(x-1,N,H,n)))
    save(rows,"rat_venn")
    save(sens,"rat_venn_sensitivity")
    # Inside and outside the human set the two intersections can vary independently.
    out=[]
    for a,b in [(0,0),(0,731),(107,0),(107,731)]:
        cells=np.array([a,522-a,107-a,H-522-107+a,b,2559-b,731-b,10363-H-2559-731+b])
        assert min(cells)>=0 and cells.sum()==10363 and sum(cells[:4])==H
        assert sum(cells[[0,1,4,5]])==3081 and sum(cells[[0,2,4,6]])==838
        out.append(dict(human_both=a,neither_human=H-522-107+a,nonhuman_both=b,neither_else=cells[-1],
                 M_only_hit=522-a,M_only_miss=2559-b,S_only_hit=107-a,S_only_miss=731-b,
                 numerator=(522-a)*(731-b),denominator=(107-a)*(2559-b)))
    save(out,"rat_venn_examples")
    for x in rows[:1]+rows[3:4]:print(x)
if __name__=="__main__":run()
