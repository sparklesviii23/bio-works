"""Cox information and constructive compatibility of the two hazard ratio point estimates."""
from notch_survival import *
from scipy.optimize import brentq

def pair(seq,m):
    n=np.arange(341,341-len(seq),-1)
    a=34-np.r_[0,np.cumsum(seq[:-1]==1)]
    take=seq<=m
    return list(zip(map(int,a[take]),map(int,(n-a)[take])))

def root(z):
    return brentq(lambda h:sum(a/(a+h*b) for a,b in z)-4,1,7,xtol=1.e-13)

def witness(L):
    rng=np.random.default_rng(20261216)
    # 0 high death, 1 low death, 2 high transplant, 3 high loss. Each exit occurs alone.
    for j in range(250):
        sample=[]
        for i,d in enumerate(deaths):
            k=L[i]-L[i+1]
            x=np.array([0]*(d-k)+[1]*k+[2]*tr[i]+[3]*loss[i])
            sample.append(x[np.argsort(rng.random((2000,len(x))),axis=1)])
        q=np.hstack(sample)
        a=34-np.cumsum(q==1,axis=1)+(q==1)
        b=np.arange(341,199,-1)-a
        ok=np.ones(len(a),bool)
        for t,m in [(3.32,1),(3.67,2)]:
            dx=lambda h:np.sum((q<=m)*a/(a+b*h),axis=1)
            ok&=(dx(t-.005)>4)&(dx(t+.005)<4)
        if ok.any():
            u=q[ok][0]
            print('Witness',L,root(pair(u,1)),root(pair(u,2)),flush=True)
            return u
    raise RuntimeError("no point witness")

def run():
    output=[];w=[];directions=[]
    for L in [low,(34,33,32,30)]:
        seq=witness(L)
        label='published' if L==low else 'first year shift'
        for j in range(3):
            s=seq[341-risk[j]:341-risk[j+1]]
            w.append(dict(risk=label,year=j+1,synthetic_order=''.join('DLTW'[k] for k in s)))
        for m,D,h,left,right in [(1,102,332,175,605),(2,112,367,205,655)]:
            z=pair(seq,m)
            assert len(z)==D
            rr=root(z)
            for sign in (-1,1):
                e=Q(2*h+sign,200)
                sc=sum(Q(a,1)/(a+b*e)for a,b in z)-4
                assert sign*sc<0
                directions.append(dict(risk=label,events=D,ratio=float(e),score=float(sc),num=sc.numerator,den=sc.denominator))
            u=NormalDist().inv_cdf(.975)
            req=(2*u/log(right/left))**2
            imin=min(n for n in range(D) if n*(1-n/D)>=req)
            best=4*(1-4/D)
            assert log(right/left)<2*u/sqrt(best)
            # Exact elementary conservative margin using z>1.9599 and a finite positive exponential sum.
            z2=Q(19599,10000)**2
            # Upper bound on log(right/left) from the atanh series.
            x=Q(right-left,right+left)
            logmax=sum(2*x**(2*k+1)/(2*k+1) for k in range(50))+2*x**101/(101*(1-x*x))
            assert 4*z2>Q((imin-1)*(D-imin+1),D)*logmax**2
            # Sharp Efron bounds. Non-tied orders attain both endpoints.
            ranges=[]
            for early in [False,True]:
                blocks=[]
                for i,n in enumerate(risk[:-1]):
                    d=deaths[i]+(m==2)*tr[i]
                    l=L[i]-L[i+1]
                    a=L[i];b=n-a;g=d-l
                    if early:
                        b-=n-risk[i+1]-d
                        blocks+=[(a,b-j)for j in range(g)]+[(a-j,b-g)for j in range(l)]
                    else:
                        blocks+=[(a-j,b) for j in range(l)]+[(a-l,b-j)for j in range(g)]
                ranges.append(root(blocks))
            assert ranges[0]<=rr<=ranges[1]
            output.append(dict(risk=label,events=D,estimate=rr,efron_min=ranges[0],efron_max=ranges[1],
                        max_info=best,min_width_factor=np.exp(2*u/sqrt(best)),printed_max_width_factor=right/left,
                        required_info=req,min_low_events=imin))
    save(w,"notch_order")
    save(output,"notch_hazard")
    save(directions,"notch_bracket")

if __name__=="__main__":run()
