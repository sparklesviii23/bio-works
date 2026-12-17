"""Sensitivity of external prediction to rounding in the published arm table."""
from trial_prediction import original,np,pd,stats,save,grouped,fit,crossings
from itertools import combinations
from scipy.optimize import least_squares

z=stats.norm.ppf(.975)
def figures(d,radius=1):
    groups=[];ranges=[]
    for i,r in d.iterrows():
        a,b=r.change-.05*radius,r.change+.05*radius
        er0=(.005 if i in (0,8) else .05)*radius
        er1=.05*radius
        if not r.censored:
            a=max(a,(r.low+r.high-er0-er1)/2)
            b=min(b,(r.low+r.high+er0+er1)/2)
        assert a<b
        ranges.append([a,b])
        l,h=np.log(r.odds-.005*radius),np.log(r.odds+.005*radius)
        if r.censored:
            groups.append(np.array([[y,w] for y in [l,h] for w in [.00001,.09999]]));continue
        # The second coordinate is the standard error.
        A=np.array([[1,0],[0,1],[1,-z],[1,z]])
        L=np.array([l,(r.weight+.05*radius)**(-.5),np.log(r.lo-.005*radius),np.log(r.hi-.005*radius)])
        U=np.array([h,(r.weight-.05*radius)**(-.5),np.log(r.lo+.005*radius),np.log(r.hi+.005*radius)])
        A=np.vstack([A,-A])
        u=np.r_[U,-L]
        vertices=[]
        for j,k in combinations(range(len(u)),2):
            B=A[[j,k]]
            if abs(np.linalg.det(B))<1e-10:continue
            t=np.linalg.solve(B,u[[j,k]])
            if (A@t<=u+1e-12).all():vertices.append(t)
        assert len(vertices)>=3
        groups.append(np.array(vertices))
    return np.array(ranges),groups

def score(V,mask,exact,parts=False):
    x,y,a=np.split(V,3,axis=-1)
    w=np.where(exact,a,1/a**2)
    M=mask.T
    t=w@M
    ax=(w*x@M)/t;ay=(w*y@M)/t
    b=(w*x*y@M-t*ax*ay)/(w*x*x@M-t*ax*ax)
    base=(y-ay)**2
    new=(y-ay-b*(x-ax))**2
    D=(w*(new-base)).sum(-1)/w.sum(-1)
    if parts:return D,new,base
    return D

def bounds(d,groups,radius=1):
    ranges,polys=figures(d,radius)
    mask=(groups[:,None]!=groups[None,:]).astype(float)
    exact=d.censored.to_numpy()
    centre=np.column_stack([p.mean(0) for p in polys])
    return np.r_[ranges.mean(1),centre.ravel()],ranges,polys,mask,exact

def iterate(d,groups,mode,radius=.999,metric=None):
    v,ranges,polys,mask,exact=bounds(d,groups,radius)
    if metric is None:metric=lambda x:score(x,mask,exact)
    best=v.copy()
    for j in range(10):
        grad=metric(v+1j*1e-19*np.eye(len(v))).imag/1e-19
        gx,gy,ga=np.split(grad*mode,3)
        p=np.array([t[np.argmax(t@np.array([a,b]))] for t,a,b in zip(polys,gy,ga)])
        v=np.r_[np.where(gx>0,ranges[:,1],ranges[:,0]),p.T.ravel()]
        if mode*metric(v)>mode*metric(best):best=v.copy()
    return best,float(metric(best))


def hidden(d):
    # Simultaneously match both published crossings, if possible, with the
    # standard-error weights for the 19 rows without exact logistic regression.
    x,p=figures(d,.999)
    g=d.study.to_numpy()
    flag=d.censored.to_numpy()
    def tovec(q):
        tx=x.mean(1)+np.diff(x,axis=1).ravel()*q[:21]/2
        w=[]
        for i,k in enumerate(p):
            eta=q[21+6*i:21+6*i+len(k)]
            assert len(k)<=6
            z0=np.exp(eta)
            w.append(z0@k/z0.sum())
        return np.r_[tx,np.array(w).T.ravel()]
    df1=stats.t.ppf(.975,19)
    df2=stats.t.ppf(.975,15)
    def target(q):
        u,y,a=np.split(tovec(q),3)
        w=np.where(flag,a,1/a**2)
        out=[]
        for mask,v,t in [(np.ones(len(g),bool),41.8,df1),(g!='PHIRST',25.7,df2)]:
            b,V,s2,m=fit(u[mask],y[mask],w[mask],g[mask],0)
            z0=np.array([1.,v])
            out.append(z0@b+t*np.sqrt(s2*(1+z0@V@z0)))
        return np.array(out)
    start=np.zeros(21*7)
    opt=least_squares(target,start,bounds=(np.r_[-np.ones(21),-14*np.ones(126)],np.r_[np.ones(21),14*np.ones(126)]),
                      gtol=1e-12,ftol=1e-12,xtol=1e-12,max_nfev=150)
    print("band",opt.nfev,target(opt.x),flush=True)
    return tovec(opt.x),np.max(abs(target(opt.x)))

