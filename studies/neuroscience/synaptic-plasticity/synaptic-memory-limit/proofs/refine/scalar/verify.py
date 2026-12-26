"""Fixed-point integer certificate for the scalar escape inequality."""
from math import isqrt
from collections import Counter
if not __debug__: raise RuntimeError("Enable assertions for this verifier")
S=10**12
D0=368*S//1000
L=13*S//10
P0=19*S//100
P1=95*S//100
V0=S//8
V1=128*S

def up(a,b):
    return (a+b-1)//b

def ex(x):
    # Upper bound, in units of S, for exp(-x/S).
    assert x>=0
    z=up(S*S*32768,S*32768+x)
    for _ in range(15):
        z=up(z*z,S)
    return z

def grid():
    g=[0,10**4]
    while g[-1]<S//5:
        g.append(g[-1]+g[-1]//20)
    g.extend(range(g[-1]+S//200,S,S//200))
    g.append(S)
    return g

def score(a,v,V,l,h,heavy):
    # v,V time range. a is a lower bound for p. l,h are u endpoints.
    # Return an upper bound on v/D* times the minimum of the two series.
    q=a*a//(4*(S-a))
    x=v*l//S
    y=v*q*(S-h)//(S*S)
    if heavy:
        y=max(y,v*a*a//(4*S*S))
    # n^2 >= 1+3(n-1) for positive n
    t=ex(x+y)
    z=S-ex(3*x+y)
    assert z>0
    b=up(t*S*S,z*z)
    if x>0:
        # D(x) <= .444/sqrt(x) and <= exp(-x)/(1-exp(-8x))
        b=min(b,up(444*S*S,1000*isqrt(x*S)))
        if x>S//10:
            b=min(b,up(S*ex(x),S-ex(8*x)))
    return up(V*b,D0)

def cells():
    g=grid()
    return [(g[j-1],g[j],up((g[j]-g[j-1])*S*S,(S-g[j])*(S-g[j-1]))
            if g[j]<S else 0) for j in range(len(g)-1,0,-1)]

def dual(a,A,v,V,bins):
    I=0; residual=0
    for l,h,w in bins:
        if L*l>=A*S: continue
        assert h<S
        W=up(A*score(a,v,V,l,h,False),S)
        if l:
            W=min(W,up(A*S,l))
        residual=max(residual,W-A-L*(S-h)//S)
        I+=up(w*residual,S)
    threshold=A-L+isqrt(4*L*(S-A))
    return threshold-I

def high(v,V,bins):
    # u<=p, p>=.95
    return min(2*S-h-score(P1,v,V,l,h,True) for l,h,w in bins)

counts=Counter()
mins={}
def verify(a,A,v,V,bins,depth=0):
    heavy=(a==P1)
    margin=high(v,V,bins) if heavy else dual(a,A,v,V,bins)
    if margin>=0:
        key='high' if heavy else 'middle'
        counts[key]+=1
        mins[key]=min(mins.get(key,S),margin)
        return
    assert depth<22,(a,A,v,V,margin)
    if not heavy and (A-a)*v*2>(V-v)*a:
        m=(a+A)//2
        verify(a,m,v,V,bins,depth+1)
        verify(m,A,v,V,bins,depth+1)
    else:
        m=(v+V)//2
        verify(a,A,v,m,bins,depth+1)
        verify(a,A,m,V,bins,depth+1)

if __name__=="__main__":
    bins=cells()
    print("u bins",len(bins),flush=True)
    for j in range(10):
        for a,A in [(P1,S),(P0,P1)]:
            verify(a,A,V0<<j,V0<<(j+1),bins)
        print(j,counts,mins,flush=True)
    print("PASS")
