"""Minimum query cost for the finite risk contrast. All laws here are hypothetical."""
from functools import lru_cache
from fractions import Fraction as Q
from math import comb
from common import pd,save


def exact(one,zero,law):
    p1,p0=law
    @lru_cache(None)
    def cost(m,n,t):
        if t<0 or (m==0 and n<=t):return Q(0),0,"complete"
        opt=[]
        if m:
            a,r,_=cost(m-1,n,t)
            prob=p1 if p1 is not None else Q(9+one-m,59+one-m)
            opt.append((1+prob*a,1+r,"improvement"))
        if n>t:
            a,r,_=cost(m,n-1,t-1)
            b,s,_=cost(m,n-1,t)
            prob=p0 if p0 is not None else Q(30+1-t,77+zero-n)
            opt.append((1+prob*a+(1-prob)*b,1+max(r,s),"other"))
        # Minimize expected cost. Select any Pareto tie with lower worst cost first.
        return min(opt)
    a,r,first=cost(one,zero,1)
    assert r==one+zero
    if p1 is not None:
        p=p1**one*sum(comb(zero,i)*p0**i*(1-p0)**(zero-i) for i in [0,1])
    else:
        def rise(v,n):
            a=1
            for i in range(n):a*=v+i
            return a
        p=Q(rise(9,one),rise(59,one))*Q(rise(47,zero)+zero*30*rise(47,zero-1),rise(77,zero))
    return dict(first=first,expected=float(a),exact=str(a),worst=r,prob_not_lower=float(p),
                probability_exact=str(p),states=cost.cache_info().currsize)


def run():
    table=pd.read_csv("results/walk_missing.csv")
    v=table[(table.part=="test")&(table.start==1)&(table.threshold==30)&~table.censor_at36_observed].iloc[0]
    assert list(v.iloc[9:15])==[8,49,11,29,46,34]
    yes=[(i,j) for i in range(12) for j in range(35) if (8+i)*109>=(29+j)*68]
    assert yes==[(11,0),(11,1)]
    law={"observed odds":(Q(8,57),Q(29,75)),
         "equal":(Q(1,2),Q(1,2)),"stress":(Q(9,10),Q(4,5)),
         "opposite":(Q(9,10),Q(1,10)),"uniform priors":(None,None)}
    save([dict(law=k,**exact(11,34,x)) for k,x in law.items()],"walk_decision")


if __name__=="__main__":
    run()
