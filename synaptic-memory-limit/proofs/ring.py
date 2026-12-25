"""Direct exact bounds for the reduced 3-cycle. Uses positive uniformization."""
from fractions import Fraction as Q
from math import factorial


def exp_negative(x, m=50):
    assert 0 < x < m
    s=sum(x**k/factorial(k) for k in range(m+1))
    r=x**(m+1)/factorial(m+1)/(1-x/(m+2))
    return 1/(s+r), 1/s


def reduced(a,b,c,restricted):
    rates=tuple(Q(i,1000) for i in (a,b,c))
    flux=1/sum(1/x for x in rates)
    # e^G w where w=(1,1,-1), with G=4(K-I).
    h=(1,1,-1)
    totals=[0]*3
    for j in range(51):
        for i in range(3):
            totals[i]+=Q(4**j,factorial(j))*h[i]
        h=tuple(h[i]+rates[i]/4*(h[(i+1)%3]-h[i]) for i in range(3))
    elo,ehi=exp_negative(Q(4))
    tail=ehi*Q(4**51,factorial(51))/(1-Q(4,52))
    bounds=[(min(elo*x,ehi*x)-tail,max(elo*x,ehi*x)+tail) for x in totals]
    slope=2*flux*(bounds[0][0]-bounds[1][1])
    cost=2*flux*(bounds[2][1]-bounds[1][0]) if restricted else 0
    start=9 if restricted else 8
    e_inv=exp_negative(Q(1))[1]
    ratio=((start-2)*slope-cost)/((start-1)*e_inv)
    assert slope>Q(43,100)>e_inv
    assert ratio>Q(1005,1000)
    print("M >=",start,"slope >=",slope*10**8//1,"/ 10^8",
          "initial ratio >=",ratio*10**8//1,"/ 10^8")


if __name__=="__main__":
    reduced(606,3174,605,False)
    reduced(601,3114,582,True)
