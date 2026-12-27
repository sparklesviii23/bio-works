"""Identification and stability checks. No AML outcome data are used here."""
from fit import *
from scipy.optimize import minimize

def profile_and_information(train,freeze):
    f=freeze['M2']
    x,base,e=unpack(f)
    names,p,b=init(base)
    fn=train.objective(base)
    y=fn(x)
    n=len(x)
    h=np.array([1e-5 if q[0]>=0 else 1e-4 for q in b])
    H=np.zeros((n,n))
    for i,di in enumerate(np.diag(h)):
        for j,dj in enumerate(np.diag(h)[:i+1]):
            H[i,j]=H[j,i]=(fn(x+di+dj)-fn(x+di-dj)-fn(x-di+dj)+fn(x-di-dj))/(4*h[i]*h[j])
    assert np.linalg.eigvalsh(H).min()>0
    v=np.linalg.inv(H)
    se=np.sqrt(v.diagonal())
    corr=v/np.outer(se,se)
    for k,m in [('observed_information',H),('correlation',corr)]:
        pd.DataFrame(m,index=names,columns=names).to_csv(D/(k+'.csv'))
    # Approximate posterior under a locally uniform box prior in the fitted coordinates.
    # The profiled Gaussian variances correspond to scale priors proportional to 1/sigma.
    sims=np.random.default_rng(375).multivariate_normal(x,v,size=60000)
    bounds=np.array(b)
    sims=sims[((sims>=bounds[:,0])&(sims<=bounds[:,1])).all(1)]
    report=[]
    for i,name in enumerate(names+['delta_'+g for g in classes]):
        if i<n: z,est=sims[:,i],x[i]
        else:
            k=i-n
            z,est=sims[:,11+k]-sims[:,k],x[11+k]-x[k]
        lo,med,hi=np.quantile(z,[.025,.5,.975])
        report.append(dict(name=name,mle=est,laplace_low=lo,median=med,laplace_high=hi,kept=len(sims)))
    save('uncertainty',report)
    profile=[]
    for i in [0,2]:
        for d in sorted(set([-.15,-.1,-.05,0,.05,.1,.15,.2,.25,float(x[11+i]-x[i])])):
            # Reparameterize by shift and early slope.
            keep=np.arange(n)!=11+i
            bounds=np.array(b)[keep,:].copy()
            bounds[i]=max(b[i][0],b[i][0]-d),min(b[i][1],b[i][1]-d)
            def restrict(q):
                v=np.insert(q,11+i,q[i]+d)
                return fn(v)
            q,ll,ok=optimize(restrict,np.clip(x[keep],*bounds.T),bounds)
            profile.append(dict(type='M2',parameter=classes[i],delta=d,twice_loss=2*(ll-y),ok=ok))
    for model in ['M1','M3']:
        f=freeze[model]
        xx,base,_=unpack(f)
        fn=train.objective(base)
        for d in [0,.01,.025,.05,.10,.15]:
            q,ll,ok=optimize(lambda u:fn(np.r_[u,d]),xx[:-1],BOUNDS)
            profile.append(dict(type=model,parameter='common',delta=d,twice_loss=2*(ll+f['train_loglik']),ok=ok))
    save('profiles',profile)

def boot(train):
    # Within-study nonparametric checks independent of the joint model.
    # Remove intercept before computing the slope against late-life clock exposure.
    x=train.g.copy()
    x['z']=(hinge(x.end)-hinge(x.start))/(x.end-x.start)
    out=[]
    for (study,g),p in x.groupby(['study','group']):
        z=p.z.values
        y=p.growth.values
        num=np.column_stack([np.ones(len(y)),z,y,z*z,z*y])
        sums=pd.DataFrame(num).groupby(p.person.to_numpy()).sum().to_numpy()
        def delta(U):
            m,a,b,c,d=U.T
            return (d-a*b/m)/(c-a*a/m)
        for seed in [42,314,2718]:
            rng=np.random.default_rng(seed)
            ids=rng.integers(len(sums),size=(1000,len(sums)))
            samples=delta(sums[ids].sum(1))
            l,h=np.nanquantile(samples,[.025,.975])
            out.append(dict(study=study,group=g,seed=seed,n=len(p),units=len(sums),
                     est=delta(sums.sum(0)),low=l,high=h))
    save('bootstrap',out)

def stress():
    rows=[]
    for lod,center,exclude,frac in [(.005,65,'',.5),(.02,65,'',.5),(.01,60,'',.5),(.01,70,'',.5),
                                     (.01,65,'Fabre',.5),(.01,65,'BioVU',.5),
                                     (.01,65,'',.25),(.01,65,'',.75)]:
        tr=Train(lod,exclude,frac)
        a,b=[fit(tr,m,seeds=(0,),center=center) for m in ['M0','M2']]
        x,_,_=unpack(b)
        rows.append(dict(lod=lod,center=center,exclude=exclude or 'none',cut=frac,n=tr.n,
                  advantage_M2=a['bic']-b['bic'],delta_D=x[11]-x[0],delta_S=x[13]-x[2],ok=a['ok'] and b['ok']))
    save('stress',rows)

if __name__=='__main__':
    data=Train()
    freeze={f['model']:f for f in json.loads((D/'frozen.json').read_text())}
    boot(data)
    profile_and_information(data,freeze)
    stress()