def validate(d,v,linked=True):
    x,y,a=np.split(v,3)
    h=d.censored.to_numpy()
    assert np.max(abs(x-d.change.to_numpy()))<.05
    e=np.exp(y)
    assert np.max(abs(e-d.odds.to_numpy()))<.005
    w=np.where(h,a,1/a**2)
    assert (w>0).all() and (w[h]<.1).all()
    assert np.max(abs(w-d.weight.values))<.05
    if linked:
        for delta,b in [(-z,d.lo.to_numpy()),(z,d.hi.to_numpy())]:
            assert np.max(abs(np.exp(y+delta*a)[~h]-b[~h]))<.005
        # The reported walk change in one exact row cannot be the midpoint
        # after ordinary symmetric rounding. Do not infer this interval.
        for i,r in d.iterrows():
            if h[i]:continue
            u=.005 if i in (0,8) else .05
            a1=max(r.low-u,2*x[i]-(r.high+.05))
            b1=min(r.low+u,2*x[i]-(r.high-.05))
            assert a1<b1
    return w

def free_rounding(d,g):
    # Keep only predictors, ratios and weights, with no interval conditions.
    x=d.change.values
    r=d.odds.values
    y=np.log(r)
    flag=d.censored.to_numpy()
    w=d.weight.values
    v=np.r_[x,r,w]
    k=np.r_[np.full(21,.0499),np.full(21,.00499),np.full(21,.0499)]
    M=(g[:,None]!=g[None,:]).astype(float)
    def convert(t):
        u,o,w=np.split(v+k*t,3,axis=-1)
        return np.concatenate([u,np.log(o),np.where(flag,w,1/np.sqrt(w))],axis=-1)
    def obj(t):return score(convert(t),M,flag)
    s=np.ones(len(v))
    for j in range(6):
        s=np.sign(np.imag(obj(s+1j*1e-19*np.eye(len(v)))))
    return convert(s)

def main():
    d=original()
    config=[]
    for group in ('study','drug'):
        g=d[group].to_numpy()
        freed=free_rounding(d,g)
        config.append((group+' no interval restrictions',freed,False))
        for mode in [-1,1]:
            v,f=iterate(d,g,mode)
            config.append((group+' interval '+str(mode),v,True))
    v,err=hidden(d)
    if err<1e-7:config.append(('both crossings',v,True))
    results=[];witnesses=[]
    for key,v,linked in config:
        w=validate(d,v,linked)
        x,y,a=np.split(v,3)
        for i in range(len(x)):
            witnesses.append(dict(settings=key,row=i+1,x=x[i],y=y[i],weight=w[i]))
        t=dict(settings=key,interval_condition=linked)
        for group in ['study','drug']:
            g=d[group].to_numpy()
            p,m=grouped(x,y,w,d.study.to_numpy(),g,0)
            t[group]=w@((p-y)**2-(m-y)**2)/w.sum()
            assert abs(t[group]-score(v,(g[:,None]!=g[None,:]).astype(float),d.censored.to_numpy()))<1e-12
        for label,h in [('all',np.ones(len(g),bool)),('omit',d.study.to_numpy()!='PHIRST')]:
            b,V,s2,_=fit(x[h],y[h],w[h],d.study.to_numpy()[h],0)
            roots=[s for s in crossings(b,V,s2,w[h],h.sum()-2,"sensitivity") if s['scale']=='WLS residual' and s['future']=='unit weight' and s['quantile']=='t'][0]
            t['root_'+label]=roots['root1']
        results.append(t)
    save(results,"trial_round")
    save(witnesses,"trial_round_examples")
    print(pd.DataFrame(results).round(7).to_string(index=False))
if __name__=="__main__":main()
