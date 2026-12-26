"""Partial identification of penetrance and of nested selection at fixed horizons."""
from common import np,pd,save
from itertools import product
from scipy.optimize import linprog
from outcomes import data,pick

def hazard():
    rows=[]
    for p,r,M in product([.14,.20,.27,.42],[.005,.01],[.6,1,2,4,8,16,30]):
        # Lower/upper support of the integrated hazard H is [0,M].
        anchor=-np.log1p(-p)
        if M<anchor:continue
        h0=-np.log1p(-r)/anchor
        hh=-np.log1p(-r*(-np.expm1(-M))/p)/M
        prob=p/(-np.expm1(-M))
        for label,h in [('homogeneous boundary',h0),('guaranteed boundary',hh)]:
            grid=np.unique(np.r_[np.linspace(0,M,121),anchor])
            vec=-np.expm1(-grid)
            v=-np.expm1(-h*grid)
            lo=-np.expm1(-h*anchor)
            hi=prob*(-np.expm1(-h*M))
            for sign,t in [(1,lo),(-1,hi)]:
                fit=linprog(sign*v,A_eq=np.array([np.ones(len(vec)),vec]),b_eq=[1.,p],bounds=(0,None),method='highs')
                assert fit.success and np.isclose(sign*fit.fun,t,atol=2.e-8)
            assert np.isclose((lo if label.startswith("homogeneous") else hi),r)
            rows.append(dict(start=p,target=r,max_H=M,model=label,multiplier=h,min_risk=lo,max_risk=hi))
    save(rows,'penetrance_sharp')

def outcomes(g,bins):
    T=g['T'].to_numpy();D=g.D.to_numpy()
    death,b=np.unique(T[D==1],return_counts=True)
    left=np.searchsorted(np.sort(T),death)
    survival=np.cumprod(1-b/(len(T)-left))
    at=np.searchsorted(death,bins,side='right')
    estimated=np.r_[1.,survival][at]
    p=-np.diff(np.r_[1.,estimated,0.])
    # Each record contributes either an event bin, the last (survival) bin,
    # or the first bin in which a death could occur after censoring.
    exact=np.searchsorted(bins,T,side='left')
    known=(D==1)|(T>bins[-1])
    n=len(T)
    L=len(bins)+1
    k=np.bincount(exact[known],minlength=L)/n
    free=np.bincount(exact[~known],minlength=L)/n
    assert np.isclose(np.sum(free+k),1)
    return p,k,free

def overlap(p,q):
    # Largest nested share w such that P = w Q + (1-w)R for probability laws on bins.
    use=q>1.e-10
    return np.min(p[use]/q[use])

def relaxed(kf,ff,km,fm,monotone=False):
    # Let absolute male mass be w * P_m. This removes the product of unknown w and P_m.
    # Variables are the two completed binned distributions followed by w.
    L=len(kf);I=np.eye(2*L+1);a,b,w=I[:L],I[L:2*L],I[-1]
    eq=np.vstack([a.sum(axis=0),b.sum(axis=0)-w])
    lim=[];rhs=[]
    for j in range(L):
        lim.extend([-a[j],-b[j]+km[j]*w,a[:j+1].sum(axis=0),b[:j+1].sum(axis=0)-(km+fm)[:j+1].sum()*w,b[j]-a[j]])
        rhs.extend([-kf[j],0,(kf+ff)[:j+1].sum(),0,0])
    assert not monotone
    z=linprog(-w,A_eq=eq,b_eq=[1.,0.],A_ub=np.stack(lim),b_ub=rhs,bounds=(0,1),method='highs')
    assert z.success
    return -z.fun

def bootstrap_km(T,D,bins,seed):
    # Stratified bootstrap weights at the distinct event times.
    times,idx=np.unique(T,return_inverse=True)
    v=seed.multinomial(len(T),np.full(len(T),1/len(T)),size=2000)
    order=np.argsort(idx)
    first=np.flatnonzero(np.r_[True,np.diff(idx[order])>0])
    count=np.add.reduceat(v[:,order],first,axis=1)
    event=np.add.reduceat((v*D)[:,order],first,axis=1)
    risk=count[:,::-1].cumsum(axis=1)[:,::-1]
    prob=np.divide(event,risk,where=risk>0,out=np.zeros_like(event,dtype=float))
    curve=np.cumprod(1-prob,axis=1)
    assert np.searchsorted(times,max(bins))<len(times)-1
    S=curve[:,np.searchsorted(times,bins,side='right')-1]
    return -np.diff(np.c_[np.ones(len(v)),S,np.zeros(len(v))],axis=1)

def sex():
    seed=np.random.default_rng(551224)
    out=[];profiles=[]
    for split in ['train','test']:
        d=pick(data(split)[0],'zero')
        for bins in [[36],[12,24,36],[6,12,18,24,30,36],[12,24,36,48,60]]:
            f,m=[d[d.male==j] for j in (0,1)]
            p,kf,ff=outcomes(f,bins)
            q,km,fm=outcomes(m,bins)
            w=overlap(p,q);w2=relaxed(kf,ff,km,fm)
            assert w2>=w-1e-8
            bs=[bootstrap_km(g['T'].values,g.D.values,np.array(bins),seed) for g in [f,m]]
            low,high=np.quantile([overlap(x,y) for x,y in zip(*bs)],[.025,.975])
            if len(bins)==1:
                assert kf[0]<km[0]+fm[0]
                assert np.isclose(w2,min(1,(kf[0]+ff[0])/km[0]))
            for j,right in enumerate(bins+['later']):
                profiles.append(dict(split=split,intervals=len(p),until=right,f_mass=p[j],m_mass=q[j],f_observed=kf[j],m_observed=km[j],f_free=ff[j],m_free=fm[j]))
            out.append(dict(split=split,intervals=len(p),end=bins[-1],n_f=len(f),n_m=len(m),event_risk_f=1-p[-1],event_risk_m=1-q[-1],maximum_share=w,resample_lo=low,resample_hi=high,censor_relaxed=w2))
    save(out,'sex_overlap');save(profiles,'sex_intervals')

if __name__=='__main__':hazard();sex()
