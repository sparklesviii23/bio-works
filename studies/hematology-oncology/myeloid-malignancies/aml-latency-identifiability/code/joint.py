"""Post-transfer four-block re-fit and diagnostic checks, never used to set frozen parameters."""
from transfer import *
from scipy.stats import beta

def refit(tr,f,y,tau):
    x,b,e=unpack(f)
    fn=tr.objective(b,e)
    ages=np.arange(20,85)+.5
    def fourth(v):
        m=burden(ages,v,b,e).sum(1).reshape(-1,5).mean(1)
        error=np.log(y/m)
        ll=-.5*np.sum(((error-error.mean())/tau)**2)-len(y)*np.log(tau*np.sqrt(2*np.pi))
        return ll,np.exp(error.mean()),rms(error-error.mean())
    def joint(v):return fn(v)-fourth(v)[0]
    _,_,bounds=init(b,e)
    z,val,ok=min([optimize(joint,x,bounds,seed) for seed in [0,43]],key=lambda r:r[1])
    ll,rr,err=fourth(z)
    p=f['k']+1
    return dict(model=f['model'],tau=tau,p=p,n=tr.n+len(y),ll=-val,aic=2*(val+p),bic=2*val+p*np.log(tr.n+len(y)),
                seer_ll=ll,scale=rr,log_rmse=err,ok=ok,**fn(z,True),**dict(zip(f['params'],z)))

def additional():
    check_freeze()
    tr=Train()
    fs=json.loads((D/'frozen.json').read_text())
    y=tab('seer_all').query('20<=lo<85').both.values
    out=[]
    for f in fs:
        x,b,e=unpack(f)
        keep=tr.ma<50
        k=np.exp(x[9])
        mu=burden(tr.ma[keep],x,b,e)[:,2]
        n=tr.ms.n[keep]
        obs=tr.ms.Splice[keep].sum()
        assert obs==0
        low=burden([62.5],x,b,e,lod=.02).sum()
        high=burden([67.5],x,b,e,lod=.005).sum()
        out.append(dict(model=f['model'],observed=obs,n=n.sum(),zero_upper=beta.ppf(.975,1,n.sum()),
                        expected=n@mu,p_zero=np.exp(-k*n@np.log1p(mu/k)),changing_lod_ratio=high/low))
    save('diagnostics',out)
    # Sensitivity to study age distributions. Give equal weight to populated 5-year bins.
    p=tr.g.copy()
    p['bin']=np.floor((p.start+p.end)/10)*5
    p['z']=(hinge(p.end)-hinge(p.start))/(p.end-p.start)
    out=[]
    for (study,g),d in p.groupby(['study','group']):
        w=1/d.groupby('bin').bin.transform('size').values**.5
        a=np.polyfit(d.z,d.growth,1,w=w)
        out.append(dict(study=study,group=g,bins=d.bin.nunique(),balanced=a[0],
                        unweighted=np.polyfit(d.z,d.growth,1)[0]))
    save('age_weight',out)
    # Selection envelope for excess death beyond 50 under a fixed carrier status.
    life=tab('life').set_index('age')
    out=[]
    for age in [65,75,80,85,90]:
        for m in [1,1.25,1.5,2]:
            ratio=(life.lx.loc[age]/life.lx.loc[50])**(m-1)
            out.append(dict(age=age,multiplier=m,relative_odds_vs_no_excess=ratio))
    save('survivor_selection',out)
    # Apply Bayes' identity as a sensitivity exercise only. Assume the distribution of
    # age at diagnosis among UKCTOCS cases transports across 53..83 and use total US survival.
    reg=tab('seer_all')
    annual=np.array([reg[reg.lo<=a].iloc[-1].female/1e5 for a in range(20,84)])
    death=-np.log1p(-life.qx.loc[20:83].values)
    survive=np.exp(-np.r_[0,np.cumsum(death+annual)[:-1]])
    risk=(survive*(-np.expm1(-death-annual))*annual/(annual+death))[33:].sum()
    out=[]
    for q in [32/47,22/47]:
        for freq in [.05,.1,.25,.5,.75]:
            out.append(dict(case_fraction=q,founder_prevalence=freq,pop_risk=risk,
                            conditional_risk=risk*q/freq,prevalence_for_one_percent=q*risk/.01))
    save('bayes_scenarios',out)
    # Outcome-informed scores. Lock validation outputs before fitting this separate experiment.
    save('joint_refit',[refit(tr,f,y,tau) for tau in [.2,.1,.4] for f in fs])
    check_freeze()

if __name__=='__main__':additional()
