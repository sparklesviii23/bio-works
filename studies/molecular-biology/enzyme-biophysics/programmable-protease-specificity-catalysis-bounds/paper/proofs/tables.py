"""Sharp nonuniform example, spanning cycles and the change-of-weights bound."""
from fractions import Fraction as Q
if not __debug__:
    raise RuntimeError("Run with assertions enabled")
def dot(a,b):
    assert len(a)==len(b)
    return sum(x*y for x,y in zip(a,b))
def balance(v):
    assert v[1]==-v[2]==v[3] and v[4]==-v[5]==v[6]
    assert v[0]+v[1]+v[4]==0
def check():
    q=[Q(3,8)]+[Q(1,8),Q(1,16),Q(1,8)]*2
    delta=[Q(-2,40)]+[Q(1,40),Q(-1,40),Q(1,40)]*2
    balance(delta)
    w=[x+d for x,d in zip(q,delta)]
    assert sum(w)==sum(q)==1 and min(w)>0
    j=[0,1,-2,1,-1,2,-1]
    a=[Q(i,3) for i in [0,1,2,1,-1,-2,-1]]
    assert a[0]==a[1]-a[2]+a[3]==a[4]-a[5]+a[6]
    r=[x/y for x,y in zip(w,q)]
    assert r[0]==Q(13,15) and max(r)/min(r)==2
    balance([x*y for x,y in zip(q,j)])
    e=[x-y for x,y in zip(j,a)]
    assert e==[Q(4,5)*x/y for x,y in zip(j,r)]
    balance([x*y for x,y in zip(w,e)])
    assert dot(w,j)==0
    assert dot(w,[x*x for x in e])/dot(w,[x*x for x in j])==Q(8,9)
    # Check closed-form switch sign after substituting z=2h/(3-h).
    # D(h) has degree <=4 after clearing denominators. Five identities suffice.
    for h in map(Q,range(5)):
        diff=15*(1-h*h)*(9*(3-h)**2-4*h*h)-9*((3-h)**2-4*h*h)*(15-7*h*h)
        assert diff==24*h*h*(1-h)*(11*h-7)
    assert Q(15)*(1-Q(1,4))/(15-7*Q(1,4))==Q(45,53)
    print("Nonuniform equality and square branch comparison verified.")
if __name__=="__main__":check()
